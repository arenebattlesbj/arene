import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  beninActivityDay,
  candidateSnapshotHash,
  flairDeltaForPrediction,
  nextDailyStreak,
  nextPredictionStreak,
  topJuryCandidates,
} from "./glory.ts";

describe("règles de gloire et de flair", () => {
  it("attribue du flair uniquement à un pronostic juste", () => {
    assert.equal(flairDeltaForPrediction(true), 10);
    assert.equal(flairDeltaForPrediction(false), 0);
    assert.equal(nextPredictionStreak(4, true), 5);
    assert.equal(nextPredictionStreak(4, false), 0);
  });

  it("calcule le jour d’activité selon le calendrier béninois", () => {
    assert.equal(beninActivityDay(new Date("2026-10-30T22:30:00.000Z")), "2026-10-30");
    assert.equal(beninActivityDay(new Date("2026-10-30T23:30:00.000Z")), "2026-10-31");
  });

  it("prolonge la série le jour suivant et n’ajoute rien pour une journée déjà comptée", () => {
    assert.deepEqual(nextDailyStreak(3, "2026-10-29", "2026-10-30", 0), {
      streakDays: 4,
      freezesToConsume: 0,
    });
    assert.deepEqual(nextDailyStreak(3, "2026-10-30", "2026-10-30", 2), {
      streakDays: 3,
      freezesToConsume: 0,
    });
  });

  it("consomme un gel par journée manquée et remet la série à un sans stock suffisant", () => {
    assert.deepEqual(nextDailyStreak(8, "2026-10-28", "2026-10-30", 1), {
      streakDays: 9,
      freezesToConsume: 1,
    });
    assert.deepEqual(nextDailyStreak(8, "2026-10-27", "2026-10-30", 1), {
      streakDays: 1,
      freezesToConsume: 0,
    });
  });

  it("inclut les égalités au seuil du top 100 et départage de façon stable", () => {
    const candidates = [
      ...Array.from({ length: 99 }, (_, index) => ({ userId: `top-${index}`, flair: 100 })),
      { userId: "tie-b", flair: 90 },
      { userId: "tie-a", flair: 90 },
      { userId: "below", flair: 89 },
    ];
    const top = topJuryCandidates(candidates);
    assert.equal(top.length, 101);
    assert.deepEqual(top.slice(-2).map((candidate) => candidate.userId), ["tie-a", "tie-b"]);
    assert.equal(candidateSnapshotHash(top), candidateSnapshotHash([...top].reverse()));
  });

  it("refuse un vivier de taille invalide", () => {
    assert.throws(() => topJuryCandidates([], 0), RangeError);
  });
});
