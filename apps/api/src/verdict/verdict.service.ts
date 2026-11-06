import {
  BadRequestException,
  ConflictException,
  Inject,
  Injectable,
  NotFoundException,
  type OnModuleDestroy,
  type OnModuleInit,
} from "@nestjs/common";
import type { VerdictEvent } from "@arene/contracts";
import { randomUUID } from "node:crypto";
import { Subject } from "rxjs";
import { BattlesService } from "../battle/battles.service.ts";
import { CLOCK, type Clock } from "../clock.ts";
import { CONFIG, type AppConfig } from "../config.ts";
import type { DatabaseTransaction } from "../db/database.ts";
import { isVerdictHourReached } from "../duels/duels.ts";
import { DuelsService, VERDICT_VOTE_CANDIDATE_ID } from "../duels/duels.service.ts";
import type { DuelVerdictCursor } from "../duels/duels.repository.ts";
import { beninActivityDay } from "../glory/glory.ts";
import { GloryService } from "../glory/glory.service.ts";
import type { OfficialGloryVerdict } from "../glory/glory.service.ts";
import { SeasonsService } from "../seasons/seasons.service.ts";
import { NotificationsService } from "../notifications/push-sender.ts";
import {
  calculatePublicVerdict,
  decryptVerdict,
  encryptVerdictParts,
  isDecisiveVote,
  processIndependently,
  verdictDaySummaryText,
} from "./verdict.ts";
import { VerdictRepository, type SealedVerdict } from "./verdict.repository.ts";

type VerdictEffects = Pick<OfficialGloryVerdict, "creators" | "predictions" | "decisiveVoterIds"> & {
  votedUserIds?: string[];
};

type PublicVerdictResult =
  | {
      sourceType: "duel";
      sourceId: string;
      decidedAt: string;
      candidateAId: string;
      candidateBId: string;
      winnerId: string | null;
      votesA: number;
      votesB: number;
      voteMargin?: number;
    }
  | {
      sourceType: "battle";
      sourceId: string;
      decidedAt: string;
      winnerId: string;
      winnerSide: "A" | "B";
      pointsA: number;
      pointsB: number;
      votesA: number;
      votesB: number;
      specialEvent: boolean;
    };

type StoredVerdictPayload = { result: PublicVerdictResult; effects: VerdictEffects };
type VerdictDuelResponse = Awaited<ReturnType<DuelsService["verdictDuel"]>>;

type TodayVerdictCursor = DuelVerdictCursor;

@Injectable()
export class VerdictService implements OnModuleInit, OnModuleDestroy {
  readonly broadcasts = new Subject<VerdictEvent>();

  private readonly repository: VerdictRepository;
  private readonly duels: DuelsService;
  private readonly battles: BattlesService;
  private readonly glory: GloryService;
  private readonly seasons: SeasonsService;
  private readonly clock: Clock;
  private readonly config: AppConfig;
  private readonly notifications: NotificationsService;
  private timer: NodeJS.Timeout | undefined;
  private processing = false;

  constructor(
    repository: VerdictRepository,
    duels: DuelsService,
    glory: GloryService,
    seasons: SeasonsService,
    battles: BattlesService,
    @Inject(CLOCK) clock: Clock,
    @Inject(CONFIG) config: AppConfig,
    notifications: NotificationsService,
  ) {
    this.repository = repository;
    this.duels = duels;
    this.battles = battles;
    this.glory = glory;
    this.seasons = seasons;
    this.clock = clock;
    this.config = config;
    this.notifications = notifications;
  }

  onModuleInit(): void {
    if (this.config.tickMs > 0) {
      this.timer = setInterval(() => {
        void this.processDue().catch((error: unknown) => {
          console.error("Traitement des verdicts en échec ; nouvel essai au prochain passage", error);
        });
      }, Math.max(this.config.tickMs, 1000));
    }
  }

  onModuleDestroy(): void {
    clearInterval(this.timer);
  }

