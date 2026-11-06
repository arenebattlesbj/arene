import "reflect-metadata";
import assert from "node:assert/strict";
import { randomBytes, randomUUID } from "node:crypto";
import { after, before, describe, it } from "node:test";
import pg from "pg";
import { ConflictException, NotFoundException, type INestApplication } from "@nestjs/common";
import { Test } from "@nestjs/testing";
import { AppModule } from "../app.module.ts";
import type { AppConfig } from "../config.ts";
import { createPool, migrate } from "../db/database.ts";
import { BlocksService } from "../moderation/blocks.service.ts";
import { InMemoryMediaStorage, MEDIA_STORAGE } from "../media/media.storage.ts";
import { CreatorChallengesService } from "./creator-challenges.service.ts";

const databaseUrl = process.env.DATABASE_URL_TEST;

describe(
  "défis entre créateurs PostgreSQL",
  { skip: databaseUrl ? false : "DATABASE_URL_TEST absent" },
  () => {
    const schema = `creator_challenge_test_${randomBytes(4).toString("hex")}`;
    const admin = new pg.Pool({ connectionString: databaseUrl });
    const db = createPool({ databaseUrl: databaseUrl ?? "", databaseSchema: schema });
    let app: INestApplication;
    let service: CreatorChallengesService;
    let blocks: BlocksService;
    let storage: InMemoryMediaStorage;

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
        jwtSecret: "arene-creator-challenge-test-secret-012345",
        googleClientIds: [],
        facebookAppId: "",
        facebookAppSecret: "",
      };
      const moduleRef = await Test.createTestingModule({
        imports: [AppModule.register(config)],
      }).compile();
      app = moduleRef.createNestApplication({ logger: false });
      await app.init();
      service = app.get(CreatorChallengesService);
      blocks = app.get(BlocksService);
      storage = app.get(MEDIA_STORAGE);
      if (!(storage instanceof InMemoryMediaStorage)) {
        throw new Error("Le test E2E exige le stockage média mémoire.");
      }
    });

    after(async () => {
      await app?.close();
      await db.end();
      await admin.query(`drop schema ${schema} cascade`);
      await admin.end();
    });

    async function createCreator(name: string) {
      const id = randomUUID();
      await db.query(
        `insert into users (id, email, email_verified_at, pseudo)
         values ($1, $2, now(), $3)`,
        [id, `${name.toLowerCase()}-${id}@example.test`, name],
      );
      await db.query(
        `insert into user_roles (user_id, role)
         values ($1, 'membre'), ($1, 'createur_verifie')`,
        [id],
      );
      await db.query(
        "insert into profiles (user_id, camp_name, camp_color_id) values ($1, $2, 'lagoon')",
        [id, `Les ${name}`],
      );
      return id;
    }

    async function createMedia(ownerId: string) {
      const id = randomUUID();
      const key = `challenge-${id}.jpg`;
      await db.query(
        `insert into media_assets
          (id, owner_id, idempotency_key, media_type, declared_content_type,
           declared_size_bytes, variant_keys, status, width, height, delete_after)
         values ($1, $2, $3, 'image', 'image/jpeg', 100,
           jsonb_build_object('image', $4::text), 'ready', 640, 640, now() + interval '1 day')`,
        [id, ownerId, `challenge-${id}`, key],
      );
      storage.seed(key, { sizeBytes: 100, contentType: "image/jpeg" });
      return id;
    }

    it("refuse l’auto-défi, les personnes bloquées et un quatrième défi en attente", async () => {
      const challengerId = await createCreator("Challenger");
      const targetId = await createCreator("Target");
      const mediaId = await createMedia(challengerId);
      await assert.rejects(
        service.create(challengerId, challengerId, "Un thème", mediaId, `self-${randomUUID()}`),
        ConflictException,
      );
      await blocks.block(targetId, challengerId);
      await assert.rejects(
        service.create(challengerId, targetId, "Un thème", mediaId, `blocked-${randomUUID()}`),
        NotFoundException,
      );
      await blocks.unblock(targetId, challengerId);

      for (let index = 0; index < 3; index++) {
        await service.create(
          challengerId,
          targetId,
          `Défi ${index}`,
          mediaId,
          `pending-${index}-${randomUUID()}`,
        );
      }
      await assert.rejects(
        service.create(challengerId, targetId, "Le suivant", mediaId, `pending-four-${randomUUID()}`),
        ConflictException,
      );
    });

    it("expire après 48 h, accepte le média de réponse et programme un duel aux couleurs distinctes", async () => {
      const challengerId = await createCreator("CreateurA");
      const challengedId = await createCreator("CreateurB");
      const moderatorId = await createCreator("RegieCreator");
      await db.query("insert into user_roles (user_id, role) values ($1, 'regie')", [moderatorId]);
      const challengerMediaId = await createMedia(challengerId);
      const responseMediaId = await createMedia(challengedId);

      const expired = await service.create(
        challengerId,
        challengedId,
        "Défi expiré",
        challengerMediaId,
        `expired-${randomUUID()}`,
      );
      await db.query(
        "update creator_challenges set expires_at = now() - interval '1 second' where id = $1",
        [expired.id],
      );
      await assert.rejects(
        service.respond(challengedId, expired.id, "accept", responseMediaId),
        ConflictException,
      );
      const expiredStatus = await db.query<{ status: string }>(
        "select status from creator_challenges where id = $1",
        [expired.id],
      );
      assert.equal(expiredStatus.rows[0]?.status, "expired");

      const key = `accepted-${randomUUID()}`;
      const challenge = await service.create(
        challengerId,
        challengedId,
        "Meilleure danse sur Gbê",
        challengerMediaId,
        key,
      );
      const replay = await service.create(
        challengerId,
        challengedId,
        "Meilleure danse sur Gbê",
        challengerMediaId,
        key,
      );
      assert.equal(replay.id, challenge.id);
      await service.respond(challengedId, challenge.id, "accept", responseMediaId);
      const beforeSchedule = await service.regieQueue();
      assert.ok(beforeSchedule.items.some((item) => item.id === challenge.id));

      const beninParts = new Intl.DateTimeFormat("en-CA", {
        timeZone: "Africa/Porto-Novo",
        year: "numeric",
        month: "2-digit",
        day: "2-digit",
      }).formatToParts(new Date(Date.now() + 48 * 60 * 60_000));
      const parts = Object.fromEntries(beninParts.map(({ type, value }) => [type, value]));
      const opensAt = new Date(Date.UTC(Number(parts.year), Number(parts.month) - 1, Number(parts.day), 9));
      const closesAt = new Date(opensAt.getTime() + 10 * 60 * 60_000);
      const scheduled = await service.schedule(
        moderatorId,
        challenge.id,
        opensAt.toISOString(),
        closesAt.toISOString(),
      );
      const duel = await db.query<{
        creator_a_color: string;
        creator_b_color: string;
      }>(
        `select a.camp_color_id as creator_a_color, b.camp_color_id as creator_b_color
         from duel_candidates a join duel_candidates b
           on a.duel_id = b.duel_id and a.side = 'A' and b.side = 'B'
         where a.duel_id = $1`,
        [scheduled.duelId],
      );
      assert.equal(duel.rows.length, 1);
      assert.notEqual(duel.rows[0]?.creator_a_color, duel.rows[0]?.creator_b_color);
      const status = await db.query<{ status: string; scheduled_duel_id: string }>(
        "select status, scheduled_duel_id from creator_challenges where id = $1",
        [challenge.id],
      );
      assert.equal(status.rows[0]?.status, "scheduled");
      assert.equal(status.rows[0]?.scheduled_duel_id, scheduled.duelId);
    });
  },
);
