import "reflect-metadata";
import assert from "node:assert/strict";
import { randomBytes, randomUUID } from "node:crypto";
import type { INestApplication } from "@nestjs/common";
import { Test } from "@nestjs/testing";
import { after, before, describe, it } from "node:test";
import pg from "pg";
import { AppModule } from "../app.module.ts";
import type { AppConfig } from "../config.ts";
import { createPool, migrate } from "../db/database.ts";
import { GloryRepository } from "./glory.repository.ts";
import { GloryService } from "./glory.service.ts";

const databaseUrl = process.env.DATABASE_URL_TEST;
const jwtSecret = "arene-glory-e2e-secret-0123456789abcdef";

describe(
  "gloire, séries et Jury du Peuple contre PostgreSQL",
  { skip: databaseUrl ? false : "DATABASE_URL_TEST absent" },
  () => {
    const schema = `glory_test_${randomBytes(4).toString("hex")}`;
    const admin = new pg.Pool({ connectionString: databaseUrl });
    const db = createPool({ databaseUrl: databaseUrl ?? "", databaseSchema: schema });
    let app: INestApplication;
    let repository: GloryRepository;
    let glory: GloryService;
    let userId: string;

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
        jwtSecret,
        googleClientIds: [],
        facebookAppId: "",
        facebookAppSecret: "",
      };
      const moduleRef = await Test.createTestingModule({
        imports: [AppModule.register(config)],
      }).compile();
      app = moduleRef.createNestApplication({ logger: false });
      await app.init();
      repository = app.get(GloryRepository);
      glory = app.get(GloryService);
      userId = await createUser("voter");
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

    it("attribue les pronostics et effets de verdict une seule fois, avec rollback commun", async () => {
      const creator = await createUser("creator");
      const duelId = randomUUID();
      const occurredAt = new Date("2026-10-30T20:00:00.000Z");
      const verdict = {
        sourceType: "duel" as const,
        sourceId: duelId,
        occurredAt,
        creators: [{ userId: creator, outcome: "won" as const }],
        predictions: [{ userId, correct: true }],
      };

      await repository.transaction(async (tx) => {
        assert.equal(await glory.applyVerdictEffectsInTransaction(tx, verdict), true);
      });
      await repository.transaction(async (tx) => {
        assert.equal(await glory.applyVerdictEffectsInTransaction(tx, verdict), false);
      });
      assert.equal((await glory.getProfile(userId)).flair, 10);
      assert.equal((await glory.getProfile(creator)).awards.some((award) => award.code === "creator-first-victory"), true);

      const failedVerdict = { ...verdict, sourceId: randomUUID(), predictions: [{ userId, correct: true }] };
      await assert.rejects(
        repository.transaction(async (tx) => {
          await glory.applyVerdictEffectsInTransaction(tx, failedVerdict);
          throw new Error("rollback attendu");
        }),
        /rollback attendu/u,
      );
      assert.equal((await glory.getProfile(userId)).flair, 10);
      await assert.rejects(
        db.query("update flair_ledger set delta = delta where user_id = $1", [userId]),
        /ajout seul/u,
      );
    });

    it("compte les voix décisives enregistrées au profil", async () => {
      const sourceId = randomUUID();
      await db.query(
        `insert into notifications
          (recipient_id, event_key, category, title, body, route_type, route_id)
         values
          ($1, $2, 'decisive_vote', 'Ta voix a compté', 'Ta voix a compté.', 'duel', $3),
          ($1, $4, 'decisive_vote', 'Ta voix a compté', 'Ta voix a compté.', 'duel', $5)`,
        [
          userId,
          `decisive-vote:${sourceId}:${userId}`,
          sourceId,
          `decisive-vote:${randomUUID()}:${userId}`,
          randomUUID(),
        ],
      );

      assert.equal((await glory.getProfile(userId)).decisiveVotes, 2);
    });

    it("applique les jours béninois, les gels plafonnés et refuse un titre non gagné", async () => {
      await assert.rejects(glory.selectTitle(userId, "battle-oracle"));

      await repository.transaction(async (tx) => {
        assert.equal(await glory.grantDailyQuestsFreezeInTransaction(tx, userId, "quest-set-1"), true);
        assert.equal(await glory.grantDailyQuestsFreezeInTransaction(tx, userId, "quest-set-2"), true);
        assert.equal(await glory.grantDailyQuestsFreezeInTransaction(tx, userId, "quest-set-3"), false);
        const first = await glory.recordDailyVoteInTransaction(
          tx,
          userId,
          randomUUID(),
          new Date("2026-10-30T22:30:00.000Z"),
        );
        assert.deepEqual(first, { recorded: true, streakDays: 1 });
      });
      await repository.transaction(async (tx) => {
        const next = await glory.recordDailyVoteInTransaction(
          tx,
          userId,
          randomUUID(),
          new Date("2026-11-01T22:30:00.000Z"),
        );
        assert.deepEqual(next, { recorded: true, streakDays: 2 });
      });
      const profile = await glory.getProfile(userId);
      assert.equal(profile.streak.voteStreakDays, 2);
      assert.equal(profile.streak.lastActivityDay, "2026-11-01");
      assert.equal(profile.freezes, 1);

      await repository.transaction(async (tx) => {
        assert.equal(
          await glory.awardInTransaction(tx, userId, "battle-oracle", "permanent", "battle", randomUUID()),
          true,
        );
      });
      await glory.selectTitle(userId, "battle-oracle");
      assert.equal((await glory.getProfile(userId)).selectedTitle, "battle-oracle");
    });

    it("tire sept membres et sept remplaçants, puis remplace un refus", async () => {
      const battleId = randomUUID();
      const creators = [await createUser("host-a"), await createUser("host-b")];
      await db.query(
        `insert into battles (id, creator_a, creator_b, jurors, final_tier_min_supporters, status)
         values ($1, $2, $3, $4, 1, 'ended')`,
        [battleId, creators[0], creators[1], creators],
      );
      const spectators = await Promise.all(Array.from({ length: 16 }, (_, index) => createUser(`spectator-${index}`)));
      for (const spectatorId of [...spectators, ...creators]) {
        await db.query(
          `insert into battle_round_spectators
             (battle_id, round, user_id, account_verified, account_created_at, watched_a_at, watched_b_at)
           values ($1, 1, $2, true, now() - interval '30 days', now(), now())`,
          [battleId, spectatorId],
        );
      }

      const draw = await glory.drawPeopleJury(battleId);
      assert.equal(draw.status, "inviting");
      assert.equal(draw.invitationsStarted, true);
      const drawId = (await db.query<{ id: string }>(
        "select id from people_jury_draws where battle_id = $1",
        [battleId],
      )).rows[0]!.id;
      const candidates = await repository.getJuryCandidates(drawId);
      assert.equal(candidates.length, 16);
      assert.equal(candidates.some((candidate) => creators.includes(candidate.userId)), false);
      assert.equal(candidates.filter((candidate) => candidate.drawOrder <= 14).length, 14);

      let invitation = (await db.query<{ id: string; user_id: string }>(
        "select id, user_id from people_jury_invitations where draw_id = $1 and status = 'pending'",
        [drawId],
      )).rows[0]!;
      await glory.respondToJuryInvitation(invitation.id, invitation.user_id, false);
      invitation = (await db.query<{ id: string; user_id: string }>(
        "select id, user_id from people_jury_invitations where draw_id = $1 and status = 'pending' and invitation_order > 7",
        [drawId],
      )).rows[0]!;
      const firstReplacementOrder = (await db.query<{ invitation_order: number }>(
        "select invitation_order from people_jury_invitations where id = $1",
        [invitation.id],
      )).rows[0]!.invitation_order;
      assert.equal(firstReplacementOrder, 8);

      for (let accepted = 0; accepted < 7; accepted += 1) {
        const pending = await db.query<{ id: string; user_id: string }>(
          "select id, user_id from people_jury_invitations where draw_id = $1 and status = 'pending' order by invitation_order limit 1",
          [drawId],
        );
        assert.ok(pending.rows[0]);
        await glory.respondToJuryInvitation(pending.rows[0]!.id, pending.rows[0]!.user_id, true);
      }
      const drawState = await db.query<{ status: string }>(
        "select status from people_jury_draws where id = $1",
        [drawId],
      );
      assert.equal(drawState.rows[0]?.status, "complete");
      const accepted = await db.query<{ count: number }>(
        "select count(*)::int as count from people_jury_invitations where draw_id = $1 and status = 'accepted'",
        [drawId],
      );
      assert.equal(accepted.rows[0]?.count, 7);
      const acceptedMembers = await db.query<{ user_id: string }>(
        "select user_id from people_jury_invitations where draw_id = $1 and status = 'accepted'",
        [drawId],
      );
      await repository.transaction(async (tx) => {
        assert.equal(await glory.revealPeopleJuryInTransaction(tx, battleId), true);
      });
      await repository.transaction(async (tx) => {
        assert.equal(await glory.revealPeopleJuryInTransaction(tx, battleId), false);
      });
      for (const member of acceptedMembers.rows) {
        assert.equal(
          (await glory.getProfile(member.user_id)).awards.some(
            (award) => award.code === "voter-people-jury",
          ),
          true,
        );
      }
      const panel = await glory.peopleJuryPanel(battleId, userId);
      assert.equal(panel.status, "revealed");
      assert.equal(panel.members.length, 7);
    });

    it("n’ouvre pas de Jury si le vivier ne permet pas sept acceptations", async () => {
      const battleId = randomUUID();
      const creators = [await createUser("few-host-a"), await createUser("few-host-b")];
      await db.query(
        `insert into battles (id, creator_a, creator_b, jurors, final_tier_min_supporters, status)
         values ($1, $2, $3, $4, 1, 'ended')`,
        [battleId, creators[0], creators[1], creators],
      );
      const spectators = await Promise.all(Array.from({ length: 6 }, (_, index) => createUser(`few-spectator-${index}`)));
      for (const spectatorId of spectators) {
        await db.query(
          `insert into battle_round_spectators
             (battle_id, round, user_id, account_verified, account_created_at, watched_a_at, watched_b_at)
           values ($1, 1, $2, true, now() - interval '30 days', now(), now())`,
          [battleId, spectatorId],
        );
      }

      const draw = await glory.drawPeopleJury(battleId);
      assert.equal(draw.status, "cancelled");
      assert.equal(draw.invitationsStarted, false);
      const invitations = await db.query<{ count: number }>(
        `select count(*)::int as count from people_jury_invitations i
         join people_jury_draws d on d.id = i.draw_id where d.battle_id = $1`,
        [battleId],
      );
      assert.equal(invitations.rows[0]?.count, 0);
    });
  },
);