  async getVerdict(id: string, viewerId: string) {
    const verdict = await this.repository.verdict(id);
    if (!verdict) throw new NotFoundException("Ce verdict est introuvable.");
    const duel = verdict.sourceType === "duel"
      ? await this.duels.verdictDuel(verdict.sourceId, viewerId)
      : undefined;
    return this.presentVerdict(verdict, viewerId, duel);
  }

  async getVerdictBySource(sourceType: "duel" | "battle", sourceId: string, viewerId: string) {
    const duel = sourceType === "duel"
      ? await this.duels.verdictDuel(sourceId, viewerId)
      : undefined;
    const verdict = await this.repository.verdictBySource(sourceType, sourceId);
    if (!verdict) throw new NotFoundException("Aucun verdict n’est encore disponible pour cette source.");
    return this.presentVerdict(verdict, viewerId, duel);
  }

  async getToday(viewerId: string, cursorInput?: string, limitInput = 20) {
    const cursor = decodeTodayCursor(cursorInput);
    if (cursorInput && !cursor) throw new BadRequestException("Le curseur des verdicts est invalide.");
    if (!Number.isSafeInteger(limitInput) || limitInput < 1) {
      throw new BadRequestException("La taille de page des verdicts est invalide.");
    }
    const limit = Math.min(limitInput, 50);
    const activityDay = beninActivityDay(this.clock.now());
    const page = await this.duels.verdictsForDay(
      activityDay,
      viewerId,
      cursor,
      limit,
    );
    const summary = await this.glory.verdictDaySummary(viewerId, activityDay);
    const verdicts = await this.repository.verdictsForSources("duel", page.items.map((duel) => duel.id));
    const bySourceId = new Map(verdicts.map((verdict) => [verdict.sourceId, verdict]));
    const items = await Promise.all(page.items.map(async (duel) => {
      const verdict = bySourceId.get(duel.id);
      if (!verdict) {
        return {
          id: null,
          sourceType: "duel" as const,
          sourceId: duel.id,
          status: "pending" as const,
          revealAt: duel.verdictAt,
          duel,
          myVoteCandidateId: null,
          isDecisiveVoter: false,
        };
      }
      return this.presentVerdict(
        verdict,
        viewerId,
        duel,
      );
    }));
    return {
      items,
      nextCursor: page.nextCursor ? encodeTodayCursor(page.nextCursor) : null,
      summary: { ...summary, text: verdictDaySummaryText(summary) },
    };
  }

  private async presentVerdict(
    verdict: SealedVerdict,
    viewerId: string,
    duel?: VerdictDuelResponse,
  ) {
    const duelFields = duel
      ? {
          duel,
          myVoteCandidateId: null as string | null,
          isDecisiveVoter: false,
        }
      : {};
    if (verdict.status === "sealed") {
      return {
        id: verdict.id,
        sourceType: verdict.sourceType,
        sourceId: verdict.sourceId,
        status: verdict.status,
        revealAt: verdict.revealAt,
        sealed: {
          nonce: verdict.nonce.toString("base64url"),
          ciphertext: verdict.ciphertext.toString("base64url"),
          authTag: verdict.authTag.toString("base64url"),
        },
        ...duelFields,
      };
    }
    if (!verdict.encryptionKey || !verdict.revealedAt) {
      throw new ConflictException("La clé du verdict révélé est indisponible.");
    }
    return {
      id: verdict.id,
      sourceType: verdict.sourceType,
      sourceId: verdict.sourceId,
      status: verdict.status,
      revealAt: verdict.revealAt,
      revealedAt: verdict.revealedAt,
      key: verdict.encryptionKey.toString("base64url"),
      result: publicResult(storedPublicPayload(verdict).result),
      ...await this.personalVerdictFields(verdict, viewerId, duel),
    };
  }

