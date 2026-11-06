import "reflect-metadata";
import assert from "node:assert/strict";
import { randomBytes, randomUUID } from "node:crypto";
import { after, before, describe, it } from "node:test";
import pg from "pg";
import { ConflictException, ForbiddenException, type INestApplication } from "@nestjs/common";
import { Test } from "@nestjs/testing";
import { AppModule } from "../app.module.ts";
import type { AuthenticatedIdentity } from "../auth/auth.service.ts";
import type { AppConfig } from "../config.ts";
import { createPool, migrate } from "../db/database.ts";
import { ChallengesService } from "../challenges/challenges.service.ts";
import { DuelsRepository } from "./duels.repository.ts";
import { DuelsService } from "./duels.service.ts";
import { InMemoryMediaStorage, MEDIA_STORAGE } from "../media/media.storage.ts";

const databaseUrl = process.env.DATABASE_URL_TEST;

describe("équité des votes et pronostics PostgreSQL", { skip: databaseUrl ? false : "DATABASE_URL_TEST absent" }, () => {
  const schema = `duels_fairness_test_${randomBytes(4).toString("hex")}`;
  const admin = new pg.Pool({ connectionString: databaseUrl });
  const db = createPool({ databaseUrl: databaseUrl ?? "", databaseSchema: schema });
  let repository: DuelsRepository;
  let service: DuelsService;
  let challenges: ChallengesService;
  let app: INestApplication;

  before(async () => {
    await admin.query(`create schema ${schema}`);
    await migrate(db);
    repository = new DuelsRepository(db);
    const config: AppConfig = {
      port: 0,
      databaseUrl: databaseUrl ?? "",
      databaseSchema: schema,
      redisUrl: "redis://localhost:6379",
      regieToken: "",
      devIdentity: false,
      tickMs: 0,
      nodeEnv: "test",
      jwtSecret: "arene-duels-fairness-test-secret-012345",
      googleClientIds: [],
      facebookAppId: "",
      facebookAppSecret: "",
    };
    const moduleRef = await Test.createTestingModule({ imports: [AppModule.register(config)] }).compile();
    app = moduleRef.createNestApplication({ logger: false });
    await app.init();
    service = app.get(DuelsService);
    challenges = app.get(ChallengesService);
  });

  after(async () => {
    await app?.close();
    await db.end();
    await admin.query(`drop schema ${schema} cascade`);
    await admin.end();
  });

  async function createDuel(): Promise<{ duelId: string; creatorAId: string; creatorBId: string; viewerId: string }> {
    const ids = await db.query<{ id: string }>(
      `insert into users (email, email_verified_at, pseudo)
       values ($1, now(), $2), ($3, now(), $4), ($5, now(), $6)
       returning id`,
      [`a-${randomUUID()}@example.test`, `A${randomUUID().slice(0, 8)}`, `b-${randomUUID()}@example.test`, `B${randomUUID().slice(0, 8)}`, `v-${randomUUID()}@example.test`, `V${randomUUID().slice(0, 8)}`],
    );
    const [creatorAId, creatorBId, viewerId] = ids.rows.map(({ id }) => id);
    const media = await db.query<{ id: string }>(
      `insert into media_assets (id, owner_id, idempotency_key, media_type, declared_content_type, declared_size_bytes, variant_keys, status, delete_after)
       values (gen_random_uuid(), $1, $2, 'image', 'image/jpeg', 100, '{"original":"test-a.jpg"}'::jsonb, 'ready', now() + interval '1 day'),
              (gen_random_uuid(), $1, $3, 'image', 'image/jpeg', 100, '{"original":"test-b.jpg"}'::jsonb, 'ready', now() + interval '1 day')
       returning id`,
      [creatorAId, randomUUID(), randomUUID()],
    );
    const duelId = randomUUID();
    await db.query(
      `insert into duels (id, question, category, opens_at, voting_closes_at, verdict_at, created_by)
       values ($1, 'Qui gagne ?', 'Test', now() - interval '1 hour', now() + interval '1 hour', now() + interval '2 hours', $2)`,
      [duelId, creatorAId],
    );
    const storage = app.get(MEDIA_STORAGE);
    if (!(storage instanceof InMemoryMediaStorage)) throw new Error("Le test E2E exige le stockage média mémoire.");
    storage.seed("test-a.jpg", { sizeBytes: 100, contentType: "image/jpeg" });
    storage.seed("test-b.jpg", { sizeBytes: 100, contentType: "image/jpeg" });
    await db.query(
      `insert into duel_candidates (duel_id, creator_id, media_id, side) values ($1, $2, $3, 'A'), ($1, $4, $5, 'B')`,
      [duelId, creatorAId, media.rows[0]!.id, creatorBId, media.rows[1]!.id],
    );
    return { duelId, creatorAId: creatorAId!, creatorBId: creatorBId!, viewerId: viewerId! };
  }

  it("refuse les créateurs et couvre vote, pronostic et spectateur", async () => {
    const duel = await createDuel();
    const identity = (userId: string): AuthenticatedIdentity => ({
      userId,
      deviceId: `device-${randomUUID()}`,
      accountCreatedAt: new Date(Date.now() - 60_000),
      accountVerified: true,
      roles: ["membre"],
    });

    it("compte une seule fois les votes des membres dans le score de leur camp", async () => {
      const now = new Date();
      const beninDate = new Intl.DateTimeFormat("en-CA", {
        timeZone: "Africa/Porto-Novo",
        year: "numeric",
        month: "2-digit",
        day: "2-digit",
      }).formatToParts(now);
      const parts = Object.fromEntries(beninDate.map(({ type, value }) => [type, value]));
      const activityDate = new Date(`${parts.year}-${parts.month}-${parts.day}T12:00:00Z`);
      const daysSinceMonday = (activityDate.getUTCDay() + 6) % 7;
      activityDate.setUTCDate(activityDate.getUTCDate() - daysSinceMonday);
      const weekStart = activityDate.toISOString().slice(0, 10);
      const creator = await createDuel();
      const campStartsAt = new Date(now.getTime() - 24 * 60 * 60_000);
      const campEndsAt = new Date(now.getTime() + 24 * 60 * 60_000);
      await challenges.createWeeklyCamp({
        weekStart,
        startsAt: campStartsAt.toISOString(),
        endsAt: campEndsAt.toISOString(),
        nameA: "Team Afrobeats",
        nameB: "Team Zinli",
        createdBy: creator.creatorAId,
      });
      await challenges.joinWeeklyCamp(weekStart, creator.viewerId, "A");

      const identity = (userId: string): AuthenticatedIdentity => ({
        userId,
        deviceId: `device-${randomUUID()}`,
        accountCreatedAt: new Date(Date.now() - 60_000),
        accountVerified: true,
        roles: ["membre"],
      });
      const idempotencyKey = `camp-vote-${randomUUID()}`;
      const firstVote = await service.vote(
        identity(creator.viewerId),
        creator.duelId,
        creator.creatorAId,
        idempotencyKey,
      );
      assert.equal(firstVote.selectedCandidateId, creator.creatorAId);
      assert.equal((await challenges.weeklyCamp(weekStart, creator.viewerId)).votesA, 1);
      await service.vote(
        identity(creator.viewerId),
        creator.duelId,
        creator.creatorAId,
        idempotencyKey,
      );
      assert.equal((await challenges.weeklyCamp(weekStart, creator.viewerId)).votesA, 1);
      await assert.rejects(
        service.vote(
          identity(creator.viewerId),
          creator.duelId,
          creator.creatorBId,
          `second-choice-${randomUUID()}`,
        ),
        ConflictException,
      );
      assert.equal((await challenges.weeklyCamp(weekStart, creator.viewerId)).votesA, 1);

      const outsider = await createDuel();
      await service.vote(
        identity(outsider.viewerId),
        outsider.duelId,
        outsider.creatorAId,
        `outside-camp-${randomUUID()}`,
      );
      assert.equal((await challenges.weeklyCamp(weekStart, creator.viewerId)).votesA, 1);
    });

    await assert.rejects(
      service.vote(identity(duel.creatorAId), duel.duelId, duel.creatorAId, `vote-${randomUUID()}`),
      (error: unknown) => error instanceof ForbiddenException && error.message === "Tu ne peux pas voter sur ton propre duel.",
    );
    await assert.rejects(
      service.pronostic(identity(duel.creatorAId), duel.duelId, duel.creatorAId),
      (error: unknown) => error instanceof ForbiddenException && error.message === "Tu ne peux pas pronostiquer sur ton propre duel.",
    );
    await assert.rejects(
      service.vote(identity(duel.creatorBId), duel.duelId, duel.creatorAId, `vote-${randomUUID()}`),
      (error: unknown) => error instanceof ForbiddenException && error.message === "Tu ne peux pas voter sur ton propre duel.",
    );
    await assert.rejects(
      service.pronostic(identity(duel.creatorBId), duel.duelId, duel.creatorAId),
      (error: unknown) => error instanceof ForbiddenException && error.message === "Tu ne peux pas pronostiquer sur ton propre duel.",
    );
    await assert.rejects(
      service.vote({ ...identity(duel.viewerId), accountVerified: false }, duel.duelId, duel.creatorAId, `vote-${randomUUID()}`),
      (error: unknown) => error instanceof ForbiddenException && error.message === "Un compte vérifié est nécessaire pour voter.",
    );
    assert.equal((await db.query("select 1 from duel_votes where duel_id = $1", [duel.duelId])).rowCount, 0);
    assert.equal((await db.query("select 1 from duel_pronostics where duel_id = $1", [duel.duelId])).rowCount, 0);

    const predictedThenVoted = await createDuel();
    const spectator = identity(predictedThenVoted.viewerId);
    await service.pronostic(spectator, predictedThenVoted.duelId, predictedThenVoted.creatorAId);
    await service.vote(spectator, predictedThenVoted.duelId, predictedThenVoted.creatorAId, `vote-${randomUUID()}`);
    assert.equal((await db.query("select 1 from duel_pronostics where duel_id = $1 and user_id = $2", [predictedThenVoted.duelId, predictedThenVoted.viewerId])).rowCount, 1);
    assert.equal((await db.query("select 1 from duel_votes where duel_id = $1 and voter_id = $2", [predictedThenVoted.duelId, predictedThenVoted.viewerId])).rowCount, 1);

    const spectatorDuel = await createDuel();
    await service.vote(identity(spectatorDuel.viewerId), spectatorDuel.duelId, spectatorDuel.creatorBId, `vote-${randomUUID()}`);
    await assert.rejects(
      service.pronostic(identity(spectatorDuel.viewerId), spectatorDuel.duelId, spectatorDuel.creatorAId),
      ConflictException,
    );
  });

  it("liste à 0 h 30 heure du Bénin sans exposer les voix par camp", async () => {
    const users = await db.query<{ id: string }>(
      `insert into users (email, email_verified_at, pseudo)
       values ($1, now(), $2), ($3, now(), $4)
       returning id`,
      [`regie-a-${randomUUID()}@example.test`, `RegieA${randomUUID().slice(0, 6)}`, `regie-b-${randomUUID()}@example.test`, `RegieB${randomUUID().slice(0, 6)}`],
    );
    const creatorA = users.rows[0]!.id;
    const creatorB = users.rows[1]!.id;
    const media = await db.query<{ id: string }>(
      `insert into media_assets (id, owner_id, idempotency_key, media_type, declared_content_type, declared_size_bytes, variant_keys, status, delete_after)
       values ($1, $2, $3, 'image', 'image/jpeg', 100, '{"image":"processed/a/image"}'::jsonb, 'ready', now() + interval '1 day'),
              ($4, $5, $6, 'image', 'image/jpeg', 100, '{"image":"processed/b/image"}'::jsonb, 'ready', now() + interval '1 day') returning id`,
      [randomUUID(), creatorA, randomUUID(), randomUUID(), creatorB, randomUUID()],
    );
    const duelId = randomUUID();
    await db.query(
      `insert into duels (id, question, category, opens_at, voting_closes_at, verdict_at, created_by, status)
       values ($1, 'Test minuit béninois', 'Test', $2, $3, $4, $5, 'published')`,
      [duelId, new Date("2026-11-03T00:30:00+01:00"), new Date("2026-11-03T20:55:00+01:00"), new Date("2026-11-03T21:00:00+01:00"), creatorA],
    );
    await db.query(
      `insert into duel_candidates (duel_id, creator_id, media_id, side, camp_name, camp_color_id)
       values ($1, $2, $3, 'A', 'Camp A', 'lagoon'), ($1, $4, $5, 'B', 'Camp B', 'electric_blue')`,
      [duelId, creatorA, media.rows[0]!.id, creatorB, media.rows[1]!.id],
    );
    const rows = await repository.regieList(new Date("2026-11-03T00:00:00+01:00"));
    const found = rows.find((duel) => duel.id === duelId);
    assert.ok(found);
    assert.equal("votesA" in found, false);
    assert.equal("votesB" in found, false);
    assert.equal(JSON.stringify(found).includes("votesA"), false);
    assert.equal(JSON.stringify(found).includes("votesB"), false);
  });

  it("ferme le pronostic dès qu'une voix existe et conserve l'idempotence", async () => {
    const { duelId, creatorAId, viewerId } = await createDuel();
    await repository.recordVote({ duelId, voterId: viewerId, deviceId: randomUUID(), candidateId: creatorAId, idempotencyKey: `vote-${randomUUID()}` });
    await assert.rejects(
      repository.recordPronostic({ duelId, userId: viewerId, candidateId: creatorAId, now: new Date() }),
      (error: unknown) => error instanceof ConflictException && error.message === "Le pronostic se ferme dès que tu as voté sur ce duel.",
    );
    assert.equal((await db.query("select 1 from duel_pronostics where duel_id = $1 and user_id = $2", [duelId, viewerId])).rowCount, 0);

    const second = await createDuel();
    const firstPronostic = await repository.recordPronostic({ duelId: second.duelId, userId: second.viewerId, candidateId: second.creatorAId, now: new Date() });
    await repository.recordVote({ duelId: second.duelId, voterId: second.viewerId, deviceId: randomUUID(), candidateId: second.creatorAId, idempotencyKey: `vote-${randomUUID()}` });
    const replay = await repository.recordPronostic({ duelId: second.duelId, userId: second.viewerId, candidateId: second.creatorAId, now: new Date() });
    assert.equal(replay.candidateId, firstPronostic.candidateId);
  });

  it("identifie la régie comme lanceur, et conserve le pseudo d’un créateur", async () => {
    const creatorDuel = await createDuel();
    const creator = await db.query<{ pseudo: string }>(
      "select pseudo from users where id = $1",
      [creatorDuel.creatorAId],
    );
    const creatorResponse = await service.get(creatorDuel.duelId, null);
    assert.deepEqual(creatorResponse.launchedBy, {
      name: creator.rows[0]!.pseudo,
      isArene: false,
    });

    const regieDuel = await createDuel();
    await db.query(
      "insert into user_roles (user_id, role) values ($1, 'admin')",
      [regieDuel.creatorAId],
    );
    const regieResponse = await service.get(regieDuel.duelId, null);
    assert.deepEqual(regieResponse.launchedBy, { name: "Arène", isArene: true });
  });
});
