import {
  ConflictException,
  Inject,
  Injectable,
  NotFoundException,
  ServiceUnavailableException,
} from "@nestjs/common";
import { createCipheriv, createDecipheriv, createHash, createHmac, randomBytes, randomUUID } from "node:crypto";
import type { DatabaseTransaction } from "../db/database.ts";
import { CONFIG, type AppConfig } from "../config.ts";
import { BattlesService } from "../battle/battles.service.ts";
import { NotificationsService } from "../notifications/push-sender.ts";
import { ProfilesService } from "../profiles/profiles.service.ts";
import {
  beninActivityDay,
  candidateSnapshotHash,
  flairDeltaForPrediction,
  nextDailyStreak,
  nextPredictionStreak,
  topJuryCandidates,
  type GloryFamily,
} from "./glory.ts";
import {
  GloryRepository,
  type JuryDraw,
  type VerdictDaySummary,
  type VerdictPersonalDetails,
} from "./glory.repository.ts";

export interface OfficialGloryVerdict {
  sourceType: "duel" | "battle";
  sourceId: string;
  occurredAt: Date;
  creators: Array<{
    userId: string;
    outcome: "won" | "lost";
    comeback?: boolean;
  }>;
  predictions: Array<{
    userId: string;
    correct: boolean;
  }>;
  decisiveVoterIds?: string[];
}

@Injectable()
export class GloryService {
  private readonly repository: GloryRepository;
  private readonly battles: BattlesService;
  private readonly config: AppConfig;
  private readonly notifications: NotificationsService;
  private readonly profiles: ProfilesService;

  constructor(
    repository: GloryRepository,
    battles: BattlesService,
    @Inject(CONFIG) config: AppConfig,
    notifications: NotificationsService,
    profiles: ProfilesService,
  ) {
    this.repository = repository;
    this.battles = battles;
    this.config = config;
    this.notifications = notifications;
    this.profiles = profiles;
  }

  getProfile(userId: string) {
    return this.repository.getProfile(userId);
  }

  verdictDaySummary(userId: string, activityDay: string): Promise<VerdictDaySummary> {
    return this.repository.verdictDaySummary(userId, activityDay);
  }

  verdictPersonalDetails(userId: string, duelId: string): Promise<VerdictPersonalDetails> {
    return this.repository.verdictPersonalDetails(userId, duelId);
  }

  getTitleCatalog(userId: string) {
    return this.repository.getTitleCatalog(userId);
  }

  async selectTitle(userId: string, titleCode: string): Promise<void> {
    if (!(await this.repository.selectTitle(userId, titleCode))) {
      throw new NotFoundException("Ce titre n’a pas été gagné ou n’existe pas.");
    }
  }

  async respondToJuryInvitation(
    invitationId: string,
    userId: string,
    accept: boolean,
  ): Promise<{ status: "accepted" | "declined" }> {
    const drawId = await this.repository.drawIdForJuryInvitation(invitationId, userId);
    const result = await this.repository.respondToJuryInvitation(invitationId, userId, accept);
    if (result === "missing") throw new NotFoundException("Cette invitation du Jury du Peuple est introuvable.");
    if (result === "closed") throw new ConflictException("Cette invitation du Jury du Peuple n’est plus ouverte.");
    if (!accept && drawId) await this.notifyPendingJuryInvitations(drawId);
    return { status: result };
  }

  async peopleJuryPanel(battleId: string, viewerId: string) {
    const panel = await this.repository.peopleJuryPanel(battleId);
    if (!panel) throw new NotFoundException("Le Jury du Peuple de ce direct est introuvable.");
    const [creatorA, creatorB] = await Promise.all([
      this.profiles.getProfile(panel.creatorAId, viewerId),
      this.profiles.getProfile(panel.creatorBId, viewerId),
    ]);
    const contestants = [
      {
        side: "A" as const,
        name: creatorA.name,
        campName: creatorA.campName,
        campColorId: creatorA.campColorId,
        avatarUrl: creatorA.avatarUrl ?? null,
      },
      {
        side: "B" as const,
        name: creatorB.name,
        campName: creatorB.campName,
        campColorId: creatorB.campColorId,
        avatarUrl: creatorB.avatarUrl ?? null,
      },
    ];
    if (panel.draw.status !== "revealed") {
      return {
        status: panel.draw.status,
        candidateHash: panel.draw.candidateHash,
        seedCommitment: panel.draw.seedCommitment,
        contestants,
        members: [],
        candidates: [],
        verificationSeed: null,
      };
    }
    if (!this.config.jwtSecret) {
      throw new ServiceUnavailableException("La preuve du tirage est indisponible.");
    }
    const [candidates, members] = await Promise.all([
      this.repository.getJuryCandidates(panel.draw.id),
      Promise.all(
        panel.members.map(async (member) => {
          const profile = await this.profiles.getProfile(member.userId, viewerId);
          return {
            name: profile.name,
            avatarUrl: profile.avatarUrl ?? null,
            choiceSide: member.choiceSide,
          };
        }),
      ),
    ]);
    return {
      status: panel.draw.status,
      candidateHash: panel.draw.candidateHash,
      seedCommitment: panel.draw.seedCommitment,
      contestants,
      verificationSeed: decryptSeed(panel.draw.seedCiphertext, this.config.jwtSecret).toString("base64url"),
      candidates: candidates.map(({ userId, flair, drawOrder, state }) => ({
        userId,
        flair,
        drawOrder,
        state,
      })),
      members,
    };
  }

