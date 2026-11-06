import assert from "node:assert/strict";
import test from "node:test";
import { VERDICT_VOTE_CANDIDATE_ID } from "../duels/duels.service.ts";
import type { DuelsService } from "../duels/duels.service.ts";
import type { BattlesService } from "../battle/battles.service.ts";
import type { AppConfig } from "../config.ts";
import type { Clock } from "../clock.ts";
import type { DatabaseTransaction } from "../db/database.ts";
import type { GloryService } from "../glory/glory.service.ts";
import type { NotificationsService } from "../notifications/push-sender.ts";
import type { SeasonsService } from "../seasons/seasons.service.ts";
import type { NotificationInput } from "../notifications/notifications.ts";
import { encryptVerdictParts } from "./verdict.ts";
import type { SealedVerdict, VerdictRepository } from "./verdict.repository.ts";
import { VerdictService } from "./verdict.service.ts";

test("le scellement précède le boum et la notification individuelle va seulement aux votants", async () => {
  const duelId = "duel-1";
  const verdictId = "verdict-1";
  const now = new Date("2026-11-05T19:00:00.000Z");
  const notifications: NotificationInput[] = [];
  const events: string[] = [];
  let sealed: SealedVerdict | null = null;
  let dueSealedCalls = 0;
  const transaction = async <T>(work: (tx: DatabaseTransaction) => Promise<T>): Promise<T> =>
    work({
      async query() {
        return { rows: [], rowCount: 1 };
      },
    } as unknown as DatabaseTransaction);
  const repository = {
    transaction,
    async dueSealed() {
      dueSealedCalls += 1;
      return dueSealedCalls === 1 ? [verdictId] : [];
    },
    async saveSealedInTransaction(
      _tx: DatabaseTransaction,
      input: Omit<SealedVerdict, "status" | "createdAt" | "revealedAt">,
    ) {
      sealed = {
        ...input,
        status: "sealed",
        createdAt: now,
        revealedAt: null,
      };
      return sealed;
    },
    async revealInTransaction(
      _tx: DatabaseTransaction,
      _id: string,
      _revealAt: Date,
      applyEffects: (verdict: SealedVerdict) => Promise<void>,
    ) {
      assert.ok(sealed);
      const revealed = { ...sealed, status: "revealed" as const, revealedAt: now };
      await applyEffects(revealed);
      return revealed;
    },
  };
  const service = new VerdictService(
    repository as unknown as VerdictRepository,
    {
      async dueVerdictIds() {
        return [duelId];
      },
      async officialSnapshotInTransaction() {
        return {
          id: duelId,
          verdictAt: now,
          creatorAId: "creator-a",
          creatorBId: "creator-b",
          votes: [
            { userId: "voter-1", candidateId: "creator-a" },
            { userId: "voter-2", candidateId: "creator-a" },
          ],
          predictions: [{ userId: "predictor-1", candidateId: "creator-a" }],
        };
      },
      async markCompletedInTransaction() {},
    } as unknown as DuelsService,
    {
      async applyVerdictEffectsInTransaction() {
        return true;
      },
    } as unknown as GloryService,
    {
      async applyOutcomeForEventInTransaction() {},
      async activateDueMatches() {},
    } as unknown as SeasonsService,
    {
      async dueVerdictIds() {
        return [];
      },
    } as unknown as BattlesService,
    { now: () => now },
    {} as unknown as AppConfig,
    {
      async notify() {},
      async notifyInTransaction(_tx: DatabaseTransaction, input: NotificationInput) {
        notifications.push(input);
      },
    } as unknown as NotificationsService,
  );
  service.broadcasts.subscribe(({ type }) => events.push(type));

  await service.processDue();

  assert.deepEqual(events, ["VERDICT_SEALED", "VERDICT_REVEALED"]);
  assert.deepEqual(notifications.map(({ recipientId, category }) => ({ recipientId, category })), [
    { recipientId: "voter-1", category: "duel_verdict" },
    { recipientId: "voter-2", category: "duel_verdict" },
  ]);
});

