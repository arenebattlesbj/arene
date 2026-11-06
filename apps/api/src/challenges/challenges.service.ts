import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Inject,
  Injectable,
  NotFoundException,
  ServiceUnavailableException,
  type OnModuleDestroy,
  type OnModuleInit,
} from "@nestjs/common";
import { createHash, randomBytes } from "node:crypto";
import { CLOCK, type Clock } from "../clock.ts";
import type { DatabaseTransaction } from "../db/database.ts";
import { beninActivityDay } from "../glory/glory.ts";
import { GloryService } from "../glory/glory.service.ts";
import { MediaService } from "../media/media.service.ts";
import { NotificationsService } from "../notifications/push-sender.ts";
import { PostsService } from "../posts/posts.service.ts";
import {
  DAILY_QUEST_GOALS,
  advanceDailyQuestProgress,
  challengeSubmissionEndsAt,
  challengeSubmissionIsOpen,
  challengeVoteIsOpen,
  challengeVotingStartsAt,
  completedDailyQuestCount,
  mayJoinWeeklyCamp,
  rankFlashEntries,
  type DailyQuestKind,
} from "./challenges.ts";
import { ChallengesRepository } from "./challenges.repository.ts";

@Injectable()
export class ChallengesService implements OnModuleInit, OnModuleDestroy {
  private readonly repository: ChallengesRepository;
  private readonly glory: GloryService;
  private readonly media: MediaService;
  private readonly posts: PostsService;
  private readonly notifications: NotificationsService;
  private readonly clock: Clock;
  private streakReminderTimer: NodeJS.Timeout | undefined;

  constructor(
    repository: ChallengesRepository,
    glory: GloryService,
    media: MediaService,
    posts: PostsService,
    notifications: NotificationsService,
    @Inject(CLOCK) clock: Clock,
  ) {
    this.repository = repository;
    this.glory = glory;
    this.media = media;
    this.posts = posts;
    this.notifications = notifications;
    this.clock = clock;
  }

  onModuleInit(): void {
    this.streakReminderTimer = setInterval(() => {
      void this.notifyStreaksAtRisk().catch((error: unknown) => {
        console.error("Les rappels de série n’ont pas pu être envoyés.", error);
      });
      void this.notifyChallengeMilestones().catch((error: unknown) => {
        console.error("Les notifications des défis n’ont pas pu être envoyées.", error);
      });
    }, 60_000);
    this.streakReminderTimer.unref();
  }

  onModuleDestroy(): void {
    clearInterval(this.streakReminderTimer);
  }

  async dailyQuests(userId: string) {
    const now = this.clock.now();
    const day = beninActivityDay(now);
    const [stored, streak] = await Promise.all([
      this.repository.dailyQuestProgress(userId, day),
      this.repository.dailyChallengeStatus(userId, beninWeekStart(day)),
    ]);
    const values: Record<DailyQuestKind, number> = { vote: 0, prediction: 0, share_open: 0 };
    for (const quest of stored) values[quest.kind] = quest.progress;
    return {
      activityDay: day,
      quests: (Object.keys(DAILY_QUEST_GOALS) as DailyQuestKind[]).map((kind) => ({
        kind,
        progress: values[kind],
        goal: DAILY_QUEST_GOALS[kind],
        completed: values[kind] >= DAILY_QUEST_GOALS[kind],
      })),
      completedCount: completedDailyQuestCount(values),
      freezeAvailableAfterAllQuests: completedDailyQuestCount(values) === 3,
      streakDays: streak.streakDays,
      streakHistory: streak.streakHistory,
      freezeCount: streak.freezeCount,
    };
  }

  async recordDailyQuestActionInTransaction(
    tx: DatabaseTransaction,
    input: {
      userId: string;
      activityDay: string;
      kind: DailyQuestKind;
      sourceType: "duel_vote" | "duel_prediction" | "share_open";
      sourceId: string;
    },
  ): Promise<boolean> {
    const goal = DAILY_QUEST_GOALS[input.kind];
    const current = await this.repository.recordQuestActionInTransaction(tx, { ...input, goal });
    if (!current.recorded) return false;
    const advance = advanceDailyQuestProgress(input.kind, current.progress[input.kind] - 1);
    if (advance.completedNow) {
      await this.glory.grantDailyQuestFlairInTransaction(tx, input.userId, input.activityDay, input.kind);
    }
    if (completedDailyQuestCount(current.progress) === 3) {
      await this.glory.grantDailyQuestsFreezeInTransaction(tx, input.userId, input.activityDay);
    }
    return true;
  }

