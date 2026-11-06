import "reflect-metadata";
import type { INestApplication } from "@nestjs/common";
import { Test } from "@nestjs/testing";
import assert from "node:assert/strict";
import { randomBytes, randomUUID } from "node:crypto";
import type { AddressInfo } from "node:net";
import { fileURLToPath } from "node:url";
import { SignJWT } from "jose";
import { after, before, describe, it } from "node:test";
import pg from "pg";
import { AppModule, configureApp } from "../app.module.ts";
import type { AppConfig } from "../config.ts";
import { createPool, migrate } from "../db/database.ts";
import { MEDIA_STORAGE, type InMemoryMediaStorage } from "../media/media.storage.ts";

const databaseUrl = process.env.DATABASE_URL_TEST;
const jwtSecret = "arene-profiles-test-secret-0123456789";

describe("profils et abonnements PostgreSQL", { skip: databaseUrl ? false : "DATABASE_URL_TEST absent" }, () => {
  const schema = `profiles_test_${randomBytes(4).toString("hex")}`;
  const admin = new pg.Pool({ connectionString: databaseUrl });
  const db = createPool({ databaseUrl: databaseUrl ?? "", databaseSchema: schema });
  let app: INestApplication;
  let url = "";
  let creatorId = "";
  let creatorToken = "";
  let followerOneId = "";
  let followerOneToken = "";
  let followerTwoId = "";
  let followerTwoToken = "";
  let regieToken = "";
  let storage: InMemoryMediaStorage;

  async function createAccount(pseudo: string, roles = ["membre"]) {
    const user = await db.query<{ id: string }>(
      "insert into users (email, email_verified_at, pseudo) values ($1, now(), $2) returning id",
      [`${pseudo.toLowerCase()}@example.test`, pseudo],
    );
    const id = user.rows[0]!.id;
    const deviceKey = `device-${randomUUID()}`;
    await db.query("insert into devices (user_id, device_key, platform) values ($1, $2, 'web')", [id, deviceKey]);
    for (const role of roles) await db.query("insert into user_roles (user_id, role) values ($1, $2)", [id, role]);
    const token = await new SignJWT({
      deviceId: deviceKey,
      deviceVersion: 0,
    })
      .setProtectedHeader({ alg: "HS256" })
      .setSubject(id)
      .setIssuedAt()
      .setExpirationTime("1h")
      .sign(new TextEncoder().encode(jwtSecret));
    return { id, token };
  }

  async function request(
    path: string,
    method: string,
    token?: string,
    body?: unknown,
    additionalHeaders: Record<string, string> = {},
  ) {
    const headers: Record<string, string> = {};
    if (token) headers.authorization = `Bearer ${token}`;
    if (body !== undefined) headers["content-type"] = "application/json";
    Object.assign(headers, additionalHeaders);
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
    const creator = await createAccount("ProfileCreator");
    const first = await createAccount("FollowerOne");
    const second = await createAccount("FollowerTwo");
    const regie = await createAccount("ProfilesRegie", ["membre", "regie"]);
    creatorId = creator.id;
    creatorToken = creator.token;
    followerOneId = first.id;
    followerOneToken = first.token;
    followerTwoId = second.id;
    followerTwoToken = second.token;
    regieToken = regie.token;
    await db.query("insert into user_roles (user_id, role) values ($1, 'createur_verifie')", [creatorId]);
  });

  after(async () => {
    await app?.close();
    await db.end();
    await admin.query(`drop schema ${schema} cascade`);
    await admin.end();
  });

  it("liste les créateurs vérifiés et actifs pour la régie", async () => {
    assert.equal((await request("/regie/createurs", "GET")).status, 401);
    assert.equal((await request("/regie/createurs", "GET", creatorToken)).status, 403);

    const searched = await createAccount("nova_22", ["membre"]);
    await db.query("insert into user_roles (user_id, role) values ($1, 'createur_verifie')", [searched.id]);

    const found = await request("/regie/createurs?q=nova%5F22", "GET", regieToken);
    assert.equal(found.status, 200);
    const body = await found.json() as { items: Array<{ id: string }> };
    assert.ok(body.items.some((creator) => creator.id === searched.id));
  });

  it("conserve les préférences du compte et permet un échange d’aide avec la régie", async () => {
    const defaults = await request("/profiles/me/preferences", "GET", followerOneToken);
    assert.equal(defaults.status, 200);
    assert.deepEqual(await defaults.json(), {
      privateAccount: false,
      allowDuels: true,
      allowComments: true,
      showSeasonCredits: true,
      dataSaver: false,
    });
    const updated = await request(
      "/profiles/me/preferences",
      "PATCH",
      followerOneToken,
      { privateAccount: true, dataSaver: true },
    );
    assert.equal(updated.status, 200);
    assert.deepEqual(await updated.json(), {
      privateAccount: true,
      allowDuels: true,
      allowComments: true,
      showSeasonCredits: true,
      dataSaver: true,
    });

    const created = await request(
      "/support/messages",
      "POST",
      followerOneToken,
      { subject: "Mon vote", message: "Je ne vois pas mon reçu de vote." },
    );
    assert.equal(created.status, 201);
    assert.deepEqual(await created.json(), {
      accepted: true,
      message: "Merci, on te répond sous 48 h.",
    });
    const inbox = await request("/regie/support/messages", "GET", regieToken);
    assert.equal(inbox.status, 200);
    const items = (await inbox.json()) as Array<{ id: string; authorId: string }>;
    const firstMessage = items.find((item) => item.authorId === followerOneId);
    assert.ok(firstMessage);
    const replied = await request(
      `/regie/support/messages/${firstMessage.id}/reply`,
      "POST",
      regieToken,
      { message: "Nous allons vérifier cela." },
    );
    assert.equal(replied.status, 201);
    const history = await request("/support/messages", "GET", followerOneToken);
    assert.equal(history.status, 200);
    const messages = (await history.json()) as Array<{ body: string; staffReply: boolean }>;
    assert.ok(messages.some((item) => item.body === "Nous allons vérifier cela." && item.staffReply));
  });

  it("réserve la lecture du profil aux utilisateurs connectés et expose les champs du front", async () => {
    const anonymous = await request(`/profiles/${creatorId}`, "GET");
    assert.equal(anonymous.status, 401);

    const response = await request(`/profiles/${creatorId}`, "GET", followerOneToken);
    assert.equal(response.status, 200);
    assert.deepEqual(await response.json(), {
      id: creatorId,
      name: "ProfileCreator",
      createdAt: (await db.query<{ created_at: Date }>("select created_at from users where id = $1", [creatorId])).rows[0]!.created_at.toISOString(),
      category: null,
      presentation: null,
      campName: null,
      campColorId: null,
      verified: true,
      followers: 0,
      following: 0,
      publicationCount: 0,
      duelCount: 0,
      avatarMediaId: null,
      avatarUrl: null,
      coverMediaId: null,
      coverUrl: null,
      isFollowing: false,
      tribe: { name: "Tribu ProfileCreator", memberCount: 0, isMember: false },
    });
  });

  it("modifie les champs du profil et l'identité de camp, avec possibilité d'effacer la présentation", async () => {
    const response = await request(
      "/profiles/me",
      "PATCH",
      creatorToken,
      {
        category: "  Mode  ",
        presentation: "  La mode est une expression de soi.  ",
        campName: "  Les Éclairs  ",
        campColorId: "violet",
      },
    );
    assert.equal(response.status, 200);
    const profile = await response.json() as {
      name: string;
      category: string;
      presentation: string;
      campName: string;
      campColorId: string;
    };
    assert.equal(profile.name, "ProfileCreator");
    assert.equal(profile.category, "Mode");
    assert.equal(profile.presentation, "La mode est une expression de soi.");
    assert.equal(profile.campName, "Les Éclairs");
    assert.equal(profile.campColorId, "violet");

    const invalidColor = await request(
      "/profiles/me",
      "PATCH",
      creatorToken,
      { campColorId: "#FFFFFF" },
    );
    assert.equal(invalidColor.status, 400);

    const clear = await request("/profiles/me", "PATCH", creatorToken, { presentation: null });
    assert.equal(clear.status, 200);
    assert.equal((await clear.json() as { presentation: string | null }).presentation, null);
  });

  it("publie les photos traitées et garde privée une ancienne photo en attente", async () => {
    const readyId = randomUUID();
    const pendingId = randomUUID();
    const otherId = randomUUID();
    await db.query(
      `insert into media_assets
         (id, owner_id, idempotency_key, media_type, declared_content_type, declared_size_bytes,
          variant_keys, status, width, height, delete_after)
       values ($1, $2, $3, 'image', 'image/jpeg', 100, '{"image":"ready-image.jpg"}', 'ready', 640, 640, now() + interval '1 day'),
              ($4, $2, $5, 'image', 'image/jpeg', 100, '{"image":"pending-image.jpg"}', 'pending_moderation', 640, 640, now() + interval '1 day'),
              ($6, $7, $8, 'image', 'image/jpeg', 100, '{"image":"other-image.jpg"}', 'ready', 640, 640, now() + interval '1 day')`,
      [readyId, creatorId, `profile-ready-${readyId}`, pendingId, `profile-pending-${pendingId}`, otherId, followerOneId, `profile-other-${otherId}`],
    );
    const seedFile = fileURLToPath(new URL("../../package.json", import.meta.url));
    await storage.upload("ready-image.jpg", seedFile, "image/jpeg");
    await storage.upload("pending-image.jpg", seedFile, "image/jpeg");

    assert.equal((await request("/profiles/me", "PATCH", creatorToken, { avatarMediaId: readyId })).status, 200);
    const readyProfile = await request(`/profiles/${creatorId}`, "GET", followerOneToken).then((response) => response.json()) as { avatarUrl: string | null };
    assert.ok(readyProfile.avatarUrl);

    assert.equal((await request("/profiles/me", "PATCH", creatorToken, { avatarMediaId: pendingId })).status, 400);
    assert.equal((await request("/profiles/me", "PATCH", creatorToken, { coverMediaId: pendingId })).status, 400);
    await db.query("update profiles set cover_media_id = $2 where user_id = $1", [creatorId, pendingId]);
    const ownerPending = await request("/profiles/me", "GET", creatorToken).then((response) => response.json()) as { coverUrl: string | null };
    const otherPending = await request(`/profiles/${creatorId}`, "GET", followerOneToken).then((response) => response.json()) as { coverUrl: string | null };
    assert.ok(ownerPending.coverUrl);
    assert.equal(otherPending.coverUrl, null);
    assert.equal((await request("/profiles/me", "PATCH", creatorToken, { avatarMediaId: otherId })).status, 400);
  });

  it("crée un abonnement de manière idempotente et retourne les compteurs calculés", async () => {
    const first = await request(`/profiles/${creatorId}/follow`, "POST", followerOneToken);
    assert.equal(first.status, 200);
    const repeated = await request(`/profiles/${creatorId}/follow`, "POST", followerOneToken);
    assert.equal(repeated.status, 200);
    const result = await repeated.json() as { followers: number; isFollowing: boolean };
    assert.equal(result.followers, 1);
    assert.equal(result.isFollowing, true);

    const another = await request(`/profiles/${creatorId}/follow`, "POST", followerTwoToken);
    assert.equal(another.status, 200);
    assert.equal((await another.json() as { followers: number }).followers, 2);
  });

  it("pagine les abonnés de façon stable et refuse l’auto-abonnement", async () => {
    const firstPageResponse = await request(`/profiles/${creatorId}/followers?limit=1`, "GET", creatorToken);
    assert.equal(firstPageResponse.status, 200);
    const firstPage = await firstPageResponse.json() as {
      items: Array<{ id: string; avatarUrl: string | null; followers: number; isFollowing: boolean }>;
      nextCursor: string | null;
    };
    assert.equal(firstPage.items.length, 1);
    assert.equal(typeof firstPage.items[0]?.followers, "number");
    assert.equal(firstPage.items[0]?.isFollowing, false);
    assert.ok(firstPage.nextCursor);
    const nextPageResponse = await request(
      `/profiles/${creatorId}/followers?limit=1&cursor=${encodeURIComponent(firstPage.nextCursor!)}`,
      "GET",
      creatorToken,
    );
    const nextPage = await nextPageResponse.json() as {
      items: Array<{ id: string; avatarUrl: string | null; followers: number; isFollowing: boolean }>;
      nextCursor: string | null;
    };
    assert.equal(nextPage.items.length, 1);
    assert.equal(typeof nextPage.items[0]?.followers, "number");
    assert.equal(nextPage.items[0]?.isFollowing, false);
    assert.notEqual(nextPage.items[0]!.id, firstPage.items[0]!.id);
    assert.equal(nextPage.nextCursor, null);

    const selfFollow = await request(`/profiles/${creatorId}/follow`, "POST", creatorToken);
    assert.equal(selfFollow.status, 409);

    const invalidCursor = await request(`/profiles/${creatorId}/followers?cursor=incorrect`, "GET", creatorToken);
    assert.equal(invalidCursor.status, 400);
  });

  it("retire un abonnement de façon idempotente", async () => {
    const response = await request(`/profiles/${creatorId}/follow`, "DELETE", followerOneToken);
    assert.equal(response.status, 200);
    assert.equal((await response.json() as { followers: number; isFollowing: boolean }).followers, 1);
    const repeated = await request(`/profiles/${creatorId}/follow`, "DELETE", followerOneToken);
    assert.equal(repeated.status, 200);
    assert.equal((await repeated.json() as { followers: number }).followers, 1);
  });

  it("enregistre une adhésion à une tribu de façon idempotente", async () => {
    await request(`/profiles/${creatorId}`, "GET", followerOneToken);
    const joined = await request(
      `/profiles/${creatorId}/tribe-membership`,
      "POST",
      followerOneToken,
    );
    assert.equal(joined.status, 200);
    const result = await joined.json() as {
      creatorId: string;
      memberCount: number;
      isMember: boolean;
    };
    assert.equal(result.creatorId, creatorId);
    assert.equal(result.memberCount, 1);
    assert.equal(result.isMember, true);

    const searchResponse = await request(
      "/search?q=Tribu%20ProfileCreator&type=communities",
      "GET",
      followerOneToken,
    );
    assert.equal(searchResponse.status, 200);
    const searchPage = await searchResponse.json() as {
      items: Array<{
        ownerId: string;
        memberCount: number;
        isMember: boolean;
      }>;
    };
    const searchResult = searchPage.items.find((item) => item.ownerId === creatorId);
    assert.equal(searchResult?.memberCount, 1);
    assert.equal(searchResult?.isMember, true);

    const repeated = await request(
      `/profiles/${creatorId}/tribe-membership`,
      "POST",
      followerOneToken,
    );
    assert.equal(repeated.status, 200);
    assert.equal((await repeated.json() as { memberCount: number }).memberCount, 1);

    const left = await request(
      `/profiles/${creatorId}/tribe-membership`,
      "DELETE",
      followerOneToken,
    );
    assert.equal(left.status, 200);
    const membership = await left.json() as { memberCount: number; isMember: boolean };
    assert.equal(membership.memberCount, 0);
    assert.equal(membership.isMember, false);
  });

  it("traite une demande de créateur une seule fois et retourne une raison de refus", async () => {
    const applicationMediaId = randomUUID();
    const rejectionMediaId = randomUUID();
    await db.query(
      `insert into media_assets
         (id, owner_id, idempotency_key, media_type, declared_content_type,
          declared_size_bytes, variant_keys, status, width, height, delete_after)
       values ($1, $2, $3, 'image', 'image/jpeg', 100, '{"image":"application.jpg"}',
                 'ready', 640, 640, now() + interval '1 day'),
              ($4, $5, $6, 'image', 'image/jpeg', 100, '{"image":"rejection.jpg"}',
                 'ready', 640, 640, now() + interval '1 day')`,
      [
        applicationMediaId,
        followerOneId,
        `application-${applicationMediaId}`,
        rejectionMediaId,
        followerTwoId,
        `application-${rejectionMediaId}`,
      ],
    );
    const seedFile = fileURLToPath(new URL("../../package.json", import.meta.url));
    await storage.upload("application.jpg", seedFile, "image/jpeg");
    await storage.upload("rejection.jpg", seedFile, "image/jpeg");

    const key = `application-${randomUUID()}`;
    const payload = {
      creatorName: "NouveauCreateur",
      category: "Danse",
      mediaId: applicationMediaId,
      rulesAccepted: true,
    };
    const submitted = await request(
      "/profiles/me/creator-application",
      "POST",
      followerOneToken,
      payload,
      { "idempotency-key": key },
    );
    assert.equal(submitted.status, 201);
    const first = await submitted.json() as { id: string; status: string };
    assert.equal(first.status, "pending");
    const replay = await request(
      "/profiles/me/creator-application",
      "POST",
      followerOneToken,
      payload,
      { "idempotency-key": key },
    );
    assert.equal((await replay.json() as { id: string }).id, first.id);
    const duplicate = await request(
      "/profiles/me/creator-application",
      "POST",
      followerOneToken,
      { ...payload, creatorName: "AutrePseudo" },
      { "idempotency-key": `application-${randomUUID()}` },
    );
    assert.equal(duplicate.status, 409);

    const queue = await request("/regie/createurs/demandes", "GET", regieToken);
    assert.equal(queue.status, 200);
    assert.ok((await queue.json() as { items: Array<{ id: string }> }).items.some((item) => item.id === first.id));
    const decisionKey = `decision-${randomUUID()}`;
    const accepted = await request(
      `/regie/createurs/demandes/${first.id}/decision`,
      "POST",
      regieToken,
      { decision: "accept" },
      { "idempotency-key": decisionKey },
    );
    assert.equal(accepted.status, 200);
    const repeatedDecision = await request(
      `/regie/createurs/demandes/${first.id}/decision`,
      "POST",
      regieToken,
      { decision: "accept" },
      { "idempotency-key": decisionKey },
    );
    assert.equal(repeatedDecision.status, 200);
    const creatorProfile = await request("/profiles/me", "GET", followerOneToken).then((response) => response.json()) as {
      verified: boolean;
      tribe: { name: string };
    };
    assert.equal(creatorProfile.verified, true);
    assert.equal(creatorProfile.tribe.name, "Tribu NouveauCreateur");

    const rejected = await request(
      "/profiles/me/creator-application",
      "POST",
      followerTwoToken,
      {
        creatorName: "CreateurRefuse",
        category: "Cuisine",
        mediaId: rejectionMediaId,
        rulesAccepted: true,
      },
      { "idempotency-key": `application-${randomUUID()}` },
    );
    const rejectedApplication = await rejected.json() as { id: string };
    const refusal = await request(
      `/regie/createurs/demandes/${rejectedApplication.id}/decision`,
      "POST",
      regieToken,
      { decision: "reject", reason: "Ta présentation doit être plus claire." },
      { "idempotency-key": `decision-${randomUUID()}` },
    );
    assert.equal(refusal.status, 200);
    const mine = await request("/profiles/me/creator-application", "GET", followerTwoToken).then((response) => response.json()) as {
      status: string;
      application: { reason: string };
    };
    assert.equal(mine.status, "rejected");
    assert.equal(mine.application.reason, "Ta présentation doit être plus claire.");
  });

  it("signale un profil et bloque/débloque un compte avec un nom lisible", async () => {
    const report = await request(
      "/moderation/reports",
      "POST",
      followerTwoToken,
      { targetType: "account", targetId: creatorId, category: "harassment" },
    );
    assert.equal(report.status, 201);
    const blocked = await request(`/moderation/blocks/${creatorId}`, "POST", followerTwoToken);
    assert.equal(blocked.status, 204);
    const hiddenProfile = await request(`/profiles/${creatorId}`, "GET", followerTwoToken);
    assert.equal(hiddenProfile.status, 404);
    const list = await request("/moderation/blocks", "GET", followerTwoToken);
    const blockedItems = await list.json() as Array<{ userId: string; name: string }>;
    assert.ok(blockedItems.some((item) => item.userId === creatorId && item.name === "ProfileCreator"));
    const unblocked = await request(`/moderation/blocks/${creatorId}/unblock`, "POST", followerTwoToken);
    assert.equal(unblocked.status, 204);
  });
});
