import assert from "node:assert/strict";
import { randomBytes, randomUUID } from "node:crypto";
import test from "node:test";
import { Pool } from "pg";
import { DuelsRepository } from "../duels/duels.repository.ts";
import { GloryRepository } from "../glory/glory.repository.ts";
import { VerdictRepository } from "./verdict.repository.ts";
import {
  calculatePublicVerdict,
  decryptVerdict,
  encryptVerdict,
  encryptVerdictParts,
  isDecisiveVote,
  processIndependently,
  verdictDaySummaryText,
} from "./verdict.ts";

test("le résumé quotidien décrit les pronostics révélés et le flair gagné", () => {
  assert.equal(
    verdictDaySummaryText({ correctPredictions: 2, totalPredictions: 3, flairEarned: 40 }),
    "Tu avais vu juste 2 fois sur 3 · +40 flair",
  );
  assert.equal(
    verdictDaySummaryText({ correctPredictions: 0, totalPredictions: 0, flairEarned: 0 }),
    "Aucun pronostic révélé aujourd’hui · +0 flair",
  );
});

test("la voix décisive suit le vainqueur et l'écart d'une voix", () => {
  const result = {
    candidateAId: "a",
    candidateBId: "b",
    winnerId: "a",
    votesA: 2,
    votesB: 1,
  };
  assert.equal(isDecisiveVote(result, "a"), true);
  assert.equal(isDecisiveVote(result, "b"), false);
  assert.equal(isDecisiveVote({ ...result, votesA: 3, votesB: 1 }, "a"), false);
});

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

test("le paquet public ne contient ni votants ni pronostiqueurs", () => {
  const encrypted = encryptVerdictParts(
    {
      sourceType: "duel",
      sourceId: "duel-1",
      decidedAt: "2026-11-03T20:00:00.000Z",
      candidateAId: "creator-a",
      candidateBId: "creator-b",
      winnerId: "creator-a",
      votesA: 2,
      votesB: 1,
    },
    {
      creators: [],
      predictions: [{ userId: "predictor-private", correct: true }],
      decisiveVoterIds: ["voter-one", "voter-two"],
      votedUserIds: ["voter-one", "voter-two", "voter-three"],
    },
  );
  const publicResult = decryptVerdict(encrypted.publicPayload, encrypted.publicKey);
  const publicJson = JSON.stringify(publicResult);

  assert.equal(publicJson.includes("decisiveVoterIds"), false);
  assert.equal(publicJson.includes("voter-one"), false);
  assert.equal(publicJson.includes("voter-three"), false);
  assert.equal(publicJson.includes("predictor-private"), false);
  assert.notDeepEqual(encrypted.publicKey, encrypted.effectsKey);
  assert.deepEqual(decryptVerdict(encrypted.encryptedEffects, encrypted.effectsKey), {
    creators: [],
    predictions: [{ userId: "predictor-private", correct: true }],
    decisiveVoterIds: ["voter-one", "voter-two"],
    votedUserIds: ["voter-one", "voter-two", "voter-three"],
  });
});

test("une erreur de verdict n’arrête pas le traitement des autres", async () => {
  const processed: string[] = [];
  const failed: string[] = [];

  await processIndependently(
    ["duel-1", "duel-2", "duel-3"],
    async (id) => {
      if (id === "duel-2") throw new Error("échec simulé");
      processed.push(id);
    },
    (id) => failed.push(id),
  );

  assert.deepEqual(processed, ["duel-1", "duel-3"]);
  assert.deepEqual(failed, ["duel-2"]);
});