  async createShareLink(userId: string) {
    const day = beninActivityDay(this.clock.now());
    const token = randomBytes(32).toString("base64url");
    const id = await this.repository.createShareLink(
      userId,
      day,
      createHash("sha256").update(token).digest("hex"),
    );
    return { shareId: id, token };
  }

  async openShareLink(token: string, openedBy: string): Promise<{ recorded: boolean }> {
    if (token.length < 32 || token.length > 128) {
      throw new BadRequestException("Le lien de partage est invalide.");
    }
    const hash = createHash("sha256").update(token).digest("hex");
    const activityDay = beninActivityDay(this.clock.now());
    return this.repository.transaction(async (tx) => {
      const link = await this.repository.openShareLink(tx, hash, openedBy);
      if (!link) return { recorded: false };
      await this.recordDailyQuestActionInTransaction(tx, {
        userId: link.userId,
        activityDay,
        kind: "share_open",
        sourceType: "share_open",
        sourceId: link.id,
      });
      return { recorded: true };
    });
  }

  async createWeeklyCamp(input: {
    weekStart: string;
    startsAt: string;
    endsAt: string;
    nameA: string;
    nameB: string;
    createdBy: string;
  }) {
    const nameA = input.nameA.trim();
    const nameB = input.nameB.trim();
    const startsAt = new Date(input.startsAt);
    const endsAt = new Date(input.endsAt);
    if (
      !isValidWeekStart(input.weekStart) ||
      nameA.length < 1 ||
      nameA.length > 80 ||
      nameB.length < 1 ||
      nameB.length > 80 ||
      nameA === nameB ||
      !Number.isFinite(startsAt.getTime()) ||
      !Number.isFinite(endsAt.getTime()) ||
      startsAt >= endsAt
    ) {
      throw new BadRequestException("Les informations ou la période du camp sont invalides.");
    }
    return this.repository.createWeeklyCamp({
      ...input,
      nameA,
      nameB,
      startsAt,
      endsAt,
    });
  }

  async joinWeeklyCamp(
    weekStart: string,
    userId: string,
    side: "A" | "B",
  ) {
    const camp = await this.repository.weeklyCamp(weekStart);
    if (!camp) throw new NotFoundException("Ce camp hebdomadaire est introuvable.");
    if (!mayJoinWeeklyCamp(camp.startsAt, camp.endsAt, this.clock.now(), null, side)) {
      throw new ConflictException("La période de choix de ce camp est terminée ou n’a pas commencé.");
    }
    const result = await this.repository.joinWeeklyCamp(weekStart, userId, side);
    if (result === "different") {
      throw new ConflictException("Ton camp est déjà choisi pour cette semaine et ne peut pas être modifié.");
    }
    const summary = await this.repository.weeklyCampSummary(weekStart, userId);
    if (!summary) throw new NotFoundException("Ce camp hebdomadaire est introuvable.");
    return { ...this.withWeeklyCampWinner(summary), joined: result === "joined" };
  }

  async weeklyCamp(weekStart: string, userId: string) {
    if (!isValidWeekStart(weekStart)) {
      throw new BadRequestException("La semaine du camp est invalide.");
    }
    const summary = await this.repository.weeklyCampSummary(weekStart, userId);
    if (!summary) throw new NotFoundException("Ce camp hebdomadaire est introuvable.");
    return this.withWeeklyCampWinner(summary);
  }

  async currentWeeklyCamp(userId: string) {
    const weekStart = beninWeekStart(beninActivityDay(this.clock.now()));
    const summary = await this.repository.weeklyCampSummary(weekStart, userId);
    return summary ? this.withWeeklyCampWinner(summary) : null;
  }

  async activeChallenges() {
    const now = this.clock.now();
    const challenges = await this.repository.communityChallenges(now);
    return challenges.map((challenge) => {
      const submissionEndsAt = challengeSubmissionEndsAt(challenge);
      return {
        ...challenge,
        submissionEndsAt,
        votingStartsAt: challengeVotingStartsAt(challenge),
        phase: now < submissionEndsAt
          ? "submission"
          : now < challenge.endsAt
            ? "voting"
            : "results",
      };
    });
  }

  async notifyStreaksAtRisk(): Promise<number> {
    const now = this.clock.now();
    if (!isBeninEvening(now)) return 0;
    const day = beninActivityDay(now);
    const atRisk = await this.repository.streaksAtRisk(day);
    await Promise.all(
      atRisk.map(({ userId, streakDays }) =>
        this.notifications.notify({
          recipientId: userId,
          eventKey: `challenge-streak:${day}`,
          category: "challenge",
          title: "Ta série t’attend",
          body: `Ta série de ${streakDays} jours t’attend : un vote suffit.`,
          routeType: "challenge",
          routeId: day,
        }),
      ),
    );
    return atRisk.length;
  }