  revealPeopleJuryInTransaction(
    tx: DatabaseTransaction,
    battleId: string,
  ): Promise<boolean> {
    return this.revealPeopleJuryAndAwardInTransaction(tx, battleId);
  }

  private async revealPeopleJuryAndAwardInTransaction(
    tx: DatabaseTransaction,
    battleId: string,
  ): Promise<boolean> {
    const members = await this.repository.acceptedPeopleJuryIdsInTransaction(tx, battleId);
    if (!(await this.repository.revealJuryForBattleInTransaction(tx, battleId))) return false;
    for (const userId of members) {
      await this.awardInTransaction(tx, userId, "voter-people-jury", "permanent", "battle", battleId);
    }
    return true;
  }

  async recordDailyVoteInTransaction(
    tx: DatabaseTransaction,
    userId: string,
    sourceId: string,
    occurredAt: Date,
  ): Promise<{ recorded: boolean; streakDays: number }> {
    const activityDay = beninActivityDay(occurredAt);
    if (!(await this.repository.registerVoteInTransaction(tx, userId, sourceId, activityDay))) {
      const state = await this.repository.ensureAndLockStreak(tx, userId);
      return { recorded: false, streakDays: state.voteStreakDays };
    }
    const state = await this.repository.ensureAndLockStreak(tx, userId);
    if (state.lastActivityDay && activityDay <= state.lastActivityDay) {
      return { recorded: true, streakDays: state.voteStreakDays };
    }
    const availableFreezes = await this.repository.availableFreezes(tx, userId);
    const advance = nextDailyStreak(state.voteStreakDays, state.lastActivityDay, activityDay, availableFreezes);
    for (const missedDay of missingActivityDays(state.lastActivityDay, activityDay, advance.freezesToConsume)) {
      if (!(await this.repository.consumeFreeze(tx, userId, missedDay))) {
        throw new ConflictException("Un gel de série a déjà été consommé pour cette journée.");
      }
    }
    await this.repository.updateStreak(
      tx,
      userId,
      activityDay,
      advance.streakDays,
      state.predictionStreak,
    );
    if (advance.streakDays >= 7) {
      await this.awardInTransaction(tx, userId, "voter-streak", "permanent", "duel", sourceId);
    }
    return { recorded: true, streakDays: advance.streakDays };
  }

  grantDailyQuestsFreezeInTransaction(
    tx: DatabaseTransaction,
    userId: string,
    completedQuestSetId: string,
  ): Promise<boolean> {
    return this.repository.grantFreezeInTransaction(tx, userId, completedQuestSetId);
  }

  grantDailyQuestFlairInTransaction(
    tx: DatabaseTransaction,
    userId: string,
    activityDay: string,
    questKind: "vote" | "prediction" | "share_open",
  ): Promise<boolean> {
    return this.repository.addFlairInTransaction(
      tx,
      userId,
      "quest",
      `${activityDay}:${questKind}`,
      10,
    );
  }

  registerEligibleSubjectInTransaction(
    tx: DatabaseTransaction,
    family: GloryFamily,
    userId: string,
  ): Promise<void> {
    return this.repository.registerSubject(tx, family, userId);
  }

  recordPredictionInTransaction(
    tx: DatabaseTransaction,
    input: {
      userId: string;
      sourceType: "duel" | "battle";
      sourceId: string;
      correct: boolean;
      occurredAt: Date;
    },
  ): Promise<boolean> {
    return this.recordPrediction(tx, input);
  }