test("PostgreSQL conserve séparément les données privées et ne révèle que le résultat public", {
  skip: !process.env.DATABASE_URL_TEST,
}, async () => {
  const pool = new Pool({ connectionString: process.env.DATABASE_URL_TEST, max: 1 });
  try {
    await pool.query(`
      create temporary table verdicts (
        id uuid primary key,
        source_type text not null,
        source_id text not null,
        status text not null default 'sealed',
        reveal_at timestamptz not null,
        created_at timestamptz not null default now(),
        revealed_at timestamptz,
        nonce bytea not null,
        ciphertext bytea not null,
        auth_tag bytea not null,
        effects_nonce bytea,
        effects_ciphertext bytea,
        effects_auth_tag bytea,
        effects_encryption_key bytea,
        unique (source_type, source_id)
      );
      create temporary table battles (
        id text primary key,
        status text not null
      );
      create temporary table verdict_keys (
        verdict_id uuid primary key,
        encryption_key bytea not null,
        revealed_at timestamptz
      );
    `);
    const repository = new VerdictRepository(pool);
    const id = randomUUID();
    const sourceId = randomUUID();
    const publicResult = {
      sourceType: "duel",
      sourceId,
      decidedAt: new Date().toISOString(),
      candidateAId: randomUUID(),
      candidateBId: randomUUID(),
      winnerId: randomUUID(),
      votesA: 2,
      votesB: 1,
    };
    const effects = {
      creators: [],
      predictions: [{ userId: "private-predictor", correct: true }],
      decisiveVoterIds: ["private-voter-a", "private-voter-b"],
      votedUserIds: ["private-voter-a", "private-voter-b", "private-voter-c"],
    };
    const encrypted = encryptVerdictParts(publicResult, effects);
    const saved = await repository.transaction((tx) =>
      repository.saveSealedInTransaction(tx, {
        id,
        sourceType: "duel",
        sourceId,
        revealAt: new Date(Date.now() - 1000),
        ...encrypted.publicPayload,
        encryptionKey: encrypted.publicKey,
        effectsNonce: encrypted.encryptedEffects.nonce,
        effectsCiphertext: encrypted.encryptedEffects.ciphertext,
        effectsAuthTag: encrypted.encryptedEffects.authTag,
        effectsEncryptionKey: encrypted.effectsKey,
      }),
    );
    await assert.rejects(
      repository.transaction((tx) =>
        repository.revealInTransaction(tx, id, new Date(), async () => {
          throw new Error("échec simulé avant la révélation");
        }),
      ),
    );
    const unchanged = await pool.query<{ status: string }>(
      "select status from verdicts where id = $1",
      [id],
    );
    assert.equal(unchanged.rows[0]?.status, "sealed");

    assert.deepEqual(
      decryptVerdict(
        {
          nonce: saved.effectsNonce!,
          ciphertext: saved.effectsCiphertext!,
          authTag: saved.effectsAuthTag!,
        },
        saved.effectsEncryptionKey!,
      ),
      effects,
    );

    const revealed = await repository.transaction((tx) =>
      repository.revealInTransaction(tx, id, new Date(), async () => {}),
    );
    assert.ok(revealed?.encryptionKey);
    const publicPacket = decryptVerdict(
      {
        nonce: revealed.nonce,
        ciphertext: revealed.ciphertext,
        authTag: revealed.authTag,
      },
      revealed.encryptionKey,
    );
    const publicJson = JSON.stringify(publicPacket);
    assert.equal(publicJson.includes("private-voter"), false);
    assert.equal(publicJson.includes("private-predictor"), false);
    assert.equal(publicJson.includes("decisiveVoterIds"), false);
  } finally {
    await pool.end();
  }
});