  async notifyChallengeMilestones(): Promise<number> {
    const now = this.clock.now();
    const challenges = await this.repository.communityChallenges(now);
    const deliveryWindowMs = 2 * 60_000;
    let sent = 0;
    for (const challenge of challenges) {
      if (challenge.kind !== "flash") continue;
      const milestones = [
        {
          at: challenge.startsAt,
          eventKey: `challenge-start:${challenge.id}`,
          title: `⚡ Défi flash : ${challenge.title}`,
          body: "10 minutes, c’est parti !",
          routeId: `submission:${challenge.id}`,
        },
        {
          at: challengeVotingStartsAt(challenge),
          eventKey: `challenge-voting:${challenge.id}`,
          title: "Le vote est ouvert",
          body: "Choisis la meilleure réponse.",
          routeId: `vote:${challenge.id}`,
        },
      ];
      for (const milestone of milestones) {
        const elapsed = now.getTime() - milestone.at.getTime();
        if (elapsed < 0 || elapsed > deliveryWindowMs) continue;
        await this.notifications.notifyEnabledUsers({
          eventKey: milestone.eventKey,
          category: "challenge",
          title: milestone.title,
          body: milestone.body,
          routeType: "challenge",
          routeId: milestone.routeId,
        });
        sent += 1;
      }
    }
    return sent;
  }

  async createCommunityChallenge(input: {
    kind: "flash" | "sunday_photo";
    title: string;
    theme: string;
    startsAt: string;
    endsAt: string;
    createdBy: string;
  }) {
    const title = input.title.trim();
    const theme = input.theme.trim();
    const startsAt = new Date(input.startsAt);
    const endsAt = new Date(input.endsAt);
    if (
      title.length < 1 ||
      title.length > 120 ||
      theme.length < 1 ||
      theme.length > 200 ||
      !Number.isFinite(startsAt.getTime()) ||
      !Number.isFinite(endsAt.getTime()) ||
      startsAt <= this.clock.now() ||
      startsAt >= endsAt
    ) {
      throw new BadRequestException("Les informations ou la période du défi sont invalides.");
    }
    return this.repository.createCommunityChallenge({ ...input, title, theme, startsAt, endsAt });
  }

  async submitChallenge(
    challengeId: string,
    userId: string,
    input: { body: string | null; mediaIds: string[] },
  ) {
    const challenge = await this.requireOpenChallenge(challengeId);
    if (!challengeSubmissionIsOpen(challenge, this.clock.now())) {
      throw new ConflictException("La période pour envoyer une réponse est terminée.");
    }
    const media = await this.media.approvedVariants(input.mediaIds);
    if (
      challenge.kind === "sunday_photo" &&
      (media.length !== 1 || media[0]?.mediaType !== "image")
    ) {
      throw new BadRequestException("Le rendez-vous photo accepte une seule photo approuvée.");
    }
    const post = await this.posts.createPost(userId, `challenge:${challengeId}:${userId}`, {
      body: input.body,
      visibility: "public",
      mediaIds: input.mediaIds,
    });
    if (!post) throw new ServiceUnavailableException("La réponse au défi n’a pas pu être créée.");
    const submission = await this.repository.addSubmission(challengeId, userId, post.id);
    if (!submission) throw new ConflictException("La réponse au défi n’a pas pu être enregistrée.");
    return {
      challengeId,
      submissionId: submission.id,
      postId: post.id,
      status: post.status,
      kind: challenge.kind,
    };
  }

  async voteChallengeEntry(
    challengeId: string,
    submissionId: string,
    userId: string,
    accountVerified: boolean,
  ): Promise<{ recorded: boolean }> {
    if (!accountVerified) {
      throw new ForbiddenException("Un compte vérifié est nécessaire pour voter.");
    }
    const challenge = await this.requireOpenChallenge(challengeId);
    if (!challengeVoteIsOpen(challenge, this.clock.now())) {
      throw new ConflictException("Le vote du public n’est pas ouvert pour ce défi.");
    }
    const submission = await this.repository.submission(challengeId, submissionId);
    if (!submission) throw new NotFoundException("Cette réponse au défi est introuvable.");
    if (submission.userId === userId) throw new ConflictException("Tu ne peux pas voter pour ta propre réponse.");
    await this.posts.getPost(userId, submission.postId);
    const result = await this.repository.voteOnSubmission(challengeId, submissionId, userId);
    if (result === "different") {
      throw new ConflictException("Ton vote pour ce défi est déjà enregistré et ne peut pas être modifié.");
    }
    return { recorded: result === "recorded" };
  }

