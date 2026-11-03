import assert from "node:assert/strict";
import test from "node:test";
import { beninDateIso, validateDifferentCreators, validateVotingClose } from "./duel-schedule.ts";

test("convertit une heure du Bénin en ISO avec +01:00", () => {
  assert.equal(beninDateIso("2026-11-03", "18:30"), "2026-11-03T18:30:00+01:00");
});

test("refuse une fermeture après 20 h 55", () => {
  assert.equal(validateVotingClose("20:55"), true);
  assert.equal(validateVotingClose("20:56"), false);
});

test("refuse le même créateur dans les deux camps", () => {
  assert.equal(validateDifferentCreators("creator-a", "creator-b"), true);
  assert.equal(validateDifferentCreators("creator-a", "creator-a"), false);
});