  private async recordPrediction(
    tx: DatabaseTransaction,
    input: {
      userId: string;
      sourceType: "duel" | "battle";
      sourceId: string;
      correct: boolean;
      occurredAt: Date;
    },
  ): Promise<boolean> {
    if (!(await this.repository.registerPredictionEventInTransaction(tx, input))) return false;
    const state = await this.repository.ensureAndLockStreak(tx, input.userId);
    const predictionStreak = nextPredictionStreak(state.predictionStreak, input.correct);
    await this.repository.updatePredictionStreak(tx, input.userId, predictionStreak);
    await this.repository.registerSubject(tx, "voter", input.userId);
    const flairDelta = flairDeltaForPrediction(input.correct);
    if (flairDelta !== 0) {
      await this.repository.addFlairInTransaction(
        tx,
        input.userId,
        input.sourceType,
        input.sourceId,
        flairDelta,
      );
      if (predictionStreak >= 10) {
        await this.awardInTransaction(
          tx,
          input.userId,
          "voter-oracle",
          "permanent",
          input.sourceType,
          input.sourceId,
        );
      }
    }
    return true;
  }

  async applyVerdictEffectsInTransaction(tx: DatabaseTransaction, verdict: OfficialGloryVerdict): Promise<boolean> {
    if (!(await this.repository.beginVerdictApplication(tx, verdict.sourceType, verdict.sourceId))) return false;
    for (const creator of verdict.creators) {
      await this.repository.registerCreatorResult(tx, {
        sourceType: verdict.sourceType,
        sourceId: verdict.sourceId,
        userId: creator.userId,
        outcome: creator.outcome,
        comeback: creator.comeback ?? false,
        occurredAt: verdict.occurredAt,
      });
    }
    for (const prediction of verdict.predictions) {
      await this.recordPredictionInTransaction(tx, {
        ...prediction,
        sourceType: verdict.sourceType,
        sourceId: verdict.sourceId,
        occurredAt: verdict.occurredAt,
      });
    }
    for (const userId of new Set(verdict.decisiveVoterIds ?? [])) {
      await this.repository.applyDecisiveVoteInTransaction(tx, userId, verdict.sourceType, verdict.sourceId);
    }
    return true;
  }

  async compensateFlairInTransaction(
    tx: DatabaseTransaction,
    userId: string,
    sourceId: string,
    delta: number,
  ): Promise<boolean> {
    if (!Number.isSafeInteger(delta) || delta === 0) {
      throw new ConflictException("La correction de flair doit être un entier non nul.");
    }
    const result = await tx.query(
      `insert into flair_ledger (user_id, source_type, source_id, delta)
       values ($1, 'compensation', $2, $3)
       on conflict (user_id, source_type, source_id) do nothing returning id`,
      [userId, sourceId, delta],
    );
    return result.rowCount === 1;
  }

  awardInTransaction(
    tx: DatabaseTransaction,
    userId: string,
    awardCode: string,
    seasonKey: string,
    sourceType: string,
    sourceId: string,
  ): Promise<boolean> {
    return this.awardWithNotification(tx, userId, awardCode, seasonKey, sourceType, sourceId);
  }

  private async awardWithNotification(
    tx: DatabaseTransaction,
    userId: string,
    awardCode: string,
    seasonKey: string,
    sourceType: string,
    sourceId: string,
  ): Promise<boolean> {
    const awarded = await this.repository.awardInTransaction(
      tx,
      userId,
      awardCode,
      seasonKey,
      sourceType,
      sourceId,
    );
    if (awarded) {
      await this.notifications.notifyInTransaction(tx, {
        recipientId: userId,
        eventKey: `glory:${userId}:${awardCode}:${seasonKey}:${sourceType}:${sourceId}`,
        category: "badge",
        title: "Nouvelle récompense",
        body: "Tu as remporté une nouvelle distinction.",
        routeType: "profile",
        routeId: userId,
      });
    }
    return awarded;
  }

