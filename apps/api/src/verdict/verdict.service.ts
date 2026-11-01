import { ConflictException, Inject, Injectable, NotFoundException, type OnModuleDestroy, type OnModuleInit } from "@nestjs/common";
import type { VerdictEvent } from "@arene/contracts";
import { randomBytes, randomUUID } from "node:crypto";
import { Subject } from "rxjs";
import { BattlesService } from "../battle/battles.service.ts";
import { CLOCK, type Clock } from "../clock.ts";
import { CONFIG, type AppConfig } from "../config.ts";
import type { DatabaseTransaction } from "../db/database.ts";
import { DuelsService } from "../duels/duels.service.ts";
import { GloryService } from "../glory/glory.service.ts";
import type { OfficialGloryVerdict } from "../glory/glory.service.ts";
import { SeasonsService } from "../seasons/seasons.service.ts";
import { NotificationsService } from "../notifications/push-sender.ts";
import { calculatePublicVerdict, decryptVerdict, encryptVerdict } from "./verdict.ts";
import { VerdictRepository, type SealedVerdict } from "./verdict.repository.ts";

type VerdictEffects = Pick<OfficialGloryVerdict, "creators" | "predictions" | "decisiveVoterIds"> & {
  votedUserIds?: string[];
};

type StoredVerdictPayload =
  | {
      result: {
        sourceType: "duel";
        sourceId: string;
        decidedAt: string;
        candidateAId: string;
        candidateBId: string;
        winnerId: string | null;
        votesA: number;
        votesB: number;
        decisiveVoterIds: string[];
      };
      effects: VerdictEffects;
    }
  | {
      result: {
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
        decisiveVoterIds: [];
      };
      effects: VerdictEffects;
    };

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

  async getVerdict(id: string) {
    const verdict = await this.repository.verdict(id);
    if (!verdict) throw new NotFoundException("Ce verdict est introuvable.");
    return this.presentVerdict(verdict);
  }

  async getVerdictBySource(sourceType: "duel" | "battle", sourceId: string) {
    const verdict = await this.repository.verdictBySource(sourceType, sourceId);
    if (!verdict) throw new NotFoundException("Aucun verdict n’est encore disponible pour cette source.");
    return this.presentVerdict(verdict);
  }

  private presentVerdict(verdict: SealedVerdict) {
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
      result: storedPayload(verdict).result,
    };
  }

  async processDue(): Promise<void> {
    if (this.processing) return;
    this.processing = true;
    try {
      const now = this.clock.now();
      for (const duelId of await this.duels.dueVerdictIds(now)) {
        const sealed = await this.sealDuel(duelId, now);
        if (sealed) this.broadcasts.next(toSealedBroadcast(sealed));
      }
      for (const battleId of await this.battles.dueVerdictIds()) {
        const sealed = await this.sealBattle(battleId);
        if (sealed) this.broadcasts.next(toSealedBroadcast(sealed));
      }
      for (const verdictId of await this.repository.dueSealed(this.clock.now())) {
        const revealed = await this.repository.transaction((tx) =>
          this.repository.revealInTransaction(tx, verdictId, this.clock.now(), (verdict) =>
            this.applyRevealedEffectsInTransaction(tx, verdict),
          ),
        );
        if (revealed?.encryptionKey) this.broadcasts.next(toRevealedBroadcast(revealed));
      }
    } finally {
      this.processing = false;
    }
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
      const nowKey = randomBytes(32);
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
      const sealed = encryptVerdict(
        {
          result: {
            sourceType: "duel",
            sourceId: snapshot.id,
            decidedAt: now.toISOString(),
            candidateAId: snapshot.creatorAId,
            candidateBId: snapshot.creatorBId,
            winnerId: result.winnerId,
            votesA,
            votesB,
            decisiveVoterIds: result.decisiveVoterIds,
          },
          effects,
        } satisfies StoredVerdictPayload,
        nowKey,
      );
      const verdict = await this.repository.saveSealedInTransaction(tx, {
        id: randomUUID(),
        sourceType: "duel",
        sourceId: snapshot.id,
        revealAt: snapshot.verdictAt,
        ...sealed,
        encryptionKey: nowKey,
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
      const encryptionKey = randomBytes(32);
      const payload: StoredVerdictPayload = {
        result: {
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
          decisiveVoterIds: [],
        },
        effects: {
          creators: [
            { userId: creatorAId, outcome: winnerSide === "A" ? "won" : "lost" },
            { userId: creatorBId, outcome: winnerSide === "B" ? "won" : "lost" },
          ],
          predictions: [],
          decisiveVoterIds: [],
          votedUserIds: [],
        },
      };
      const sealed = encryptVerdict(payload, encryptionKey);
      const verdict = await this.repository.saveSealedInTransaction(tx, {
        id: randomUUID(),
        sourceType: "battle",
        sourceId: battleId,
        revealAt: decidedAt,
        ...sealed,
        encryptionKey,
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
    }
    await this.glory.applyVerdictEffectsInTransaction(tx, {
      sourceType: result.sourceType,
      sourceId: result.sourceId,
      occurredAt,
      ...effects,
    });
    if (result.sourceType === "duel") {
      const recipients = new Set([
        ...effects.creators.map((creator) => creator.userId),
        ...(effects.votedUserIds ?? []),
      ]);
      for (const userId of recipients) {
        await this.notifications.notifyInTransaction(tx, {
          recipientId: userId,
          eventKey: `duel-verdict:${result.sourceId}:${userId}`,
          category: "duel_verdict",
          title: "Verdict révélé",
          body: "Le verdict officiel du duel est maintenant disponible.",
          routeType: "duel",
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
          routeType: "duel",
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
  const resultJson = JSON.stringify(storedPayload(verdict).result);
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

function storedPayload(verdict: SealedVerdict): StoredVerdictPayload {
  if (!verdict.encryptionKey) throw new ConflictException("La clé du verdict scellé est indisponible.");
  const decoded = decryptVerdict(
    { nonce: verdict.nonce, ciphertext: verdict.ciphertext, authTag: verdict.authTag },
    verdict.encryptionKey,
  );
  if (
    typeof decoded !== "object" ||
    decoded === null ||
    !("result" in decoded) ||
    !("effects" in decoded) ||
    typeof decoded.result !== "object" ||
    decoded.result === null ||
    !("sourceType" in decoded.result) ||
    decoded.result.sourceType !== verdict.sourceType ||
    !("sourceId" in decoded.result) ||
    decoded.result.sourceId !== verdict.sourceId ||
    typeof decoded.effects !== "object" ||
    decoded.effects === null ||
    !("creators" in decoded.effects) ||
    !Array.isArray(decoded.effects.creators) ||
    !("predictions" in decoded.effects) ||
    !Array.isArray(decoded.effects.predictions) ||
    !("decisiveVoterIds" in decoded.effects) ||
    !Array.isArray(decoded.effects.decisiveVoterIds)
  ) {
    throw new ConflictException("Le contenu authentifié du verdict est invalide.");
  }
  return decoded as StoredVerdictPayload;
}