  private async personalVerdictFields(
    verdict: SealedVerdict,
    viewerId: string,
    duel?: VerdictDuelResponse,
  ) {
    if (!duel) return {};
    const myVoteCandidateId = (duel as VerdictDuelResponse & {
      [VERDICT_VOTE_CANDIDATE_ID]?: string | null;
    })[VERDICT_VOTE_CANDIDATE_ID] ?? null;
    const result = publicResult(storedPublicPayload(verdict).result);
    const personal = await this.glory.verdictPersonalDetails(viewerId, verdict.sourceId);
    return {
      duel,
      myVoteCandidateId,
      isDecisiveVoter: isDecisiveVote(result, myVoteCandidateId),
      predictionCorrect: personal.predictionCorrect,
      flairEarned: personal.flairEarned,
      badgesEarned: personal.badges,
    };
  }

  async processDue(): Promise<void> {
    if (this.processing) return;
    this.processing = true;
    try {
      const now = this.clock.now();
      await this.seasons.activateDueMatches(now);
      await processIndependently(
        await this.duels.dueVerdictIds(now),
        async (duelId) => {
          const sealed = await this.sealDuel(duelId, now);
          if (sealed) this.broadcasts.next(toSealedBroadcast(sealed));
        },
        (duelId, error) => {
          console.error(`Scellement du verdict du duel ${duelId} en échec ; nouvel essai au prochain passage.`, error);
        },
      );
      await processIndependently(
        await this.battles.dueVerdictIds(),
        async (battleId) => {
          const sealed = await this.sealBattle(battleId);
          if (sealed) this.broadcasts.next(toSealedBroadcast(sealed));
        },
        (battleId, error) => {
          console.error(`Scellement du verdict du direct ${battleId} en échec ; nouvel essai au prochain passage.`, error);
        },
      );
      const dueSealed = await this.repository.dueSealed(this.clock.now());
      await processIndependently(
        dueSealed,
        async (verdictId) => {
          const revealed = await this.repository.transaction((tx) =>
            this.repository.revealInTransaction(tx, verdictId, this.clock.now(), (verdict) =>
              this.applyRevealedEffectsInTransaction(tx, verdict),
            ),
          );
          if (revealed?.encryptionKey) this.broadcasts.next(toRevealedBroadcast(revealed));
        },
        (verdictId, error) => {
          console.error(`Révélation du verdict ${verdictId} en échec ; nouvel essai au prochain passage.`, error);
        },
      );
      if (isVerdictHourReached(now) && (await this.repository.dueSealed(this.clock.now())).length === 0) {
        await this.notifyVerdictDay(now);
      }
    } finally {
      this.processing = false;
    }
  }

  private async notifyVerdictDay(now: Date): Promise<void> {
    const activityDay = beninActivityDay(now);
    const recipients = await this.duels.verdictParticipantsForDay(activityDay);
    await Promise.all(recipients.map((recipientId) => this.notifications.notify({
      recipientId,
      eventKey: `verdict-day:${activityDay}:${recipientId}`,
      category: "duel_verdict",
      title: "Les verdicts du soir sont tombés",
      body: "Découvre les verdicts de tous les duels du jour.",
      routeType: "verdict_today",
      routeId: activityDay,
    })));
  }

  async triggerBattleTruth(battleId: string): Promise<{ verdictId: string }> {
    if (this.processing) throw new ConflictException("Le traitement d’un verdict est déjà en cours.");
    this.processing = true;
    try {
      const current = await this.repository.verdictBySource("battle", battleId);
      if (current?.status === "revealed") return { verdictId: current.id };

      const preview = this.battles.previewTruth(battleId);
      const sealed = current ?? (await this.sealBattle(battleId, preview));
      const persisted = sealed ?? (await this.repository.verdictBySource("battle", battleId));
      if (!persisted) throw new ConflictException("Le paquet du verdict du direct n’a pas été conservé.");

      await this.battles.triggerMoment(battleId, "TRUTH");
      if (persisted.status === "sealed") this.broadcasts.next(toSealedBroadcast(persisted));
      const revealed = await this.repository.transaction((tx) =>
        this.repository.revealInTransaction(tx, persisted.id, this.clock.now(), (verdict) =>
          this.applyRevealedEffectsInTransaction(tx, verdict),
        ),
      );
      if (revealed?.encryptionKey) this.broadcasts.next(toRevealedBroadcast(revealed));
      return { verdictId: persisted.id };
    } finally {
      this.processing = false;
    }
  }

