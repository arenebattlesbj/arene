import "reflect-metadata";
import assert from "node:assert/strict";
import { randomBytes, randomUUID } from "node:crypto";
import { ForbiddenException, type INestApplication } from "@nestjs/common";
import { Test } from "@nestjs/testing";
import { after, before, describe, it } from "node:test";
import pg from "pg";
import { AppModule } from "../app.module.ts";
import type { AppConfig } from "../config.ts";
import { createPool, migrate } from "../db/database.ts";
import { GloryService } from "../glory/glory.service.ts";
import { ChallengesRepository } from "./challenges.repository.ts";
import { ChallengesService } from "./challenges.service.ts";

const databaseUrl = process.env.DATABASE_URL_TEST;

describe(
  "défis, quêtes et camps contre PostgreSQL",
  { skip: databaseUrl ? false : "DATABASE_URL_TEST absent" },
  () => {
    const schema = `challenges_test_${randomBytes(4).toString("hex")}`;
    const admin = new pg.Pool({ connectionString: databaseUrl });
    const db = createPool({ databaseUrl: databaseUrl ?? "", databaseSchema: schema });
    let app: INestApplication;
    let challenges: ChallengesService;
    let repository: ChallengesRepository;
    let glory: GloryService;
    let clock = Date.parse("2026-10-30T12:00:00.000Z");

    before(async () => {
      await admin.query(`create schema ${schema}`);
      await migrate(db);
      const config: AppConfig = {
        port: 0,
        databaseUrl: databaseUrl ?? "",
        databaseSchema: schema,
        redisUrl: "redis://localhost:6379",
        regieToken: "",
        devIdentity: false,
        tickMs: 0,
        nodeEnv: "test",
        jwtSecret: "arene-challenges-e2e-secret-0123456789",
        googleClientIds: [],
        facebookAppId: "",
        facebookAppSecret: "",
      };
      const moduleRef = await Test.createTestingModule({
        imports: [AppModule.register(config, { now: () => new Date(clock) })],
      }).compile();
      app = moduleRef.createNestApplication({ logger: false });
      await app.init();
      challenges = app.get(ChallengesService);
      repository = app.get(ChallengesRepository);
      glory = app.get(GloryService);
    });

    after(async () => {
      await app?.close();
      await db.end();
      await admin.query(`drop schema ${schema} cascade`);
      await admin.end();
    });

    async function createUser(label: string): Promise<string> {
      const result = await db.query<{ id: string }>(
        `insert into users (email, email_verified_at, pseudo)
         values ($1, now(), $2) returning id`,
        [`${label}-${randomUUID()}@example.test`, `User${label}${randomBytes(3).toString("hex")}`],
      );
      return result.rows[0]!.id;
    }

    it("attribue le flair des trois quêtes et le gel une fois, dans la transaction", async () => {
      const userId = await createUser("quest");
      const day = "2026-10-30";
      for (const [kind, sourceType, count] of [
        ["vote", "duel_vote", 3],
        ["prediction", "duel_prediction", 2],
        ["share_open", "share_open", 1],
      ] as const) {
        for (let index = 0; index < count; index += 1) {
          const sourceId = `${kind}-${index}`;
          await repository.transaction(async (tx) => {
            assert.equal(
              await challenges.recordDailyQuestActionInTransaction(tx, {
                userId,
                activityDay: day,
                kind,
                sourceType,
                sourceId,
              }),
              true,
            );
          });
          await repository.transaction(async (tx) => {
            assert.equal(
              await challenges.recordDailyQuestActionInTransaction(tx, {
                userId,
                activityDay: day,
                kind,
                sourceType,
                sourceId,
              }),
              false,
            );
          });
        }
      }

      await repository.transaction(async (tx) => {
        assert.equal(
          await challenges.recordDailyQuestActionInTransaction(tx, {
            userId,
            activityDay: day,
            kind: "vote",
            sourceType: "duel_vote",
            sourceId: "vote-extra",
          }),
          false,
        );
      });
      const profile = await glory.getProfile(userId);
      assert.equal(profile.flair, 30);
      assert.equal(profile.freezes, 1);
      const progress = await challenges.dailyQuests(userId);
      assert.equal(progress.completedCount, 3);
      assert.equal(progress.freezeAvailableAfterAllQuests, true);
      assert.deepEqual(
        progress.quests.map(({ kind, progress: value, goal }) => [kind, value, goal]),
        [
          ["vote", 3, 3],
          ["prediction", 2, 2],
          ["share_open", 1, 1],
        ],
      );
    });

    it("notifie une seule fois les défis flash et ouvre participation puis vote", async () => {
      const optedIn = await createUser("challenge-notification-on");
      const optedOut = await createUser("challenge-notification-off");
      const challengeId = randomUUID();
      await db.query(
        `insert into notification_preferences (user_id, category, push_enabled)
         values ($1, 'challenge', true), ($2, 'challenge', false)`,
        [optedIn, optedOut],
      );
      await db.query(
        `insert into community_challenges (id, kind, title, theme, starts_at, ends_at, created_by)
         values ($1, 'flash', 'Ta meilleure danse sur Gbê', 'Danse', $2, $3, $4)`,
        [
          challengeId,
          new Date(clock),
          new Date(clock + 60 * 60_000),
          optedIn,
        ],
      );

      await challenges.notifyChallengeMilestones();
      await challenges.notifyChallengeMilestones();
      const started = await db.query<{
        title: string;
        body: string;
        route_type: string;
        route_id: string;
      }>(
        `select title, body, route_type, route_id
         from notifications where recipient_id = $1 and event_key = $2`,
        [optedIn, `challenge-start:${challengeId}`],
      );
      assert.deepEqual(started.rows, [{
        title: "⚡ Défi flash : Ta meilleure danse sur Gbê",
        body: "10 minutes, c’est parti !",
        route_type: "challenge",
        route_id: `submission:${challengeId}`,
      }]);
      const optedOutCount = await db.query<{ count: number }>(
        "select count(*)::int as count from notifications where recipient_id = $1 and event_key like 'challenge-%'",
        [optedOut],
      );
      assert.equal(optedOutCount.rows[0]?.count, 0);

      clock += 10 * 60_000;
      await challenges.notifyChallengeMilestones();
      const vote = await db.query<{
        title: string;
        body: string;
        route_type: string;
        route_id: string;
      }>(
        `select title, body, route_type, route_id
         from notifications where recipient_id = $1 and event_key = $2`,
        [optedIn, `challenge-voting:${challengeId}`],
      );
      assert.deepEqual(vote.rows, [{
        title: "Le vote est ouvert",
        body: "Choisis la meilleure réponse.",
        route_type: "challenge",
        route_id: `vote:${challengeId}`,
      }]);
      await db.query("delete from community_challenges where id = $1", [challengeId]);
    });

    it("crédite le jour d’ouverture par un tiers, pas le jour de création du lien", async () => {
      const ownerId = await createUser("share-owner");
      const openerId = await createUser("share-opener");
      const link = await challenges.createShareLink(ownerId);
      assert.deepEqual(await challenges.openShareLink(link.token, ownerId), { recorded: false });

      clock = Date.parse("2026-10-31T12:00:00.000Z");
      assert.deepEqual(await challenges.openShareLink(link.token, openerId), { recorded: true });
      assert.deepEqual(await challenges.openShareLink(link.token, openerId), { recorded: false });
      assert.deepEqual(await repository.dailyQuestProgress(ownerId, "2026-10-30"), []);
      assert.equal(
        (await repository.dailyQuestProgress(ownerId, "2026-10-31")).find((quest) => quest.kind === "share_open")
          ?.progress,
        1,
      );
    });

    it("expose les compteurs des camps et interdit un changement pendant la semaine", async () => {
      const creator = await createUser("camp-admin");
      const member = await createUser("camp-member");
      clock = Date.parse("2026-11-03T12:00:00.000Z");
      await challenges.createWeeklyCamp({
        weekStart: "2026-11-02",
        startsAt: "2026-11-02T00:00:00.000Z",
        endsAt: "2026-11-09T00:00:00.000Z",
        nameA: "Team Afrobeats",
        nameB: "Team Zinli",
        createdBy: creator,
      });

      const joined = await challenges.joinWeeklyCamp("2026-11-02", member, "A");
      assert.equal(joined.membersA, 1);
      assert.equal(joined.membersB, 0);
      assert.equal(joined.selectedSide, "A");
      assert.equal((await challenges.weeklyCamp("2026-11-02", member)).membersA, 1);
      assert.equal((await challenges.currentWeeklyCamp(member))?.weekStart, "2026-11-02");
      await assert.rejects(
        challenges.joinWeeklyCamp("2026-11-02", member, "B"),
        (error: unknown) =>
          typeof error === "object" &&
          error !== null &&
          "getStatus" in error &&
          typeof error.getStatus === "function" &&
          error.getStatus() === 409,
      );
      const unchanged = await challenges.joinWeeklyCamp("2026-11-02", member, "A");
      assert.equal(unchanged.joined, false);
      assert.equal(unchanged.membersA, 1);

      await challenges.createWeeklyCamp({
        weekStart: "2026-11-09",
        startsAt: "2026-11-09T00:00:00.000Z",
        endsAt: "2026-11-16T00:00:00.000Z",
        nameA: "Team A",
        nameB: "Team B",
        createdBy: creator,
      });
      clock = Date.parse("2026-11-10T12:00:00.000Z");
      assert.equal((await challenges.joinWeeklyCamp("2026-11-09", member, "B")).selectedSide, "B");
    });

    it("calcule l’ouverture et la clôture des défis à partir de l’horloge serveur", async () => {
      const creator = await createUser("challenge-admin");
      const viewer = await createUser("challenge-viewer");
      clock = Date.parse("2026-11-01T12:00:00.000Z");
      const challenge = await challenges.createCommunityChallenge({
        kind: "flash",
        title: "Défi de danse",
        theme: "Improvisation",
        startsAt: "2026-11-01T13:00:00.000Z",
        endsAt: "2026-11-01T14:00:00.000Z",
        createdBy: creator,
      });
      await assert.rejects(
        challenges.voteChallengeEntry(challenge.id, randomUUID(), viewer, false),
        ForbiddenException,
      );
      assert.deepEqual(await challenges.activeChallenges(), []);
      await assert.rejects(challenges.challengeWinners(challenge.id, viewer));

      clock = Date.parse("2026-11-01T13:00:00.000Z");
      assert.equal((await challenges.activeChallenges())[0]?.status, "open");
      clock = Date.parse("2026-11-01T14:00:00.000Z");
      assert.deepEqual(await challenges.challengeWinners(challenge.id, viewer), []);
    });

    it("une action de quête annulée par rollback peut être rejouée", async () => {
      const userId = await createUser("quest-rollback");
      const action = {
        userId,
        activityDay: "2026-10-30",
        kind: "vote" as const,
        sourceType: "duel_vote" as const,
        sourceId: "rollback-vote",
      };
      await assert.rejects(
        repository.transaction(async (tx) => {
          await challenges.recordDailyQuestActionInTransaction(tx, action);
          throw new Error("rollback attendu");
        }),
        /rollback attendu/u,
      );
      await repository.transaction(async (tx) => {
        assert.equal(await challenges.recordDailyQuestActionInTransaction(tx, action), true);
      });
    });
  },
);
