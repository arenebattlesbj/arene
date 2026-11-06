import "reflect-metadata";
import assert from "node:assert/strict";
import { randomBytes, randomUUID } from "node:crypto";
import type { INestApplication } from "@nestjs/common";
import { Test } from "@nestjs/testing";
import { after, before, describe, it } from "node:test";
import pg from "pg";
import { AppModule } from "../app.module.ts";
import type { AppConfig } from "../config.ts";
import { BattlesService } from "../battle/battles.service.ts";
import { createPool, migrate } from "../db/database.ts";
import { SeasonsRepository } from "./seasons.repository.ts";
import { SeasonsService } from "./seasons.service.ts";

const databaseUrl = process.env.DATABASE_URL_TEST;

describe(
  "saisons et progression transactionnelle contre PostgreSQL",
  { skip: databaseUrl ? false : "DATABASE_URL_TEST absent" },
  () => {
    const schema = `seasons_test_${randomBytes(4).toString("hex")}`;
    const admin = new pg.Pool({ connectionString: databaseUrl });
    const db = createPool({ databaseUrl: databaseUrl ?? "", databaseSchema: schema });
    let app: INestApplication;
    let seasons: SeasonsService;
    let repository: SeasonsRepository;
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
        jwtSecret: "arene-seasons-e2e-secret-0123456789",
        googleClientIds: [],
        facebookAppId: "",
        facebookAppSecret: "",
      };
      const moduleRef = await Test.createTestingModule({
        imports: [AppModule.register(config, { now: () => new Date(clock) })],
      }).compile();
      app = moduleRef.createNestApplication({ logger: false });
      await app.init();
      seasons = app.get(SeasonsService);
      repository = app.get(SeasonsRepository);
    });

    after(async () => {
      await app?.close();
      await db.end();
      await admin.query(`drop schema ${schema} cascade`);
      await admin.end();
    });

    async function createUser(label: string, creator = false): Promise<string> {
      const result = await db.query<{ id: string }>(
        `insert into users (email, email_verified_at, pseudo)
         values ($1, now(), $2) returning id`,
        [`${label}-${randomUUID()}@example.test`, `User${label}${randomBytes(3).toString("hex")}`],
      );
      const id = result.rows[0]!.id;
      if (creator) {
        await db.query("insert into user_roles (user_id, role) values ($1, 'createur_verifie')", [id]);
      }
      return id;
    }

    async function insertEndedBattle(
      id: string,
      creatorAId: string,
      creatorBId: string,
      energyA: number,
      energyB: number,
    ): Promise<void> {
      await db.query(
        `insert into battles
           (id, creator_a, creator_b, jurors, final_tier_min_supporters, status, energy_a, energy_b)
         values ($1, $2, $3, '{}', 1, 'ENDED', $4, $5)`,
        [id, creatorAId, creatorBId, energyA, energyB],
      );
    }

    it("crée un tableau configurable, avance les gagnants et traite l’abandon dans la transaction commune", async () => {
      const creatorA = await createUser("creator-a", true);
      const creatorB = await createUser("creator-b", true);
      const creatorC = await createUser("creator-c", true);
      const creatorD = await createUser("creator-d", true);
      const voter = await createUser("voter");
      const supporters = await Promise.all([
        createUser("supporter-1"),
        createUser("supporter-2"),
        createUser("supporter-3"),
        createUser("supporter-4"),
      ]);

      const season = await seasons.createSeason({
        name: "Saison test",
        startsAt: "2026-11-01T00:00:00.000Z",
        endsAt: "2026-11-30T23:59:59.000Z",
        participantIds: [creatorA, creatorB, creatorC, creatorD],
        roundSchedule: ["2026-11-07T20:00:00.000Z", "2026-11-14T20:00:00.000Z"],
        createdBy: voter,
      });
      assert.equal(season.participantCount, 4);
      assert.equal((await seasons.currentSeason())?.id, season.id);
      const initialMatches = await repository.matches(season.id);
      assert.deepEqual(initialMatches.map(({ round, position }) => [round, position]), [
        [1, 0],
        [1, 1],
        [2, 0],
      ]);

      const battleOne = `season-battle-${randomUUID()}`;
      const battleTwo = `season-battle-${randomUUID()}`;
      await insertEndedBattle(battleOne, creatorA, creatorB, 500, 2000);
      await insertEndedBattle(battleTwo, creatorC, creatorD, 7000, 1000);
      await db.query(
        `insert into battle_energy_supporters (battle_id, side, user_id)
         values ($1, 'A', $2), ($1, 'A', $3), ($1, 'B', $4), ($5, 'A', $6)`,
        [battleOne, supporters[0], supporters[1], supporters[2], battleTwo, supporters[3]],
      );
      await db.query(
        `insert into votes (battle_id, round, user_id, device_id, side, cast_at)
         values ($1, 1, $3, 'device-one', 'B', now()),
                ($2, 1, $4, 'device-two', 'B', now()),
                ($1, 1, $5, 'device-three', 'A', now())`,
        [battleOne, battleTwo, supporters[2], supporters[3], voter],
      );

      const firstMatch = initialMatches[0]!;
      const secondMatch = initialMatches[1]!;
      await repository.transaction(async (tx) => {
        assert.equal(await seasons.attachBattleInTransaction(tx, firstMatch.id, battleOne), true);
      });
      await repository.transaction(async (tx) => {
        assert.equal(await seasons.attachBattleInTransaction(tx, secondMatch.id, battleTwo), true);
      });
      clock = Date.parse("2026-11-07T20:00:00.000Z");
      assert.equal(await seasons.activateDueMatches(new Date(clock)), 2);

      await assert.rejects(
        repository.transaction(async (tx) => {
          await seasons.applySeasonOutcomeInTransaction(tx, {
            seasonId: season.id,
            matchId: firstMatch.id,
            sourceType: "battle",
            sourceId: battleOne,
            winnerId: creatorA,
          });
          throw new Error("rollback attendu");
        }),
        /rollback attendu/u,
      );
      assert.equal(
        (await db.query("select 1 from season_match_results where match_id = $1", [firstMatch.id])).rowCount,
        0,
      );

      await repository.transaction(async (tx) => {
        assert.equal(
          await seasons.applySeasonOutcomeInTransaction(tx, {
            seasonId: season.id,
            matchId: firstMatch.id,
            sourceType: "battle",
            sourceId: battleOne,
            winnerId: creatorA,
          }),
          true,
        );
      });
      await repository.transaction(async (tx) => {
        assert.equal(
          await seasons.applyConfirmedAbandonmentInTransaction(tx, {
            seasonId: season.id,
            matchId: secondMatch.id,
            sourceId: `abandonment-${randomUUID()}`,
            abandonedCreatorId: creatorC,
          }),
          true,
        );
      });

      const semifinal = (await repository.matches(season.id)).find((match) => match.round === 2)!;
      assert.equal(semifinal.creatorAId, creatorA);
      assert.equal(semifinal.creatorBId, creatorD);
      assert.equal(semifinal.status, "ready");

      const finalBattle = `season-battle-${randomUUID()}`;
      await insertEndedBattle(finalBattle, creatorA, creatorD, 200, 300);
      await db.query(
        "insert into battle_energy_supporters (battle_id, side, user_id) values ($1, 'A', $2)",
        [finalBattle, supporters[0]],
      );
      const finalVoter = await createUser("final-voter");
      await db.query(
        "insert into votes (battle_id, round, user_id, device_id, side, cast_at) values ($1, 1, $2, 'device-final', 'A', now())",
        [finalBattle, finalVoter],
      );
      await db.query(
        `insert into notifications
          (recipient_id, event_key, category, title, body, route_type, route_id)
         values ($1, $2, 'decisive_vote', 'Ta voix a compté', 'Ta voix a compté.', 'ceremony', $3)`,
        [finalVoter, `decisive-vote:${finalBattle}:${finalVoter}`, finalBattle],
      );

      await repository.transaction(async (tx) => {
        assert.equal(await seasons.attachBattleInTransaction(tx, semifinal.id, finalBattle), true);
      });
      clock = Date.parse("2026-11-14T20:00:00.000Z");
      assert.equal(await seasons.activateDueMatches(new Date(clock)), 1);
      await repository.transaction(async (tx) => {
        assert.equal(
          await seasons.applySeasonOutcomeInTransaction(tx, {
            seasonId: season.id,
            matchId: semifinal.id,
            sourceType: "battle",
            sourceId: finalBattle,
            winnerId: creatorA,
          }),
          true,
        );
      });

      assert.equal((await seasons.getSeason(season.id)).status, "completed");
      assert.equal((await seasons.currentSeason())?.id, season.id);
      const completedMatches = await db.query<{ status: string; battle_id: string | null }>(
        "select status, battle_id from season_matches where season_id = $1 order by round, position",
        [season.id],
      );
      assert.equal(completedMatches.rows.filter((match) => match.status === "completed").length, 3);
      const linkedBattleIds = completedMatches.rows.flatMap((match) => match.battle_id ?? []);
      assert.equal(
        (await db.query("select 1 from battle_energy_supporters where battle_id = any($1::text[])", [linkedBattleIds]))
          .rowCount,
        5,
      );
      const metrics = await app.get(BattlesService).seasonActivityMetrics(linkedBattleIds);
      assert.equal(metrics.length, 4);
      const activeSupporters = new Map(metrics.map((metric) => [metric.creatorId, metric.activeSupporters]));
      assert.deepEqual(
        [creatorA, creatorB, creatorC, creatorD].map((creatorId) => activeSupporters.get(creatorId)),
        [4, 1, 1, 1],
      );
      const ranking = await seasons.tribeRanking(season.id, voter);
      assert.deepEqual(ranking.items.map(({ creatorId, rank, activeSupporters }) => [creatorId, rank, activeSupporters]), [
        [creatorA, 1, 4],
        [creatorC, 2, 1],
        [creatorB, 3, 1],
        [creatorD, 4, 1],
      ]);
      const creatorsRanking = await seasons.creatorRanking(season.id, voter, "season");
      assert.equal(creatorsRanking.items.length, 4);
      assert.equal(creatorsRanking.items.find((entry) => entry.creatorId === creatorA)?.wins, 2);
      assert.equal(
        Object.hasOwn(creatorsRanking.items.find((entry) => entry.creatorId === creatorA)!, "category"),
        true,
      );
      assert.equal(
        Object.hasOwn(ranking.items.find((entry) => entry.creatorId === creatorA)!, "avatarUrl"),
        true,
      );
      const weeklyCreatorsRanking = await seasons.creatorRanking(season.id, voter, "week");
      assert.equal(weeklyCreatorsRanking.items.find((entry) => entry.creatorId === creatorA)?.wins, 1);
      const votersRanking = await seasons.voterRanking(season.id, voter, "season");
      assert.ok(votersRanking.myRank);
      assert.equal(votersRanking.items.some((entry) => entry.isCurrentUser), true);
      assert.equal(
        Object.hasOwn(votersRanking.items.find((entry) => entry.userId === voter)!, "avatarUrl"),
        true,
      );
      const credits = await seasons.voterCreditsPage(season.id, voter, undefined, 1);
      assert.equal(credits.roll.seasonName, "Saison test");
      assert.equal(credits.roll.creatorNames.length, 4);
      assert.ok(credits.roll.championName);
      assert.ok(credits.roll.voteCount >= 0);
      assert.deepEqual(
        credits.roll.decisiveVoiceNames,
        (await db.query<{ pseudo: string }>(
          "select pseudo from users where id = $1",
          [finalVoter],
        )).rows.map(({ pseudo }) => pseudo),
      );
      assert.equal(credits.items.length, 1);
      assert.equal("userId" in credits.items[0]!, false);
      assert.ok(credits.nextCursor);
    });
  },
);