  private async sealDuel(duelId: string, now: Date): Promise<SealedVerdict | null> {
    return this.repository.transaction(async (tx) => {
      const existing = await tx.query<{ id: string }>(
        `select id from verdicts where source_type = 'duel' and source_id = $1 for update`,
        [duelId],
      );
      if (existing.rows[0]) return null;

      const snapshot = await this.duels.officialSnapshotInTransaction(tx, duelId, now);
      const votesA = snapshot.votes.filter((vote) => vote.candidateId === snapshot.creatorAId).length;
      const votesB = snapshot.votes.filter((vote) => vote.candidateId === snapshot.creatorBId).length;
      const result = calculatePublicVerdict(
        {
          candidateAId: snapshot.creatorAId,
          candidateBId: snapshot.creatorBId,
          votesA,
          votesB,
        },
        snapshot.votes.map((vote) => ({ voterId: vote.userId, candidateId: vote.candidateId })),
      );
      const effects: VerdictEffects = {
        creators: result.winnerId
          ? [
              { userId: snapshot.creatorAId, outcome: result.winnerId === snapshot.creatorAId ? "won" : "lost" },
              { userId: snapshot.creatorBId, outcome: result.winnerId === snapshot.creatorBId ? "won" : "lost" },
            ]
          : [],
        predictions: snapshot.predictions.map((prediction) => ({
          userId: prediction.userId,
          correct: prediction.candidateId === result.winnerId,
        })),
        decisiveVoterIds: result.decisiveVoterIds,
        votedUserIds: [...new Set(snapshot.votes.map((vote) => vote.userId))],
      };
      const encrypted = encryptVerdictParts(
        {
          sourceType: "duel",
          sourceId: snapshot.id,
          decidedAt: now.toISOString(),
          candidateAId: snapshot.creatorAId,
          candidateBId: snapshot.creatorBId,
          winnerId: result.winnerId,
          votesA,
          votesB,
        } satisfies PublicVerdictResult,
        effects,
      );
      const verdict = await this.repository.saveSealedInTransaction(tx, {
        id: randomUUID(),
        sourceType: "duel",
        sourceId: snapshot.id,
        revealAt: snapshot.verdictAt,
        ...encrypted.publicPayload,
        encryptionKey: encrypted.publicKey,
        effectsNonce: encrypted.encryptedEffects.nonce,
        effectsCiphertext: encrypted.encryptedEffects.ciphertext,
        effectsAuthTag: encrypted.encryptedEffects.authTag,
        effectsEncryptionKey: encrypted.effectsKey,
      });
      return verdict;
    });
  }

