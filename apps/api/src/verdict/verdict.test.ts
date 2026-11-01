import assert from "node:assert/strict";
import { randomBytes } from "node:crypto";
import test from "node:test";
import { calculatePublicVerdict, decryptVerdict, encryptVerdict } from "./verdict.ts";

test("égalité et absence de voix ne désignent aucun gagnant", () => {
  assert.equal(
    calculatePublicVerdict(
      { candidateAId: "a", candidateBId: "b", votesA: 0, votesB: 0 },
      [],
    ).winnerId,
    null,
  );
  assert.equal(
    calculatePublicVerdict(
      { candidateAId: "a", candidateBId: "b", votesA: 1, votesB: 1 },
      [{ voterId: "u1", candidateId: "a" }, { voterId: "u2", candidateId: "b" }],
    ).winnerId,
    null,
  );
});

test("une voix gagnante est décisive seulement si la retirer crée une égalité", () => {
  const oneVoteMargin = calculatePublicVerdict(
    { candidateAId: "a", candidateBId: "b", votesA: 2, votesB: 1 },
    [
      { voterId: "u1", candidateId: "a" },
      { voterId: "u2", candidateId: "a" },
      { voterId: "u3", candidateId: "b" },
    ],
  );
  assert.deepEqual(oneVoteMargin.decisiveVoterIds, ["u1", "u2"]);
  const comfortable = calculatePublicVerdict(
    { candidateAId: "a", candidateBId: "b", votesA: 3, votesB: 1 },
    [
      { voterId: "u1", candidateId: "a" },
      { voterId: "u2", candidateId: "a" },
      { voterId: "u3", candidateId: "a" },
      { voterId: "u4", candidateId: "b" },
    ],
  );
  assert.deepEqual(comfortable.decisiveVoterIds, []);
});

test("le verdict chiffré est authentifié et reste illisible sans sa clé", () => {
  const key = randomBytes(32);
  const verdict = { winnerId: "creator-a", votesA: 8, votesB: 7 };
  const sealed = encryptVerdict(verdict, key);
  assert.notDeepEqual(sealed.ciphertext, Buffer.from(JSON.stringify(verdict)));
  assert.deepEqual(decryptVerdict(sealed, key), verdict);
  assert.throws(() => decryptVerdict(sealed, randomBytes(32)));
});