test("les notifications quotidiennes partent seulement à 21 h vers les participants du jour", async () => {
  const sent: NotificationInput[] = [];
  const makeService = (now: Date) => new VerdictService(
    {
      async dueSealed() {
        return [];
      },
    } as unknown as VerdictRepository,
    {
      async dueVerdictIds() {
        return [];
      },
      async verdictParticipantsForDay(activityDay: string) {
        assert.equal(activityDay, "2026-11-05");
        return ["voter-1", "predictor-1"];
      },
    } as unknown as DuelsService,
    {} as unknown as GloryService,
    {
      async activateDueMatches() {},
    } as unknown as SeasonsService,
    {
      async dueVerdictIds() {
        return [];
      },
    } as unknown as BattlesService,
    { now: () => now },
    {} as unknown as AppConfig,
    {
      async notify(input: NotificationInput) {
        sent.push(input);
      },
    } as unknown as NotificationsService,
  );

  await makeService(new Date("2026-11-05T19:59:59.999Z")).processDue();
  assert.deepEqual(sent, []);

  await makeService(new Date("2026-11-05T20:00:00.000Z")).processDue();
  assert.deepEqual(sent.map(({ recipientId, routeType, routeId }) => ({
    recipientId,
    routeType,
    routeId,
  })), [
    { recipientId: "voter-1", routeType: "verdict_today", routeId: "2026-11-05" },
    { recipientId: "predictor-1", routeType: "verdict_today", routeId: "2026-11-05" },
  ]);
  assert.ok(sent.every(({ category, title }) =>
    category === "duel_verdict" && title === "Les verdicts du soir sont tombés"));
});

test("les verdicts du jour révèlent l’écart et les effets personnels après le boum", async () => {
  const duelId = "duel-1";
  const candidateAId = "creator-a";
  const candidateBId = "creator-b";
  const payload = {
    result: {
      sourceType: "duel",
      sourceId: duelId,
      decidedAt: "2026-11-05T20:00:00.000Z",
      candidateAId,
      candidateBId,
      winnerId: candidateAId,
      votesA: 1200,
      votesB: 986,
    },
    effects: {
      creators: [],
      predictions: [],
      decisiveVoterIds: [],
      votedUserIds: [],
    },
  };
  const encrypted = encryptVerdictParts(payload, {});
  const verdict = {
    id: "verdict-1",
    sourceType: "duel" as const,
    sourceId: duelId,
    status: "revealed" as const,
    revealAt: new Date("2026-11-05T20:00:00.000Z"),
    createdAt: new Date("2026-11-05T19:55:00.000Z"),
    revealedAt: new Date("2026-11-05T20:00:00.000Z"),
    nonce: encrypted.publicPayload.nonce,
    ciphertext: encrypted.publicPayload.ciphertext,
    authTag: encrypted.publicPayload.authTag,
    encryptionKey: encrypted.publicKey,
    effectsNonce: encrypted.encryptedEffects.nonce,
    effectsCiphertext: encrypted.encryptedEffects.ciphertext,
    effectsAuthTag: encrypted.encryptedEffects.authTag,
    effectsEncryptionKey: encrypted.effectsKey,
  };
  const duel = {
    id: duelId,
    question: "Qui va gagner ?",
    category: "Danse",
    verdictAt: new Date("2026-11-05T20:00:00.000Z"),
    candidates: [
      { id: candidateAId, name: "Awa", camp: "A", campName: "Les Éclairs", campColorId: "lagoon" },
      { id: candidateBId, name: "Malik", camp: "B", campName: "Les Requins", campColorId: "electric_blue" },
    ],
  };
  Object.defineProperty(duel, VERDICT_VOTE_CANDIDATE_ID, { value: candidateAId });
  const service = new VerdictService(
    {
      async verdictsForSources() {
        return [verdict];
      },
    } as unknown as VerdictRepository,
    {
      async verdictsForDay() {
        return { items: [duel], nextCursor: null };
      },
    } as unknown as DuelsService,
    {
      async verdictDaySummary() {
        return { correctPredictions: 2, totalPredictions: 3, flairEarned: 40 };
      },
      async verdictPersonalDetails() {
        return {
          predictionCorrect: true,
          flairEarned: 10,
          badges: [{ code: "prediction-streak", family: "prediction", name: "Œil du peuple" }],
        };
      },
    } as unknown as GloryService,
    {} as unknown as SeasonsService,
    {} as unknown as BattlesService,
    { now: () => new Date("2026-11-05T20:00:00.000Z") },
    {} as unknown as AppConfig,
    {} as unknown as NotificationsService,
  );

  const response = await service.getToday("viewer");
  assert.deepEqual(response.summary, {
    correctPredictions: 2,
    totalPredictions: 3,
    flairEarned: 40,
    text: "Tu avais vu juste 2 fois sur 3 · +40 flair",
  });
  assert.equal(response.items[0]?.status, "revealed");
  assert.equal(response.items[0]?.result?.sourceType, "duel");
  if (response.items[0]?.result?.sourceType !== "duel") {
    assert.fail("Le résultat du duel doit être révélé.");
  }
  assert.equal(response.items[0].result.voteMargin, 214);
  assert.equal(response.items[0].myVoteCandidateId, candidateAId);
  assert.equal(response.items[0].isDecisiveVoter, false);
  assert.equal(response.items[0].predictionCorrect, true);
  assert.equal(response.items[0].flairEarned, 10);
  assert.deepEqual(response.items[0].badgesEarned, [
    { code: "prediction-streak", family: "prediction", name: "Œil du peuple" },
  ]);
});