  private async sealBattle(
    battleId: string,
    truthPreview?: ReturnType<BattlesService["previewTruth"]>,
  ): Promise<SealedVerdict | null> {
    return this.repository.transaction(async (tx) => {
      const existing = await tx.query<{ id: string }>(
        `select id from verdicts where source_type = 'battle' and source_id = $1 for update`,
        [battleId],
      );
      if (existing.rows[0]) return null;

      let creatorAId: string;
      let creatorBId: string;
      let specialEvent: boolean;
      let winnerSide: "A" | "B";
      let pointsA: number;
      let pointsB: number;
      let decidedAt: Date;
      if (truthPreview) {
        const context = await this.battles.verdictContextInTransaction(tx, battleId);
        creatorAId = context.creatorAId;
        creatorBId = context.creatorBId;
        specialEvent = context.specialEvent;
        winnerSide = truthPreview.winnerSide;
        pointsA = truthPreview.pointsA;
        pointsB = truthPreview.pointsB;
        decidedAt = truthPreview.decidedAt;
      } else {
        const snapshot = await this.battles.officialSnapshotInTransaction(tx, battleId);
        creatorAId = snapshot.creatorAId;
        creatorBId = snapshot.creatorBId;
        specialEvent = snapshot.specialEvent;
        winnerSide = snapshot.winnerSide;
        pointsA = snapshot.pointsA;
        pointsB = snapshot.pointsB;
        decidedAt = snapshot.decidedAt;
      }
      if (
        pointsA === pointsB ||
        (winnerSide === "A" && pointsA < pointsB) ||
        (winnerSide === "B" && pointsB < pointsA)
      ) {
        throw new ConflictException("Le résultat final de la bataille est incohérent.");
      }
      const winnerId = winnerSide === "A" ? creatorAId : creatorBId;
      const counts = await this.battles.voteCountsInTransaction(tx, battleId);
      const result: PublicVerdictResult = {
          sourceType: "battle",
          sourceId: battleId,
          decidedAt: decidedAt.toISOString(),
          winnerId,
          winnerSide,
          pointsA,
          pointsB,
          votesA: counts.votesA,
          votesB: counts.votesB,
          specialEvent,
      };
      const effects: VerdictEffects = {
          creators: [
            { userId: creatorAId, outcome: winnerSide === "A" ? "won" : "lost" },
            { userId: creatorBId, outcome: winnerSide === "B" ? "won" : "lost" },
          ],
          predictions: [],
          decisiveVoterIds: [],
          votedUserIds: [],
      };
      const encrypted = encryptVerdictParts(result, effects);
      const verdict = await this.repository.saveSealedInTransaction(tx, {
        id: randomUUID(),
        sourceType: "battle",
        sourceId: battleId,
        revealAt: decidedAt,
        ...encrypted.publicPayload,
        encryptionKey: encrypted.publicKey,
        effectsNonce: encrypted.encryptedEffects.nonce,
        effectsCiphertext: encrypted.encryptedEffects.ciphertext,
        effectsAuthTag: encrypted.encryptedEffects.authTag,
        effectsEncryptionKey: encrypted.effectsKey,
      });
      return verdict;
    });
  }

  private async applyRevealedEffectsInTransaction(
    tx: DatabaseTransaction,
    verdict: SealedVerdict,
  ): Promise<void> {
    const payload = storedPayload(verdict);
    const { result, effects } = payload;
    const occurredAt = new Date(result.decidedAt);
    if (Number.isNaN(occurredAt.getTime())) {
      throw new ConflictException("La date du verdict scellé est invalide.");
    }

    if (result.sourceType === "duel") {
      await tx.query(
        `insert into duel_official_results (duel_id, verdict_id, winner_id, votes_a, votes_b, decided_at)
         values ($1, $2, $3, $4, $5, $6)`,
        [result.sourceId, verdict.id, result.winnerId, result.votesA, result.votesB, occurredAt],
      );
      await this.duels.markCompletedInTransaction(tx, result.sourceId);
      if (result.winnerId) {
        await this.seasons.applyOutcomeForEventInTransaction(tx, {
          sourceType: "duel",
          sourceId: result.sourceId,
          winnerId: result.winnerId,
        });
      }
    } else {
      await tx.query(
        `insert into battle_official_results
           (battle_id, verdict_id, winner_side, points_a, points_b, decided_at)
         values ($1, $2, $3, $4, $5, $6)`,
        [result.sourceId, verdict.id, result.winnerSide, result.pointsA, result.pointsB, occurredAt],
      );
      await this.seasons.applyOutcomeForEventInTransaction(tx, {
        sourceType: "battle",
        sourceId: result.sourceId,
        winnerId: result.winnerId,
      });
      await this.glory.revealPeopleJuryInTransaction(tx, result.sourceId);
    }
    await this.glory.applyVerdictEffectsInTransaction(tx, {
      sourceType: result.sourceType,
      sourceId: result.sourceId,
      occurredAt,
      ...effects,
    });
    if (result.sourceType === "duel") {
      const recipients = new Set(effects.votedUserIds ?? []);
      for (const userId of recipients) {
        await this.notifications.notifyInTransaction(tx, {
          recipientId: userId,
          eventKey: `duel-verdict:${result.sourceId}:${userId}`,
          category: "duel_verdict",
          title: "Ton duel : le verdict est tombé",
          body: "Découvre le verdict en cérémonie.",
          routeType: "ceremony",
          routeId: result.sourceId,
        });
      }
      for (const userId of new Set(effects.decisiveVoterIds ?? [])) {
        await this.notifications.notifyInTransaction(tx, {
          recipientId: userId,
          eventKey: `decisive-vote:${result.sourceId}:${userId}`,
          category: "decisive_vote",
          title: "Ta voix a compté",
          body: "Ta voix fait partie des voix décisives de ce duel.",
          routeType: "ceremony",
          routeId: result.sourceId,
        });
      }
    }
  }
}