  async challengeEntries(challengeId: string, viewerId: string) {
    const challenge = await this.repository.communityChallenge(challengeId, this.clock.now());
    if (!challenge) throw new NotFoundException("Ce défi est introuvable.");
    if (challenge.status === "cancelled") {
      throw new ConflictException("Ce défi a été annulé.");
    }
    if (!challengeVoteIsOpen(challenge, this.clock.now())) {
      throw new ConflictException("Les réponses seront proposées au vote après la participation.");
    }
    const entries = await this.repository.challengeEntries(challengeId);
    const visible = [];
    for (const entry of entries) {
      try {
        const post = await this.posts.getPost(viewerId, entry.postId);
        visible.push({
          submissionId: entry.id,
          post,
          canVote: entry.userId !== viewerId,
        });
      } catch (error) {
        if (!(error instanceof NotFoundException)) throw error;
      }
    }
    return {
      items: visible,
      votedSubmissionId: await this.repository.challengeVoteForUser(
        challengeId,
        viewerId,
      ),
    };
  }

  async challengeWinners(challengeId: string, viewerId: string) {
    const now = this.clock.now();
    const challenge = await this.repository.communityChallenge(challengeId, now);
    if (!challenge) throw new NotFoundException("Ce défi est introuvable.");
    if (challenge.status === "cancelled") {
      throw new ConflictException("Ce défi a été annulé.");
    }
    if (now < challenge.endsAt) {
      throw new ConflictException("Les réponses retenues seront publiées après la clôture du défi.");
    }
    const entries = await this.repository.challengeEntries(challengeId);
    const visible = [];
    const postsBySubmission = new Map<string, Awaited<ReturnType<PostsService["getPost"]>>>();
    for (const entry of entries) {
      try {
        const post = await this.posts.getPost(viewerId, entry.postId);
        visible.push(entry);
        postsBySubmission.set(entry.id, post);
      } catch (error) {
        if (!(error instanceof NotFoundException)) throw error;
      }
    }

    const winners = rankFlashEntries(visible).map((entry) => ({
      submissionId: entry.id,
      postId: entry.postId,
      votes: entry.votes,
      post: postsBySubmission.get(entry.id),
    }));
    const participants = await this.repository.challengeParticipants(challengeId);
    await Promise.all(
      participants.map((recipientId) =>
        this.notifications.notify({
          recipientId,
          eventKey: `challenge-winners:${challengeId}`,
          category: "challenge",
          title: "Les réponses du défi sont dévoilées",
          body: `Les résultats de « ${challenge.title} » sont disponibles.`,
          routeType: "challenge",
          routeId: `vote:${challengeId}`,
        }),
      ),
    );
    return winners;
  }

  private async requireOpenChallenge(challengeId: string) {
    const now = this.clock.now();
    const challenge = await this.repository.communityChallenge(challengeId, now);
    if (!challenge) throw new NotFoundException("Ce défi est introuvable.");
    if (challenge.status === "cancelled" || now < challenge.startsAt || now >= challenge.endsAt) {
      throw new ConflictException("La période de participation à ce défi est fermée.");
    }
    return challenge;
  }

  private withWeeklyCampWinner<T extends { endsAt: Date; votesA: number; votesB: number }>(
    camp: T,
  ) {
    const winnerSide =
      this.clock.now() < camp.endsAt || camp.votesA === camp.votesB
        ? null
        : camp.votesA > camp.votesB
          ? "A"
          : "B";
    return { ...camp, winnerSide };
  }
}

function isValidWeekStart(value: string): boolean {
  if (!/^\d{4}-\d{2}-\d{2}$/u.test(value) || !Number.isFinite(Date.parse(value))) return false;
  return new Date(`${value}T00:00:00.000Z`).toISOString().slice(0, 10) === value;
}

function beninWeekStart(activityDay: string): string {
  const date = new Date(`${activityDay}T00:00:00.000Z`);
  const daysSinceMonday = (date.getUTCDay() + 6) % 7;
  date.setUTCDate(date.getUTCDate() - daysSinceMonday);
  return date.toISOString().slice(0, 10);
}

function isBeninEvening(now: Date): boolean {
  const hour = Number(
    new Intl.DateTimeFormat("en-GB", {
      timeZone: "Africa/Porto-Novo",
      hour: "2-digit",
      hourCycle: "h23",
    })
      .formatToParts(now)
      .find(({ type }) => type === "hour")?.value,
  );
  return hour >= 18 && hour < 21;
}