test("PostgreSQL trie les verdicts par jour béninois, curseur et blocage", {
  skip: !process.env.DATABASE_URL_TEST,
}, async () => {
  const pool = new Pool({ connectionString: process.env.DATABASE_URL_TEST, max: 1 });
  try {
    await pool.query(`
      create temporary table duels (
        id uuid primary key,
        question text not null,
        category text not null,
        opens_at timestamptz not null,
        voting_closes_at timestamptz not null,
        verdict_at timestamptz not null,
        created_at timestamptz not null,
        status text not null
      );
      create temporary table duel_candidates (
        duel_id uuid not null,
        creator_id uuid not null,
        media_id uuid not null,
        side text not null,
        camp_name text,
        camp_color_id text
      );
      create temporary table users (id uuid primary key, pseudo text not null);
      create temporary table profiles (user_id uuid primary key, avatar_media_id uuid);
      create temporary table duel_votes (
        duel_id uuid not null,
        voter_id uuid not null,
        candidate_id uuid not null
      );
      create temporary table duel_pronostics (
        duel_id uuid not null,
        user_id uuid not null,
        candidate_id uuid not null
      );
      create temporary table duel_official_results (
        duel_id uuid not null,
        winner_id uuid
      );
      create temporary table flair_ledger (
        user_id uuid not null,
        source_type text not null,
        source_id text not null,
        delta integer not null
      );
      create temporary table glory_awards (
        user_id uuid not null,
        source_type text not null,
        source_id text not null,
        award_code text not null
      );
      create temporary table glory_catalog (
        code text not null,
        family text not null,
        name text not null,
        award_kind text not null
      );
      create temporary table sponsor_campaigns (
        duel_id uuid not null,
        brand_name text not null,
        status text not null,
        starts_at timestamptz not null,
        ends_at timestamptz not null
      );
    `);

    const repository = new DuelsRepository(pool);
    const gloryRepository = new GloryRepository(pool);
    const viewerId = randomUUID();
    const creatorIds = Array.from({ length: 6 }, () => randomUUID());
    const duelIds = Array.from({ length: 3 }, () => randomUUID());
    await pool.query(
      "insert into users (id, pseudo) values ($1, 'A'), ($2, 'B'), ($3, 'C'), ($4, 'D'), ($5, 'E'), ($6, 'F')",
      creatorIds,
    );
    const verdictTimes = [
      new Date("2026-11-01T20:00:00.000Z"),
      new Date("2026-11-01T23:30:00.000Z"),
      new Date("2026-11-02T20:00:00.000Z"),
    ];
    for (let index = 0; index < duelIds.length; index += 1) {
      const duelId = duelIds[index]!;
      const creatorAId = creatorIds[index * 2]!;
      const creatorBId = creatorIds[index * 2 + 1]!;
      const verdictAt = verdictTimes[index]!;
      await pool.query(
        `insert into duels
           (id, question, category, opens_at, voting_closes_at, verdict_at, created_at, status)
         values ($1, 'Question', 'Catégorie', $2, $3, $4, $5, 'published')`,
        [duelId, new Date(verdictAt.getTime() - 3_600_000), new Date(verdictAt.getTime() - 300_000), verdictAt, verdictAt],
      );
      await pool.query(
        `insert into duel_candidates (duel_id, creator_id, media_id, side, camp_name, camp_color_id)
         values ($1, $2, $3, 'A', 'Camp A', 'lagoon'), ($1, $4, $5, 'B', 'Camp B', 'electric_blue')`,
        [duelId, creatorAId, randomUUID(), creatorBId, randomUUID()],
      );
    }

    const allOpened = new Date("2026-11-02T21:00:00.000Z");
    const nov1 = await repository.verdictsForDay("2026-11-01", null, 10, viewerId, [], allOpened);
    assert.deepEqual(nov1.map(({ id }) => id), [duelIds[0]]);
    const beforeOpening = await repository.verdictsForDay(
      "2026-11-01", null, 10, viewerId, [], new Date("2026-11-01T18:00:00.000Z"),
    );
    assert.deepEqual(beforeOpening, []);
    const firstNov2Page = await repository.verdictsForDay("2026-11-02", null, 1, viewerId, [], allOpened);
    assert.deepEqual(firstNov2Page.map(({ id }) => id), [duelIds[1]]);
    const secondNov2Page = await repository.verdictsForDay(
      "2026-11-02",
      { verdictAt: verdictTimes[1]!, id: duelIds[1]! },
      1,
      viewerId,
      [],
      allOpened,
    );
    assert.deepEqual(secondNov2Page.map(({ id }) => id), [duelIds[2]]);
    const blockedPage = await repository.verdictsForDay(
      "2026-11-02",
      null,
      10,
      viewerId,
      [creatorIds[5]!],
      allOpened,
    );
    assert.deepEqual(blockedPage.map(({ id }) => id), [duelIds[1]]);
    const emptyDay = await repository.verdictsForDay("2026-11-03", null, 10, viewerId, [], allOpened);
    assert.deepEqual(emptyDay, []);

    const voterId = randomUUID();
    const predictorId = randomUUID();
    await pool.query("update duels set status = 'completed' where id = $1", [duelIds[0]]);
    await pool.query(
      "insert into duel_votes (duel_id, voter_id, candidate_id) values ($1, $2, $3)",
      [duelIds[0], voterId, creatorIds[0]],
    );
    await pool.query(
      "insert into duel_pronostics (duel_id, user_id, candidate_id) values ($1, $2, $3), ($1, $4, $3)",
      [duelIds[0], voterId, creatorIds[0], predictorId],
    );
    await pool.query(
      "update duel_pronostics set candidate_id = $2 where duel_id = $1 and user_id = $3",
      [duelIds[0], creatorIds[1], predictorId],
    );
    assert.deepEqual(
      await repository.verdictParticipantsForDay("2026-11-01"),
      [voterId, predictorId].sort(),
    );
    await pool.query("insert into duel_official_results (duel_id, winner_id) values ($1, $2)", [
      duelIds[0],
      creatorIds[0],
    ]);
    await pool.query(
      "insert into flair_ledger (user_id, source_type, source_id, delta) values ($1, 'duel', $2, 10)",
      [voterId, duelIds[0]],
    );
    await pool.query(
      "insert into glory_catalog (code, family, name, award_kind) values ('prediction-streak', 'prediction', 'Œil du peuple', 'badge')",
    );
    await pool.query(
      "insert into glory_awards (user_id, source_type, source_id, award_code) values ($1, 'duel', $2, 'prediction-streak')",
      [voterId, duelIds[0]],
    );
    assert.deepEqual(await gloryRepository.verdictDaySummary(voterId, "2026-11-01"), {
      correctPredictions: 1,
      totalPredictions: 1,
      flairEarned: 10,
    });
    assert.deepEqual(await gloryRepository.verdictPersonalDetails(voterId, duelIds[0]!), {
      predictionCorrect: true,
      flairEarned: 10,
      badges: [{ code: "prediction-streak", family: "prediction", name: "Œil du peuple" }],
    });
  } finally {
    await pool.end();
  }
});