function toSealedBroadcast(verdict: SealedVerdict): Extract<VerdictEvent, { type: "VERDICT_SEALED" }> {
  return {
    type: "VERDICT_SEALED",
    verdictId: verdict.id,
    sourceType: verdict.sourceType,
    sourceId: verdict.sourceId,
    seq: 1,
    at: verdict.createdAt.toISOString(),
    revealAt: verdict.revealAt.toISOString(),
    nonce: verdict.nonce.toString("base64url"),
    ciphertext: verdict.ciphertext.toString("base64url"),
    authTag: verdict.authTag.toString("base64url"),
  };
}

function toRevealedBroadcast(verdict: SealedVerdict): Extract<VerdictEvent, { type: "VERDICT_REVEALED" }> {
  if (!verdict.encryptionKey || !verdict.revealedAt) throw new ConflictException("La clé du verdict n’a pas été libérée.");
  const resultJson = JSON.stringify(publicResult(storedPublicPayload(verdict).result));
  if (resultJson === undefined) throw new ConflictException("Le résultat du verdict ne peut pas être diffusé.");
  return {
    type: "VERDICT_REVEALED",
    verdictId: verdict.id,
    sourceType: verdict.sourceType,
    sourceId: verdict.sourceId,
    seq: 2,
    at: verdict.revealedAt.toISOString(),
    revealedAt: verdict.revealedAt.toISOString(),
    key: verdict.encryptionKey.toString("base64url"),
    resultJson,
  };
}

function storedPublicPayload(verdict: SealedVerdict): StoredVerdictPayload {
  if (!verdict.encryptionKey) throw new ConflictException("La clé du verdict scellé est indisponible.");
  const decoded = decryptVerdict(
    { nonce: verdict.nonce, ciphertext: verdict.ciphertext, authTag: verdict.authTag },
    verdict.encryptionKey,
  );
  if (typeof decoded === "object" && decoded !== null && "result" in decoded && "effects" in decoded) {
    assertPublicResult(decoded.result, verdict);
    return { result: decoded.result as PublicVerdictResult, effects: {} as VerdictEffects };
  }
  assertPublicResult(decoded, verdict);
  return { result: decoded as PublicVerdictResult, effects: {} as VerdictEffects };
}

