import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Inject,
  Injectable,
  NotFoundException,
  ServiceUnavailableException,
} from "@nestjs/common";
import { createHash, randomBytes } from "node:crypto";
import { CLOCK, type Clock } from "../clock.ts";
import type { DatabaseTransaction } from "../db/database.ts";
import { beninActivityDay } from "../glory/glory.ts";
import { GloryService } from "../glory/glory.service.ts";
import { MediaService } from "../media/media.service.ts";
import { PostsService } from "../posts/posts.service.ts";
import {
  DAILY_QUEST_GOALS,
  advanceDailyQuestProgress,
  completedDailyQuestCount,
  mayJoinWeeklyCamp,
  rankFlashEntries,
  type DailyQuestKind,
} from "./challenges.ts";
import { ChallengesRepository } from "./challenges.repository.ts";

@Injectable()
export class ChallengesService {
  private readonly repository: ChallengesRepository;
  private readonly glory: GloryService;
  private readonly media: MediaService;
  private readonly posts: PostsService;
  private readonly clock: Clock;

  constructor(
    repository: ChallengesRepository,
    glory: GloryService,
    media: MediaService,
    posts: PostsService,
    @Inject(CLOCK) clock: Clock,
  ) {
    this.repository = repository;
    this.glory = glory;
    this.media = media;
    this.posts = posts;
    this.clock = clock;
  }

  async dailyQuests(userId: string) {
    const day = beninActivityDay(this.clock.now());
    const stored = await this.repository.dailyQuestProgress(userId, day);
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
    return { ...summary, joined: result === "joined" };
  }

  async weeklyCamp(weekStart: string, userId: string) {
    if (!isValidWeekStart(weekStart)) {
      throw new BadRequestException("La semaine du camp est invalide.");
    }
    const summary = await this.repository.weeklyCampSummary(weekStart, userId);
    if (!summary) throw new NotFoundException("Ce camp hebdomadaire est introuvable.");
    return summary;
  }

  async activeChallenges() {
    return this.repository.communityChallenges(this.clock.now());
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
    await this.requireOpenChallenge(challengeId);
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
    for (const entry of entries) {
      try {
        await this.posts.getPost(viewerId, entry.postId);
        visible.push(entry);
      } catch (error) {
        if (!(error instanceof NotFoundException)) throw error;
      }
    }

    return rankFlashEntries(visible).map((entry) => ({
      submissionId: entry.id,
      postId: entry.postId,
      votes: entry.votes,
    }));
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
}

function isValidWeekStart(value: string): boolean {
  if (!/^\d{4}-\d{2}-\d{2}$/u.test(value) || !Number.isFinite(Date.parse(value))) return false;
  return new Date(`${value}T00:00:00.000Z`).toISOString().slice(0, 10) === value;
}