  async drawPeopleJury(battleId: string): Promise<{
    status: JuryDraw["status"];
    candidateHash: string;
    seedCommitment: string;
    invitationsStarted: boolean;
  }> {
    if (!this.config.jwtSecret) {
      throw new ServiceUnavailableException("Le tirage du Jury est indisponible : la clé de scellement n’est pas configurée.");
    }
    const existing = await this.repository.getJuryDraw(battleId);
    if (existing && existing.status !== "committed") return publicDraw(existing);

    let draw = existing;
    if (!draw) {
      const spectatorIds = await this.battles.eligiblePeopleJurySpectators(battleId);
      const flairBalances = await this.repository.getTopFlairBalances(spectatorIds);
      const candidates = topJuryCandidates(spectatorIds.map((userId) => ({
        userId,
        flair: flairBalances.get(userId) ?? 0,
      })));
      const candidateHash = candidateSnapshotHash(candidates);
      const seed = randomBytes(32);
      const seedCommitment = createHash("sha256")
        .update(candidateHash)
        .update(":")
        .update(seed)
        .digest("hex");
      draw = await this.repository.transaction((tx) =>
        this.repository.createJurySnapshotInTransaction(tx, {
          id: randomUUID(),
          battleId,
          candidateHash,
          seedCommitment,
          seedCiphertext: encryptSeed(seed, this.config.jwtSecret),
          status: "committed",
          candidates: candidates.map((candidate, index) => ({
            ...candidate,
            snapshotRank: index + 1,
          })),
        }),
      );
    }
    if (draw.status !== "committed") return publicDraw(draw);

    const seed = decryptSeed(draw.seedCiphertext, this.config.jwtSecret);
    const candidates = await this.repository.getJuryCandidates(draw.id);
    const orderedUserIds = candidates
      .sort((left, right) => drawOrder(seed, left.userId).localeCompare(drawOrder(seed, right.userId)))
      .map((candidate) => candidate.userId);
    await this.repository.transaction((tx) =>
      this.repository.applyJuryOrderInTransaction(tx, draw!.id, orderedUserIds),
    );
    const completed = await this.repository.getJuryDraw(battleId);
    if (!completed) throw new NotFoundException("Le tirage du Jury du Peuple est introuvable.");
    if (completed.status === "inviting" || completed.status === "complete") {
      await this.notifyPendingJuryInvitations(completed.id);
    }
    return publicDraw(completed);
  }

  private async notifyPendingJuryInvitations(drawId: string): Promise<void> {
    const invitations = await this.repository.pendingJuryInvitationsForDraw(drawId);
    if (invitations.length === 0) return;
    await this.repository.transaction(async (tx) => {
      for (const invitation of invitations) {
        await this.notifications.notifyInTransaction(tx, {
          recipientId: invitation.userId,
          eventKey: `people-jury-invitation:${invitation.id}`,
          category: "live",
          title: "Tu es invité au Jury du Peuple",
          body: "Accepte ou refuse ton invitation depuis ton profil.",
          routeType: "jury_invitation",
          routeId: invitation.id,
        });
      }
    });
  }
}

function missingActivityDays(lastDay: string | null, currentDay: string, count: number): string[] {
  if (!lastDay || count === 0) return [];
  const date = new Date(`${lastDay}T00:00:00.000Z`);
  if (!Number.isFinite(date.getTime())) throw new ConflictException("La date de dernière activité est invalide.");
  return Array.from({ length: count }, (_, index) => {
    const missed = new Date(date);
    missed.setUTCDate(missed.getUTCDate() + index + 1);
    const day = missed.toISOString().slice(0, 10);
    if (day >= currentDay) throw new ConflictException("La série quotidienne contient une date incohérente.");
    return day;
  });
}

function encryptSeed(seed: Buffer, secret: string): Buffer {
  const key = createHash("sha256").update("arene:people-jury-seed:v1:").update(secret).digest();
  const nonce = randomBytes(12);
  const cipher = createCipheriv("aes-256-gcm", key, nonce);
  const encrypted = Buffer.concat([cipher.update(seed), cipher.final()]);
  return Buffer.concat([nonce, cipher.getAuthTag(), encrypted]);
}

function decryptSeed(encrypted: Buffer, secret: string): Buffer {
  const key = createHash("sha256").update("arene:people-jury-seed:v1:").update(secret).digest();
  const nonce = encrypted.subarray(0, 12);
  const tag = encrypted.subarray(12, 28);
  const decipher = createDecipheriv("aes-256-gcm", key, nonce);
  decipher.setAuthTag(tag);
  return Buffer.concat([decipher.update(encrypted.subarray(28)), decipher.final()]);
}

function drawOrder(seed: Buffer, userId: string): string {
  return createHmac("sha256", seed).update(userId).digest("hex");
}

function publicDraw(draw: JuryDraw) {
  return {
    status: draw.status,
    candidateHash: draw.candidateHash,
    seedCommitment: draw.seedCommitment,
    invitationsStarted: draw.status === "inviting" || draw.status === "complete",
  };
}
