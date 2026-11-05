import "reflect-metadata";
import type { INestApplication } from "@nestjs/common";
import { Test } from "@nestjs/testing";
import assert from "node:assert/strict";
import { randomBytes, randomUUID } from "node:crypto";
import type { AddressInfo } from "node:net";
import { after, before, describe, it } from "node:test";
import { SignJWT } from "jose";
import pg from "pg";
import { AppModule, configureApp } from "../app.module.ts";
import type { AppConfig } from "../config.ts";
import { createPool, migrate } from "../db/database.ts";

const databaseUrl = process.env.DATABASE_URL_TEST;
const jwtSecret = "arene-feed-guest-test-secret-012345";

describe("lecture invitée du fil et des duels", { skip: databaseUrl ? false : "DATABASE_URL_TEST absent" }, () => {
  const schema = `feed_guest_test_${randomBytes(4).toString("hex")}`;
  const admin = new pg.Pool({ connectionString: databaseUrl });
  const db = createPool({ databaseUrl: databaseUrl ?? "", databaseSchema: schema });
  let app: INestApplication;
  let url = "";
  let followerToken = "";

  async function request(
    path: string,
    method = "GET",
    authorization?: string,
    body?: unknown,
    idempotencyKey?: string,
  ) {
    const headers: Record<string, string> = {};
    if (authorization !== undefined) headers.authorization = authorization;
    if (body !== undefined) headers["content-type"] = "application/json";
    if (idempotencyKey !== undefined) headers["idempotency-key"] = idempotencyKey;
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

    const ownerId = randomUUID();
    const followerId = randomUUID();
    const deviceKey = `device-${randomUUID()}`;
    await db.query(
      `insert into users (id, email, email_verified_at, pseudo)
       values ($1, $2, now(), $3), ($4, $5, now(), $6)`,
      [
        ownerId,
        `${ownerId}@example.test`,
        `Guest${ownerId.slice(0, 8)}`,
        followerId,
        `${followerId}@example.test`,
        `Follow${followerId.slice(0, 8)}`,
      ],
    );
    await db.query(
      "insert into devices (user_id, device_key, platform) values ($1, $2, 'web')",
      [followerId, deviceKey],
    );
    await db.query("insert into user_roles (user_id, role) values ($1, 'membre')", [followerId]);
    await db.query("insert into follows (follower_id, followed_id) values ($1, $2)", [followerId, ownerId]);
    followerToken = await new SignJWT({ deviceId: deviceKey, deviceVersion: 0 })
      .setProtectedHeader({ alg: "HS256" })
      .setSubject(followerId)
      .setIssuedAt()
      .setExpirationTime("1h")
      .sign(new TextEncoder().encode(jwtSecret));
    await db.query(
      `insert into posts (owner_id, idempotency_key, body, visibility, status, published_at)
       values
         ($1, $2, 'Publication publique', 'public', 'published', now()),
         ($1, $3, 'Publication réservée aux abonnés', 'followers', 'published', now() - interval '1 minute'),
         ($1, $4, 'Publication en modération', 'public', 'pending_moderation', null)`,
      [ownerId, `public-${randomUUID()}`, `followers-${randomUUID()}`, `pending-${randomUUID()}`],
    );
  });

  after(async () => {
    await app?.close();
    await db.end();
    await admin.query(`drop schema ${schema} cascade`);
    await admin.end();
  });

  it("expose uniquement le contenu public aux visiteurs anonymes", async () => {
    const response = await request("/feed");
    const responseBody = await response.text();
    assert.equal(response.status, 200, responseBody);
    const page = JSON.parse(responseBody) as {
      items: Array<{ type: string; content: { body?: string } }>;
      nextCursor: string | null;
    };
    assert.deepEqual(page.items.map(({ content }) => content.body), ["Publication publique"]);
    assert.equal(page.nextCursor, null);

    const authenticatedResponse = await request("/feed", "GET", `Bearer ${followerToken}`);
    assert.equal(authenticatedResponse.status, 200);
    const authenticatedPage = await authenticatedResponse.json() as {
      items: Array<{ content: { body?: string } }>;
    };
    assert.deepEqual(
      authenticatedPage.items.map(({ content }) => content.body).sort(),
      ["Publication publique", "Publication réservée aux abonnés"].sort(),
    );
  });

  it("fait descendre une publication après l’avoir signalée comme vue", async () => {
    const firstResponse = await request("/feed", "GET", `Bearer ${followerToken}`);
    assert.equal(firstResponse.status, 200);
    const firstPage = await firstResponse.json() as {
      items: Array<{
        content: { id?: string; body?: string; feedRank?: number };
      }>;
    };
    const publication = firstPage.items.find(
      ({ content }) => content.body === "Publication publique",
    );
    assert.ok(publication?.content.id);
    assert.equal(publication.content.feedRank, 0);

    const recorded = await request(
      "/feed/views",
      "POST",
      `Bearer ${followerToken}`,
      { postIds: [publication.content.id] },
      `feed-view-${randomUUID()}`,
    );
    assert.equal(recorded.status, 201);

    const refreshedResponse = await request("/feed", "GET", `Bearer ${followerToken}`);
    assert.equal(refreshedResponse.status, 200);
    const refreshedPage = await refreshedResponse.json() as {
      items: Array<{ content: { id?: string; feedRank?: number } }>;
    };
    const refreshedPublication = refreshedPage.items.find(
      ({ content }) => content.id === publication.content.id,
    );
    assert.equal(refreshedPublication?.content.feedRank, 1);
  });

  it("permet de consulter les duels et conserve les interactions protégées", async () => {
    const duels = await request("/duels");
    const duelsBody = await duels.text();
    assert.equal(duels.status, 200, duelsBody);
    assert.deepEqual(JSON.parse(duelsBody), { items: [], nextCursor: null });

    const missingDuel = await request(`/duels/${randomUUID()}`);
    assert.equal(missingDuel.status, 404);
    assert.equal((await request(`/duels/${randomUUID()}/votes`, "POST", undefined, {
      candidateId: randomUUID(),
    })).status, 401);
    assert.equal((await request(`/duels/${randomUUID()}/pronostics`, "POST", undefined, {
      candidateId: randomUUID(),
    })).status, 401);
  });

  it("ne transforme pas un jeton fourni mais invalide en visite anonyme", async () => {
    assert.equal((await request("/feed", "GET", "Bearer invalid-token")).status, 401);
    assert.equal((await request("/duels", "GET", "Bearer ")).status, 401);
  });
});
