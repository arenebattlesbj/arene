import "reflect-metadata";
import type { INestApplication } from "@nestjs/common";
import { Test } from "@nestjs/testing";
import assert from "node:assert/strict";
import { randomBytes, randomUUID } from "node:crypto";
import type { AddressInfo } from "node:net";
import { SignJWT } from "jose";
import { after, before, describe, it } from "node:test";
import pg from "pg";
import { AppModule, configureApp } from "../app.module.ts";
import type { AppConfig } from "../config.ts";
import { createPool, migrate } from "../db/database.ts";
import { MediaService } from "./media.service.ts";
import { InMemoryMediaQueue, MEDIA_QUEUE } from "./media.queue.ts";
import { MediaRepository } from "./media.repository.ts";
import { InMemoryMediaStorage, MEDIA_STORAGE } from "./media.storage.ts";

const databaseUrl = process.env.DATABASE_URL_TEST;
const jwtSecret = "arene-media-test-secret-0123456789";

describe("API médias PostgreSQL", { skip: databaseUrl ? false : "DATABASE_URL_TEST absent" }, () => {
  const schema = `media_test_${randomBytes(4).toString("hex")}`;
  const admin = new pg.Pool({ connectionString: databaseUrl });
  const db = createPool({ databaseUrl: databaseUrl ?? "", databaseSchema: schema });
  let app: INestApplication;
  let url = "";
  let ownerId = "";
  let ownerToken = "";
  let otherToken = "";
  let storage: InMemoryMediaStorage;
  let queue: InMemoryMediaQueue;

  async function createAccount(pseudo: string) {
    const user = await db.query<{ id: string }>(
      "insert into users (email, email_verified_at, pseudo) values ($1, now(), $2) returning id",
      [`${pseudo.toLowerCase()}-${randomUUID()}@example.test`, pseudo],
    );
    const id = user.rows[0]!.id;
    const deviceKey = `device-${randomUUID()}`;
    await db.query("insert into devices (user_id, device_key, platform) values ($1, $2, 'web')", [id, deviceKey]);
    await db.query("insert into user_roles (user_id, role) values ($1, 'membre')", [id]);
    const token = await new SignJWT({ deviceId: deviceKey, deviceVersion: 0 })
      .setProtectedHeader({ alg: "HS256" })
      .setSubject(id)
      .setIssuedAt()
      .setExpirationTime("1h")
      .sign(new TextEncoder().encode(jwtSecret));
    return { id, token };
  }

  async function request(path: string, method: string, token?: string, body?: unknown, idempotencyKey?: string) {
    const headers: Record<string, string> = {};
    if (token) headers.authorization = `Bearer ${token}`;
    if (body !== undefined) headers["content-type"] = "application/json";
    if (idempotencyKey) headers["idempotency-key"] = idempotencyKey;
    return fetch(`${url}${path}`, {
      method,
      headers,
      body: body === undefined ? undefined : JSON.stringify(body),
    });
  }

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
    const moduleRef = await Test.createTestingModule({ imports: [AppModule.register(config)] }).compile();
    app = moduleRef.createNestApplication({ logger: false });
    configureApp(app);
    await app.listen(0);
    url = `http://localhost:${(app.getHttpServer().address() as AddressInfo).port}`;
    storage = app.get(MEDIA_STORAGE);
    queue = app.get(MEDIA_QUEUE);
    const owner = await createAccount("MediaOwner");
    const other = await createAccount("MediaOther");
    ownerId = owner.id;
    ownerToken = owner.token;
    otherToken = other.token;
  });

  after(async () => {
    await app?.close();
    await db.end();
    await admin.query(`drop schema ${schema} cascade`);
    await admin.end();
  });

  it("crée un dépôt idempotent, protège son accès et met en file une confirmation valide", async () => {
    const anonymous = await request("/media/uploads", "POST", undefined, {
      mediaType: "image",
      contentType: "image/jpeg",
      sizeBytes: 123,
    }, "media-idempotency-key");
    assert.equal(anonymous.status, 401);

    const body = { mediaType: "image", contentType: "image/jpeg", sizeBytes: 123 };
    const created = await request("/media/uploads", "POST", ownerToken, body, "media-idempotency-key");
    assert.equal(created.status, 201);
    const upload = await created.json() as { mediaId: string; uploadUrl: string; status: string };
    assert.equal(upload.status, "uploading");
    assert.ok(upload.uploadUrl.startsWith("https://storage.test/"));

    const repeated = await request("/media/uploads", "POST", ownerToken, body, "media-idempotency-key");
    assert.equal((await repeated.json() as { mediaId: string }).mediaId, upload.mediaId);

    const forbiddenOwner = await request(`/media/${upload.mediaId}`, "GET", otherToken);
    assert.equal(forbiddenOwner.status, 404);
    const incomplete = await request(`/media/${upload.mediaId}/complete`, "POST", ownerToken);
    assert.equal(incomplete.status, 409);

    storage.seed(`originals/${upload.mediaId}/source`, { sizeBytes: 123, contentType: "image/jpeg" });
    const completed = await request(`/media/${upload.mediaId}/complete`, "POST", ownerToken);
    assert.equal(completed.status, 200);
    assert.equal((await completed.json() as { status: string }).status, "queued");
    const repeatedCompletion = await request(`/media/${upload.mediaId}/complete`, "POST", ownerToken);
    assert.equal(repeatedCompletion.status, 200);
    assert.deepEqual(queue.jobs, [upload.mediaId]);

    const status = await request(`/media/${upload.mediaId}`, "GET", ownerToken);
    assert.equal((await status.json() as { status: string }).status, "queued");
  });

  it("réserve les routes de modération aux rôles régie", async () => {
    const response = await request("/media/123e4567-e89b-12d3-a456-426614174000/moderation-preview", "GET", ownerToken);
    assert.equal(response.status, 401);
  });

  it("reprend un traitement dont le bail a expiré sans accepter l’ancien bail", async () => {
    const mediaId = randomUUID();
    await db.query(
      `insert into media_assets
        (id, owner_id, idempotency_key, media_type, declared_content_type, declared_size_bytes, status,
         delete_after, processing_lease_until, processing_lease_token)
       values ($1, $2, $3, 'image', 'image/jpeg', 1, 'processing',
               now() + interval '1 day', now() - interval '1 second', $4)`,
      [mediaId, ownerId, `lease-${mediaId}`, randomUUID()],
    );

    const repository = app.get(MediaRepository);
    const reclaimed = await repository.beginProcessing(mediaId);
    if (!reclaimed?.processingLeaseToken) throw new Error("Le bail expiré n’a pas été repris.");
    const firstToken = reclaimed.processingLeaseToken;
    assert.equal(await repository.renewProcessingLease(mediaId, randomUUID()), false);

    await db.query("update media_assets set processing_lease_until = now() - interval '1 second' where id = $1", [mediaId]);
    const reclaimedAgain = await repository.beginProcessing(mediaId);
    if (!reclaimedAgain?.processingLeaseToken) throw new Error("Le traitement n’a pas été repris après expiration du bail.");
    assert.notEqual(reclaimedAgain.processingLeaseToken, firstToken);
    assert.equal(await repository.renewProcessingLease(mediaId, firstToken), false);
  });

  it("planifie la suppression de l’original après approbation sans toucher aux variantes", async () => {
    const mediaId = randomUUID();
    const sourceKey = `originals/${mediaId}/source`;
    const variants = { image: `processed/${mediaId}/image`, preview: `processed/${mediaId}/preview` };
    await db.query(
      `insert into media_assets
        (id, owner_id, idempotency_key, media_type, declared_content_type, declared_size_bytes,
         source_key, variant_keys, status, delete_after)
       values ($1, $2, $3, 'image', 'image/jpeg', 1, $4, $5, 'pending_moderation', now() + interval '1 day')`,
      [mediaId, ownerId, `retention-${mediaId}`, sourceKey, JSON.stringify(variants)],
    );

    const repository = app.get(MediaRepository);
    const approved = await repository.moderate(mediaId, true, null, ownerId);
    assert.equal(approved?.status, "ready");
    const dueSources = await repository.readySourcesToDelete(new Date(Date.now() + 1_000));
    assert.ok(dueSources.some((media) => media.id === mediaId && media.sourceKey === sourceKey));

    await repository.clearReadySource(mediaId, sourceKey, new Date(Date.now() + 1_000));
    const stored = await db.query<{ source_key: string | null; variant_keys: Record<string, string> }>(
      "select source_key, variant_keys from media_assets where id = $1",
      [mediaId],
    );
    assert.equal(stored.rows[0]?.source_key, null);
    assert.deepEqual(stored.rows[0]?.variant_keys, variants);
  });

  it("donne à la régie un rendu lisible pour examiner photos et vidéos", async () => {
    const imageId = randomUUID();
    const videoId = randomUUID();
    const imageKey = `processed/${imageId}/image`;
    const videoKey = `processed/${videoId}/360p`;
    const imageVariants = { image: imageKey, preview: `processed/${imageId}/preview` };
    const videoVariants = { "360p": videoKey, preview: `processed/${videoId}/preview` };
    for (const [id, mediaType, contentType, variants] of [
      [imageId, "image", "image/jpeg", imageVariants],
      [videoId, "video", "video/mp4", videoVariants],
    ] as const) {
      await db.query(
        `insert into media_assets
          (id, owner_id, idempotency_key, media_type, declared_content_type, declared_size_bytes,
           variant_keys, status, delete_after)
         values ($1, $2, $3, $4, $5, 1, $6, 'pending_moderation', now() + interval '1 day')`,
        [id, ownerId, `preview-${id}`, mediaType, contentType, JSON.stringify(variants)],
      );
    }
    storage.seed(imageKey, { sizeBytes: 123, contentType: "image/jpeg" });
    storage.seed(videoKey, { sizeBytes: 456, contentType: "video/mp4" });

    const service = app.get(MediaService);
    const imagePreview = await service.moderationPreview(imageId);
    const videoPreview = await service.moderationPreview(videoId);
    assert.equal(imagePreview.mediaType, "image");
    assert.ok(imagePreview.previewUrl.includes(encodeURIComponent(imageKey)));
    assert.equal(videoPreview.mediaType, "video");
    assert.ok(videoPreview.previewUrl.includes(encodeURIComponent(videoKey)));
  });
});
