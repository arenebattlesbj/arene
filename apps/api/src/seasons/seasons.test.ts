import assert from "node:assert/strict";
import test from "node:test";
import {
  compareTribeStanding,
  createSeasonBracket,
  seasonNextMatch,
  seasonWinnerForAbandonment,
} from "./seasons.ts";

test("le tableau accepte un nombre configurable de participants puissance de deux", () => {
  const schedule = [new Date("2026-02-01T20:00:00Z"), new Date("2026-02-08T20:00:00Z")];
  const bracket = createSeasonBracket(["a", "b", "c", "d"], schedule);
  assert.deepEqual(bracket.map((match) => [match.round, match.position]), [[1, 0], [1, 1], [2, 0]]);
  assert.deepEqual(bracket.map((match) => match.scheduledAt), [schedule[0], schedule[0], schedule[1]]);
  assert.throws(() => createSeasonBracket(["a", "b", "c"], schedule), RangeError);
  assert.throws(
    () => createSeasonBracket(["a", "b", "c", "d"], [...schedule].reverse()),
    /ordre des tours/u,
  );
});

test("le gagnant avance dans le créneau du match précédent", () => {
  assert.deepEqual(seasonNextMatch(1, 0), { round: 2, position: 0, side: "A" });
  assert.deepEqual(seasonNextMatch(1, 1), { round: 2, position: 0, side: "B" });
  assert.equal(seasonWinnerForAbandonment("a", "b", "a"), "b");
});

test("le classement des tribus départage d’abord par supporters actifs puis énergie", () => {
  assert.ok(compareTribeStanding({ activeSupporters: 10, energy: 1 }, { activeSupporters: 9, energy: 999 }) < 0);
  assert.ok(compareTribeStanding({ activeSupporters: 10, energy: 5 }, { activeSupporters: 10, energy: 4 }) < 0);
});
