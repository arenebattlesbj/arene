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
  let regieToken = "";
  let storage: InMemoryMediaStorage;
  let queue: InMemoryMediaQueue;

  async function createAccount(pseudo: string, roles = ["membre"]) {
    const user = await db.query<{ id: string }>(
      "insert into users (email, email_verified_at, pseudo) values ($1, now(), $2) returning id",
      [`${pseudo.toLowerCase()}-${randomUUID()}@example.test`, pseudo],
    );
    const id = user.rows[0]!.id;
    const deviceKey = `device-${randomUUID()}`;
    await db.query("insert into devices (user_id, device_key, platform) values ($1, $2, 'web')", [id, deviceKey]);
    for (const role of roles) await db.query("insert into user_roles (user_id, role) values ($1, $2)", [id, role]);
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
    const owner = await createAccount("MediaOwner", ["membre", "createur_verifie"]);
    const other = await createAccount("MediaOther");
    const regie = await createAccount("MediaRegie", ["membre", "regie"]);
    ownerId = owner.id;
    ownerToken = owner.token;
    otherToken = other.token;
    regieToken = regie.token;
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
    const anonymous = await request("/media/moderation-queue", "GET");
    assert.equal(anonymous.status, 401);
    const forbidden = await request("/media/moderation-queue", "GET", ownerToken);
    assert.equal(forbidden.status, 403);

    const older = randomUUID();
    const newer = randomUUID();
    const ready = randomUUID();
    await db.query("delete from media_assets where status = 'pending_moderation'");
    await db.query(
      `insert into media_assets
        (id, owner_id, idempotency_key, media_type, declared_content_type, declared_size_bytes, status, variant_keys, created_at, delete_after)
       values ($1, $4, $5, 'image', 'image/jpeg', 100, 'pending_moderation', '{}'::jsonb, '1926-01-01T10:00:00.123900Z', now() + interval '1 day'),
              ($2, $4, $6, 'image', 'image/jpeg', 100, 'pending_moderation', '{}'::jsonb, '1926-01-01T10:00:00.124900Z', now() + interval '1 day'),
              ($3, $4, $7, 'image', 'image/jpeg', 100, 'ready', $8::jsonb, now(), now() + interval '1 day')`,
      [older, newer, ready, ownerId, `queue-old-${older}`, `queue-new-${newer}`, `queue-ready-${ready}`, JSON.stringify({ image: `processed/${ready}/image` })],
    );
    const first = await request("/media/moderation-queue?limit=1", "GET", regieToken);
    assert.equal(first.status, 200);
    const firstBody = await first.json() as { items: Array<{ id: string }>; nextCursor: string | null };
    assert.equal(firstBody.items.length, 1);
    assert.equal(firstBody.items[0]!.id, older);
    assert.ok(firstBody.nextCursor);

    const second = await request(`/media/moderation-queue?limit=1&cursor=${encodeURIComponent(firstBody.nextCursor!)}`, "GET", regieToken);
    assert.equal(second.status, 200);
    const secondBody = await second.json() as { items: Array<{ id: string }>; nextCursor: string | null };
    assert.equal(secondBody.items.length, 1);
    assert.equal(secondBody.items[0]!.id, newer);
    assert.notEqual(secondBody.items[0]!.id, firstBody.items[0]!.id);

    storage.seed(`processed/${ready}/image`, { sizeBytes: 100, contentType: "image/jpeg" });
    const media = await request(`/regie/createurs/${ownerId}/medias`, "GET", regieToken);
    assert.equal(media.status, 200);
    const mediaBody = await media.json() as { items: Array<{ id: string }> };
    assert.deepEqual(mediaBody.items.map((item) => item.id), [ready]);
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

  it("publie un média prêt dès la fin du traitement automatique", async () => {
    const mediaId = randomUUID();
    const leaseToken = randomUUID();
    const sourceKey = `originals/${mediaId}/source`;
    const variants = { image: `processed/${mediaId}/image` };
    await db.query(
      `insert into media_assets
        (id, owner_id, idempotency_key, media_type, declared_content_type,
         declared_size_bytes, source_key, status, delete_after,
         processing_lease_until, processing_lease_token)
       values ($1, $2, $3, 'image', 'image/jpeg', 100, $4, 'processing',
               now() + interval '1 day', now() + interval '1 minute', $5)`,
      [mediaId, ownerId, `processed-${mediaId}`, sourceKey, leaseToken],
    );

    const repository = app.get(MediaRepository);
    await repository.completeProcessing(mediaId, leaseToken, {
      keys: variants,
      width: 640,
      height: 480,
      durationSeconds: null,
    });
    const stored = await db.query<{
      status: string;
      variant_keys: Record<string, string>;
      width: number;
      height: number;
      source_delete_after: Date | null;
    }>(
      `select status, variant_keys, width, height, source_delete_after
       from media_assets where id = $1`,
      [mediaId],
    );
    assert.equal(stored.rows[0]?.status, "ready");
    assert.deepEqual(stored.rows[0]?.variant_keys, variants);
    assert.equal(stored.rows[0]?.width, 640);
    assert.equal(stored.rows[0]?.height, 480);
    assert.ok(stored.rows[0]?.source_delete_after);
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
    assert.equal(
      storage.readUrlRequests.find((request) => request.key === imageKey)?.expiresSeconds,
      300,
    );
  });

  it("renvoie l’aperçu d’une vidéo approuvée comme poster sans exposer preview", async () => {
    const mediaId = randomUUID();
    const videoKey = `processed/${mediaId}/360p`;
    const previewKey = `processed/${mediaId}/preview`;
    const thumbnailKey = `processed/${mediaId}/thumbnail`;
    const variants = { "360p": videoKey, preview: previewKey, thumbnail: thumbnailKey };
    await db.query(
      `insert into media_assets
        (id, owner_id, idempotency_key, media_type, declared_content_type, declared_size_bytes,
         variant_keys, status, delete_after)
       values ($1, $2, $3, 'video', 'video/mp4', 1, $4, 'ready', now() + interval '1 day')`,
      [mediaId, ownerId, `approved-poster-${mediaId}`, JSON.stringify(variants)],
    );
    storage.seed(videoKey, { sizeBytes: 456, contentType: "video/mp4" });
    storage.seed(previewKey, { sizeBytes: 123, contentType: "image/jpeg" });
    storage.seed(thumbnailKey, { sizeBytes: 789, contentType: "image/jpeg" });

    const [approved] = await app.get(MediaService).approvedVariants([mediaId]);

    assert.ok(approved);
    assert.ok(approved.variants["360p"]?.includes(encodeURIComponent(videoKey)));
    // Le poster est la vignette nette, pas la miniature floue de 48 px.
    assert.ok(approved.variants.poster?.includes(encodeURIComponent(thumbnailKey)));
    assert.equal(approved.variants.preview, undefined);
    assert.equal(
      storage.readUrlRequests.find((request) => request.key === videoKey)?.expiresSeconds,
      3600,
    );
    assert.equal(
      storage.readUrlRequests.find((request) => request.key === thumbnailKey)?.expiresSeconds,
      3600,
    );
    // La miniature floue n'est jamais signée pour l'application.
    assert.equal(storage.readUrlRequests.some((request) => request.key === previewKey), false);
  });

  it("signe les photos approuvées pour une heure", async () => {
    const mediaId = randomUUID();
    const imageKey = `processed/${mediaId}/image`;
    await db.query(
      `insert into media_assets
        (id, owner_id, idempotency_key, media_type, declared_content_type, declared_size_bytes,
         variant_keys, status, delete_after)
       values ($1, $2, $3, 'image', 'image/jpeg', 1, $4, 'ready', now() + interval '1 day')`,
      [mediaId, ownerId, `approved-image-${mediaId}`, JSON.stringify({ image: imageKey })],
    );
    storage.seed(imageKey, { sizeBytes: 123, contentType: "image/jpeg" });

    const [approved] = await app.get(MediaService).approvedVariants([mediaId]);

    assert.ok(approved);
    assert.ok(approved.variants.image?.includes(encodeURIComponent(imageKey)));
    assert.equal(
      storage.readUrlRequests.find((request) => request.key === imageKey)?.expiresSeconds,
      3600,
    );
  });
});