function storedPayload(verdict: SealedVerdict): StoredVerdictPayload {
  const { result } = storedPublicPayload(verdict);
  const hasPrivateEffects = [
    verdict.effectsNonce,
    verdict.effectsCiphertext,
    verdict.effectsAuthTag,
    verdict.effectsEncryptionKey,
  ].every((value) => value !== null);
  const hasPartialPrivateEffects = [
    verdict.effectsNonce,
    verdict.effectsCiphertext,
    verdict.effectsAuthTag,
    verdict.effectsEncryptionKey,
  ].some((value) => value !== null);
  if (hasPartialPrivateEffects && !hasPrivateEffects) {
    throw new ConflictException("Les effets privés du verdict sont incomplets.");
  }
  if (hasPrivateEffects) {
    const effects = decryptVerdict(
      { nonce: verdict.effectsNonce!, ciphertext: verdict.effectsCiphertext!, authTag: verdict.effectsAuthTag! },
      verdict.effectsEncryptionKey!,
    );
    assertVerdictEffects(effects);
    return { result, effects: effects as VerdictEffects };
  }

  if (!verdict.encryptionKey) throw new ConflictException("La clé du verdict scellé est indisponible.");
  const decoded = decryptVerdict(
    { nonce: verdict.nonce, ciphertext: verdict.ciphertext, authTag: verdict.authTag },
    verdict.encryptionKey,
  );
  if (typeof decoded !== "object" || decoded === null || !("result" in decoded) || !("effects" in decoded)) {
    throw new ConflictException("Le contenu authentifié du verdict historique est invalide.");
  }
  assertPublicResult(decoded.result, verdict);
  assertVerdictEffects(decoded.effects);
  return { result: decoded.result as PublicVerdictResult, effects: decoded.effects as VerdictEffects };
}

function assertPublicResult(decoded: unknown, verdict: SealedVerdict): asserts decoded is PublicVerdictResult {
  if (
    typeof decoded !== "object" ||
    decoded === null ||
    !("sourceType" in decoded) ||
    decoded.sourceType !== verdict.sourceType ||
    !("sourceId" in decoded) ||
    decoded.sourceId !== verdict.sourceId
  ) {
    throw new ConflictException("Le résultat authentifié du verdict est invalide.");
  }
}

function assertVerdictEffects(value: unknown): asserts value is VerdictEffects {
  if (
    typeof value !== "object" ||
    value === null ||
    !("creators" in value) ||
    !Array.isArray(value.creators) ||
    !("predictions" in value) ||
    !Array.isArray(value.predictions) ||
    !("decisiveVoterIds" in value) ||
    !Array.isArray(value.decisiveVoterIds) ||
    ("votes" in value && !Array.isArray(value.votes))
  ) {
    throw new ConflictException("Les effets authentifiés du verdict sont invalides.");
  }
}

function publicResult(result: PublicVerdictResult): PublicVerdictResult {
  if (result.sourceType === "duel") {
    return {
      sourceType: result.sourceType,
      sourceId: result.sourceId,
      decidedAt: result.decidedAt,
      candidateAId: result.candidateAId,
      candidateBId: result.candidateBId,
      winnerId: result.winnerId,
      votesA: result.votesA,
      votesB: result.votesB,
      voteMargin: Math.abs(result.votesA - result.votesB),
    };
  }
  return {
    sourceType: result.sourceType,
    sourceId: result.sourceId,
    decidedAt: result.decidedAt,
    winnerId: result.winnerId,
    winnerSide: result.winnerSide,
    pointsA: result.pointsA,
    pointsB: result.pointsB,
    votesA: result.votesA,
    votesB: result.votesB,
    specialEvent: result.specialEvent,
  };
}

function decodeTodayCursor(value: string | undefined): TodayVerdictCursor | null {
  if (!value || value.length > 512) return null;
  try {
    const parsed: unknown = JSON.parse(Buffer.from(value, "base64url").toString("utf8"));
    if (
      typeof parsed !== "object" ||
      parsed === null ||
      !("verdictAt" in parsed) ||
      !("id" in parsed) ||
      typeof parsed.verdictAt !== "string" ||
      typeof parsed.id !== "string" ||
      !/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/iu.test(parsed.id)
    ) return null;
    const verdictAt = new Date(parsed.verdictAt);
    if (!Number.isFinite(verdictAt.getTime())) return null;
    return { verdictAt, id: parsed.id };
  } catch {
    return null;
  }
}

function encodeTodayCursor(cursor: TodayVerdictCursor): string {
  return Buffer.from(JSON.stringify({ verdictAt: cursor.verdictAt.toISOString(), id: cursor.id })).toString("base64url");
}
