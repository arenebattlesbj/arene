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
import { MEDIA_STORAGE, type InMemoryMediaStorage } from "../media/media.storage.ts";
import { PostsRepository } from "./posts.repository.ts";
import { PostsService } from "./posts.service.ts";

const databaseUrl = process.env.DATABASE_URL_TEST;
const jwtSecret = "arene-posts-test-secret-0123456789";

describe("publications et stories PostgreSQL", { skip: databaseUrl ? false : "DATABASE_URL_TEST absent" }, () => {
  const schema = `posts_test_${randomBytes(4).toString("hex")}`;
  const admin = new pg.Pool({ connectionString: databaseUrl });
  const db = createPool({ databaseUrl: databaseUrl ?? "", databaseSchema: schema });
  let app: INestApplication;
  let url = "";
  let ownerId = "";
  let ownerToken = "";
  let followerId = "";
  let followerToken = "";
  let strangerId = "";
  let strangerToken = "";
  let moderatorToken = "";
  let mediaId = "";
  let storage: InMemoryMediaStorage;

  async function createAccount(pseudo: string, role = "membre") {
    const user = await db.query<{ id: string }>(
      "insert into users (email, email_verified_at, pseudo) values ($1, now(), $2) returning id",
      [`${pseudo.toLowerCase()}-${randomUUID()}@example.test`, pseudo],
    );
    const id = user.rows[0]!.id;
    const deviceKey = `device-${randomUUID()}`;
    await db.query("insert into devices (user_id, device_key, platform) values ($1, $2, 'web')", [id, deviceKey]);
    await db.query("insert into user_roles (user_id, role) values ($1, $2)", [id, role]);
    const token = await new SignJWT({ deviceId: deviceKey, deviceVersion: 0 })
      .setProtectedHeader({ alg: "HS256" })
      .setSubject(id)
      .setIssuedAt()
      .setExpirationTime("1h")
      .sign(new TextEncoder().encode(jwtSecret));
    return { id, token };
  }

  async function request(path: string, method: string, token?: string, body?: unknown, key?: string) {
    const headers: Record<string, string> = {};
    if (token) headers.authorization = `Bearer ${token}`;
    if (body !== undefined) headers["content-type"] = "application/json";
    if (key) headers["idempotency-key"] = key;
    return fetch(`${url}${path}`, {
      method,
      headers,
      body: body === undefined ? undefined : JSON.stringify(body),
    });
  }

  async function moderate(kind: string, id: string, approved: boolean, reason?: string) {
    return request(`/posts/moderation/${kind}/${id}`, "POST", moderatorToken, { approved, reason });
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
    const owner = await createAccount("PostOwner", "createur_verifie");
    const follower = await createAccount("PostFollower");
    const stranger = await createAccount("PostStranger");
    const moderator = await createAccount("PostModerator", "regie");
    ownerId = owner.id;
    ownerToken = owner.token;
    followerId = follower.id;
    followerToken = follower.token;
    strangerId = stranger.id;
    strangerToken = stranger.token;
    moderatorToken = moderator.token;
    mediaId = randomUUID();
    const imageKey = `processed/${mediaId}/image`;
    const thumbnailKey = `processed/${mediaId}/thumbnail`;
    await db.query(
      `insert into media_assets
         (id, owner_id, idempotency_key, media_type, declared_content_type, declared_size_bytes,
          source_key, variant_keys, status, width, height, delete_after)
       values ($1, $2, $3, 'image', 'image/jpeg', 123, $4, $5, 'ready', 640, 480, now() + interval '1 day')`,
      [mediaId, ownerId, `media-${randomUUID()}`, imageKey, JSON.stringify({ image: imageKey, thumbnail: thumbnailKey })],
    );
    storage.seed(imageKey, { sizeBytes: 123, contentType: "image/jpeg" });
    storage.seed(thumbnailKey, { sizeBytes: 50, contentType: "image/jpeg" });
    await db.query("insert into follows (follower_id, followed_id) values ($1, $2)", [followerId, ownerId]);
  });

  after(async () => {
    await app?.close();
    await db.end();
    await admin.query(`drop schema ${schema} cascade`);
    await admin.end();
  });

  it("crée, modère, consulte et retire les publications avec interactions idempotentes", async () => {
    const body = { body: "  Crétin, c’est interdit  ", mediaIds: [], visibility: "public" };
    const created = await request("/posts", "POST", ownerToken, body, "post-idempotency-key");
    assert.equal(created.status, 201);
    const post = await created.json() as {
      id: string;
      body: string;
      status: string;
      ownerName: string;
      ownerFollowed: boolean;
      ownerVerified: boolean;
      isMine: boolean;
      kind: string;
    };
    assert.equal(post.body, "Crétin, c’est interdit");
    assert.equal(post.status, "pending_moderation");
    assert.equal(post.ownerName, "PostOwner");
    assert.equal(post.ownerFollowed, false);
    assert.equal(post.ownerVerified, true);
    assert.equal(post.isMine, true);
    assert.equal(post.kind, "normal");
    const immediatePost = await request(
      "/posts",
      "POST",
      ownerToken,
      { body: "Une publication libre", mediaIds: [], visibility: "public" },
      `immediate-post-${randomUUID()}`,
    );
    assert.equal(immediatePost.status, 201);
    const immediatePostBody = await immediatePost.json() as { id: string; status: string };
    assert.equal(immediatePostBody.status, "published");
    assert.equal((await request(`/posts/${immediatePostBody.id}`, "GET", strangerToken)).status, 200);
    const repeated = await request("/posts", "POST", ownerToken, body, "post-idempotency-key");
    assert.equal((await repeated.json() as { id: string }).id, post.id);

    const conflict = await request(
      "/posts",
      "POST",
      ownerToken,
      { ...body, body: "Autre texte" },
      "post-idempotency-key",
    );
    assert.equal(conflict.status, 409);

    const pendingProfileMediaId = randomUUID();
    const pendingProfileImageKey = `processed/${pendingProfileMediaId}/image`;
    await db.query(
      `insert into media_assets
         (id, owner_id, idempotency_key, media_type, declared_content_type,
          declared_size_bytes, variant_keys, status, width, height, delete_after)
       values ($1, $2, $3, 'image', 'image/jpeg', 123, $4, 'ready',
               640, 480, now() + interval '1 day')`,
      [
        pendingProfileMediaId,
        ownerId,
        `profile-media-${pendingProfileMediaId}`,
        JSON.stringify({ image: pendingProfileImageKey }),
      ],
    );
    storage.seed(pendingProfileImageKey, {
      sizeBytes: 123,
      contentType: "image/jpeg",
    });
    const profileMediaUpdate = await request(
      "/profiles/me",
      "PATCH",
      ownerToken,
      {
        avatarMediaId: pendingProfileMediaId,
        coverMediaId: pendingProfileMediaId,
      },
    );
    assert.equal(profileMediaUpdate.status, 200);
    const avatarPost = await request(
      "/posts",
      "POST",
      ownerToken,
      {
        body: "Crétin, c’est interdit",
        mediaIds: [pendingProfileMediaId],
        visibility: "public",
        kind: "avatar_update",
      },
      "avatar-update-idempotency-key",
    );
    assert.equal(avatarPost.status, 201);
    const avatarPostBody = await avatarPost.json() as {
      id: string;
      kind: string;
      status: string;
      media: Array<{ mediaId: string; variants: Record<string, string> }>;
    };
    assert.equal(avatarPostBody.kind, "avatar_update");
    assert.equal(avatarPostBody.status, "pending_moderation");
    assert.equal(avatarPostBody.media[0]?.mediaId, pendingProfileMediaId);
    assert.ok(avatarPostBody.media[0]?.variants.image);
    const repeatedAvatarPost = await request(
      "/posts",
      "POST",
      ownerToken,
      {
        body: "Crétin, c’est interdit",
        mediaIds: [pendingProfileMediaId],
        visibility: "public",
        kind: "avatar_update",
      },
      "avatar-update-idempotency-key",
    );
    assert.equal((await repeatedAvatarPost.json() as { id: string }).id, avatarPostBody.id);
    const changedKindConflict = await request(
      "/posts",
      "POST",
      ownerToken,
      {
        body: "Crétin, c’est interdit",
        mediaIds: [pendingProfileMediaId],
        visibility: "public",
        kind: "cover_update",
      },
      "avatar-update-idempotency-key",
    );
    assert.equal(changedKindConflict.status, 409);
    assert.equal(
      (await request("/posts", "POST", ownerToken, {
        body: "Type invalide",
        mediaIds: [],
        visibility: "public",
        kind: "unknown",
      }, `invalid-kind-${randomUUID()}`)).status,
      400,
    );
    assert.equal(
      (await request("/posts", "POST", ownerToken, {
        body: "Photo de profil non liée",
        mediaIds: [],
        visibility: "public",
        kind: "avatar_update",
      }, `unlinked-avatar-${randomUUID()}`)).status,
      400,
    );
    assert.equal(
      (
        await moderate("posts", avatarPostBody.id, true)
      ).status,
      200,
    );
    assert.equal((await request(`/posts/${post.id}`, "GET", strangerToken)).status, 404);
    assert.equal((await request(`/posts/${post.id}`, "GET")).status, 401);

    const queue = await request("/posts/moderation/posts", "GET", moderatorToken);
    assert.equal(queue.status, 200);
    assert.ok((await queue.json() as { items: Array<{ id: string }> }).items.some((item) => item.id === post.id));
    assert.equal((await moderate("posts", post.id, true)).status, 200);
    const moderatedState = await db.query<{ status: string; moderation_hidden: boolean }>(
      "select status, moderation_hidden from posts where id = $1",
      [post.id],
    );
    assert.equal(moderatedState.rows[0]?.status, "published");
    assert.equal(moderatedState.rows[0]?.moderation_hidden, false);
    const storedPost = await app.get(PostsRepository).post(post.id, strangerId);
    assert.ok(storedPost);
    assert.equal(storedPost!.status, "published");
    assert.equal((await app.get(PostsService).getPost(strangerId, post.id))?.id, post.id);
    const strangerPostResponse = await request(`/posts/${post.id}`, "GET", strangerToken);
    assert.equal(strangerPostResponse.status, 200);
    const strangerPost = await strangerPostResponse.json() as {
      ownerName: string;
      ownerFollowed: boolean;
      ownerVerified: boolean;
      isMine: boolean;
    };
    assert.equal(strangerPost.ownerName, "PostOwner");
    assert.equal(strangerPost.ownerFollowed, false);
    assert.equal(strangerPost.ownerVerified, true);
    assert.equal(strangerPost.isMine, false);
    const followerPost = await request(`/posts/${post.id}`, "GET", followerToken).then((response) => response.json()) as { ownerFollowed: boolean };
    assert.equal(followerPost.ownerFollowed, true);

    const like = await request(`/posts/${post.id}/like`, "POST", strangerToken);
    assert.equal(like.status, 200);
    assert.deepEqual(await like.json(), { postId: post.id, liked: true, likeCount: 1 });
    await request(`/posts/${post.id}/like`, "POST", strangerToken);
    assert.equal((await request(`/posts/${post.id}`, "GET", strangerToken).then((response) => response.json()) as { likeCount: number }).likeCount, 1);
    await request(`/posts/${post.id}/like`, "DELETE", strangerToken);

    assert.equal((await request(`/posts/${post.id}/save`, "POST", strangerToken)).status, 200);
    assert.equal((await request("/posts/saved", "GET", strangerToken).then((response) => response.json()) as { items: unknown[] }).items.length, 1);
    await request(`/posts/${post.id}/save`, "DELETE", strangerToken);

    const comment = await request(
      `/posts/${post.id}/comments`,
      "POST",
      strangerToken,
      { body: "Commentaire publié immédiatement" },
      "comment-idempotency-key",
    );
    assert.equal(comment.status, 201);
    const createdComment = await comment.json() as {
      id: string;
      status: string;
      body: string;
      authorName: string;
      isMine: boolean;
    };
    assert.equal(createdComment.status, "published");
    assert.equal(createdComment.body, "Commentaire publié immédiatement");
    assert.equal(createdComment.authorName, "PostStranger");
    assert.equal(createdComment.isMine, true);
    const comments = await request(`/posts/${post.id}/comments`, "GET", strangerToken);
    const strangerComments = await comments.json() as {
      items: Array<{ body: string; authorName: string; isMine: boolean; status: string }>;
    };
    assert.equal(strangerComments.items[0]?.body, "Commentaire publié immédiatement");
    assert.equal(strangerComments.items[0]?.authorName, "PostStranger");
    assert.equal(strangerComments.items[0]?.isMine, true);
    assert.equal(strangerComments.items[0]?.status, "published");
    const countAfterPublish = await request(`/posts/${post.id}`, "GET", ownerToken).then((response) => response.json()) as { commentCount: number };
    assert.equal(countAfterPublish.commentCount, 1);
    const ownerComments = await request(`/posts/${post.id}/comments`, "GET", ownerToken).then((response) => response.json()) as {
      items: Array<{ authorName: string; isMine: boolean; status: string }>;
    };
    assert.equal(ownerComments.items[0]?.authorName, "PostStranger");
    assert.equal(ownerComments.items[0]?.isMine, false);
    assert.equal(ownerComments.items[0]?.status, "published");
    const withdrawalState = await db.query<{ owner_id: string; user_id: string; status: string }>(
      `select p.owner_id, c.user_id, c.status
       from post_comments c join posts p on p.id = c.post_id
       where c.id = $1`,
      [createdComment.id],
    );
    assert.equal(withdrawalState.rows[0]?.owner_id, ownerId);
    assert.equal(withdrawalState.rows[0]?.user_id, strangerId);
    assert.equal(withdrawalState.rows[0]?.status, "published");
    assert.equal((await request(`/posts/comments/${createdComment.id}`, "DELETE", followerToken)).status, 404);
    assert.equal((await request(`/posts/comments/${createdComment.id}`, "DELETE", ownerToken)).status, 200);
    const countAfterOwnerDeletion = await request(`/posts/${post.id}`, "GET", ownerToken).then((response) => response.json()) as { commentCount: number };
    assert.equal(countAfterOwnerDeletion.commentCount, 0);

    const filteredComment = await request(
      `/posts/${post.id}/comments`,
      "POST",
      strangerToken,
      { body: "Crétin, retourne dans ton pays !" },
      "filtered-comment-idempotency-key",
    );
    assert.equal(filteredComment.status, 201);
    const pendingComment = await filteredComment.json() as { id: string; status: string; isMine: boolean };
    assert.equal(pendingComment.status, "pending_moderation");
    assert.equal(pendingComment.isMine, true);
    const authorPending = await request(`/posts/${post.id}/comments`, "GET", strangerToken).then((response) => response.json()) as {
      items: Array<{ id: string; status: string; isMine: boolean }>;
    };
    assert.deepEqual(authorPending.items.map((item) => [item.id, item.status, item.isMine]), [
      [pendingComment.id, "pending_moderation", true],
    ]);
    const ownerPending = await request(`/posts/${post.id}/comments`, "GET", ownerToken).then((response) => response.json()) as { items: unknown[] };
    const followerPending = await request(`/posts/${post.id}/comments`, "GET", followerToken).then((response) => response.json()) as { items: unknown[] };
    assert.equal(ownerPending.items.length, 0);
    assert.equal(followerPending.items.length, 0);
    const countAfterFilter = await request(`/posts/${post.id}`, "GET", ownerToken).then((response) => response.json()) as { commentCount: number };
    assert.equal(countAfterFilter.commentCount, 0);
    assert.equal((await request(`/posts/comments/${pendingComment.id}`, "DELETE", strangerToken)).status, 200);
    assert.equal((await request(`/posts/${post.id}`, "GET", strangerToken)).status, 200);

    assert.equal((await request(`/posts/${post.id}`, "DELETE", ownerToken)).status, 200);
    assert.equal((await request(`/posts/${post.id}`, "GET", strangerToken)).status, 404);
    assert.equal((await request(`/posts/${post.id}/comments`, "DELETE", strangerToken)).status, 404);
  });

  it("masque automatiquement un contenu après trois signalements distincts", async () => {
    const response = await request(
      "/posts",
      "POST",
      ownerToken,
      { body: "Un contenu publié", mediaIds: [], visibility: "public" },
      `auto-hide-${randomUUID()}`,
    );
    assert.equal(response.status, 201);
    const post = await response.json() as { id: string };
    const report = (token: string) =>
      request("/moderation/reports", "POST", token, {
        targetType: "post",
        targetId: post.id,
        category: "spam_scam",
      });

    assert.equal((await report(ownerToken)).status, 201);
    assert.equal((await report(ownerToken)).status, 201);
    assert.equal((await request(`/posts/${post.id}`, "GET", strangerToken)).status, 200);
    assert.equal((await report(followerToken)).status, 201);
    assert.equal((await request(`/posts/${post.id}`, "GET", strangerToken)).status, 200);
    assert.equal((await report(strangerToken)).status, 201);
    assert.equal((await request(`/posts/${post.id}`, "GET", strangerToken)).status, 404);
    const hidden = await db.query<{ moderation_hidden: boolean }>(
      "select moderation_hidden from posts where id = $1",
      [post.id],
    );
    assert.equal(hidden.rows[0]?.moderation_hidden, true);
  });

  it("notifie la décision de modération des publications filtrées", async () => {
    const approvedPostResponse = await request("/posts", "POST", ownerToken, { body: "Crétin, publication filtrée", mediaIds: [], visibility: "public" }, `approved-post-${randomUUID()}`);
    assert.equal(approvedPostResponse.status, 201);
    const approvedPost = await approvedPostResponse.json() as { id: string };
    assert.equal((await moderate("posts", approvedPost.id, true)).status, 200);

    const rejectedPostResponse = await request("/posts", "POST", ownerToken, { body: "Crétin, publication refusée", mediaIds: [], visibility: "public" }, `rejected-post-${randomUUID()}`);
    const rejectedPost = await rejectedPostResponse.json() as { id: string };
    assert.equal((await moderate("posts", rejectedPost.id, false, "Texte non conforme")).status, 200);

    const notifications = await db.query<{ title: string; body: string }>(
      "select title, body from notifications where recipient_id = $1 order by created_at",
      [ownerId],
    );
    assert.ok(notifications.rows.some((item) => item.title === "Publication approuvée" && item.body === "Ta publication est en ligne."));
    assert.ok(notifications.rows.some((item) => item.title === "Publication refusée" && item.body.includes("Texte non conforme")));
  });

  it("applique les règles des réponses, cœurs, épinglage et notifications", async () => {
    const postResponse = await request("/posts", "POST", ownerToken, { body: "Publication des commentaires vivants", mediaIds: [], visibility: "public" }, `live-comments-post-${randomUUID()}`);
    const post = await postResponse.json() as { id: string };

    const originResponse = await request(`/posts/${post.id}/comments`, "POST", strangerToken, { body: "Commentaire d’origine" }, `origin-${randomUUID()}`);
    const origin = await originResponse.json() as { id: string };
    const firstReplyResponse = await request(`/posts/${post.id}/comments`, "POST", followerToken, { body: "Réponse simple", parentId: origin.id }, `reply-one-${randomUUID()}`);
    const firstReply = await firstReplyResponse.json() as { id: string; body: string };
    assert.equal(firstReply.body.startsWith("@PostStranger "), true);

    const secondReplyResponse = await request(`/posts/${post.id}/comments`, "POST", ownerToken, { body: "Réponse à une réponse", parentId: firstReply.id }, `reply-two-${randomUUID()}`);
    const secondReply = await secondReplyResponse.json() as { id: string; body: string };
    assert.equal(secondReply.body.startsWith("@PostFollower "), true);

    const replies = await request(`/posts/comments/${origin.id}/replies`, "GET", strangerToken).then((response) => response.json()) as { items: Array<{ id: string }> };
    assert.equal(replies.items.length, 2);

    const filteredReply = await request(`/posts/${post.id}/comments`, "POST", followerToken, { body: "Crétin, c’est interdit", parentId: origin.id }, `filtered-reply-${randomUUID()}`);
    assert.equal(filteredReply.status, 201);
    assert.equal((await filteredReply.json() as { status: string }).status, "pending_moderation");

    assert.equal((await request(`/posts/comments/${origin.id}/like`, "POST", followerToken)).status, 200);
    assert.equal((await request(`/posts/comments/${origin.id}/like`, "POST", followerToken)).status, 200);
    assert.equal((await request(`/posts/comments/${origin.id}/like`, "POST", ownerToken)).status, 200);
    const comments = await request(`/posts/${post.id}/comments`, "GET", followerToken).then((response) => response.json()) as { items: Array<{ id: string; likeCount: number; likedByMe: boolean; likedByPostAuthor: boolean }> };
    const originView = comments.items.find((item) => item.id === origin.id)!;
    assert.equal(originView.likeCount, 2);
    assert.equal(originView.likedByMe, true);
    assert.equal(originView.likedByPostAuthor, true);

    assert.equal((await request(`/posts/comments/${origin.id}/pin`, "POST", ownerToken)).status, 200);
    assert.equal((await request(`/posts/comments/${firstReply.id}/pin`, "POST", ownerToken)).status, 200);
    assert.equal((await request(`/posts/comments/${firstReply.id}/pin`, "POST", strangerToken)).status, 404);
    const pinnedCount = await db.query<{ count: number }>("select count(*)::int as count from post_comments where post_id = $1 and pinned_at is not null", [post.id]);
    assert.equal(pinnedCount.rows[0]?.count, 1);

    const notifications = await db.query<{ title: string }>(
      "select title from notifications where recipient_id in ($1, $2, $3)",
      [ownerId, followerId, strangerId],
    );
    assert.ok(notifications.rows.some((item) => item.title === "Ton commentaire a été aimé"));
    assert.ok(notifications.rows.some((item) => item.title === "Nouveau commentaire" || item.title === "Réponse à ton commentaire"));

    await db.query("delete from notifications where event_key like 'comment-like:%'");
    assert.equal((await request(`/posts/comments/${origin.id}/like`, "POST", strangerToken)).status, 200);
    const selfLikeNotifications = await db.query<{ count: number }>(
      "select count(*)::int as count from notifications where source_user_id = $1 and event_key like $2",
      [strangerId, `comment-like:${origin.id}:%`],
    );
    assert.equal(selfLikeNotifications.rows[0]?.count, 0);
  });

  it("protège les publications réservées aux abonnés et refuse les médias non possédés ou non approuvés", async () => {
    const privatePost = await request(
      "/posts",
      "POST",
      ownerToken,
      { body: null, mediaIds: [mediaId], visibility: "followers" },
      "private-post-key",
    );
    assert.equal(privatePost.status, 201);
    const post = await privatePost.json() as { id: string; status: string };
    assert.equal(post.status, "published");

    assert.equal((await request(`/posts/${post.id}`, "GET", followerToken)).status, 200);
    assert.equal((await request(`/posts/${post.id}`, "GET", strangerToken)).status, 404);
    const media = await db.query<{ id: string }>("select id from media_assets where id = $1", [mediaId]);
    assert.equal(media.rows[0]?.id, mediaId);
    const otherOwnerMedia = randomUUID();
    await db.query(
      `insert into media_assets
         (id, owner_id, idempotency_key, media_type, declared_content_type, declared_size_bytes,
          variant_keys, status, width, height, delete_after)
       values ($1, $2, $3, 'image', 'image/jpeg', 100, '{"image":"x"}', 'ready', 1, 1, now() + interval '1 day')`,
      [otherOwnerMedia, strangerId, `media-${otherOwnerMedia}`],
    );
    const invalid = await request(
      "/posts",
      "POST",
      ownerToken,
      { body: null, mediaIds: [otherOwnerMedia], visibility: "public" },
      "invalid-media-key",
    );
    assert.equal(invalid.status, 400);
    const unapproved = randomUUID();
    await db.query(
      `insert into media_assets
         (id, owner_id, idempotency_key, media_type, declared_content_type, declared_size_bytes,
          variant_keys, status, width, height, delete_after)
       values ($1, $2, $3, 'image', 'image/jpeg', 100, '{"preview":"x"}', 'pending_moderation', 1, 1, now() + interval '1 day')`,
      [unapproved, ownerId, `media-${unapproved}`],
    );
    const pending = await request(
      "/posts",
      "POST",
      ownerToken,
      { body: null, mediaIds: [unapproved], visibility: "public" },
      "pending-media-key",
    );
    assert.equal(pending.status, 400);
  });

  it("compte uniquement les nouveautés visibles et exclut les comptes bloqués et ses propres publications", async () => {
    await db.query("delete from posts where true");
    const baseline = new Date(Date.now() - 1000).toISOString();
    await db.query(
      `insert into posts (id, owner_id, idempotency_key, body, visibility, status, published_at, created_at)
       values ($1, $2, $3, 'Publique suivie', 'public', 'published', now(), now()),
              ($4, $2, $5, 'Réservée aux abonnés', 'followers', 'published', now(), now()),
              ($6, $7, $8, 'Publique étrangère', 'public', 'published', now(), now()),
              ($9, $10, $11, 'Publication propre', 'public', 'published', now(), now())`,
      [randomUUID(), ownerId, `count-public-${randomUUID()}`, randomUUID(), `count-followers-${randomUUID()}`,
       randomUUID(), strangerId, `count-stranger-${randomUUID()}`, randomUUID(), followerId, `count-own-${randomUUID()}`],
    );

    assert.equal((await request("/posts/nouveautes?apres=", "GET", followerToken)).status, 400);
    assert.equal((await request("/posts/nouveautes?apres=pas-une-date", "GET", followerToken)).status, 400);
    assert.equal((await request(`/posts/nouveautes?apres=${encodeURIComponent(baseline)}`, "GET")).status, 401);

    await db.query("insert into blocks (blocker_id, blocked_id) values ($1, $2)", [followerId, strangerId]);
    assert.equal(await app.get(PostsRepository).countNewPosts(
      followerId,
      [ownerId],
      [],
      new Date(baseline),
    ), 3);
    assert.equal(await app.get(PostsRepository).countNewPosts(
      followerId,
      [ownerId],
      [strangerId],
      new Date(baseline),
    ), 2);
    const blocked = await request(`/posts/nouveautes?apres=${encodeURIComponent(baseline)}`, "GET", followerToken);
    assert.equal(blocked.status, 200);
    assert.deepEqual(await blocked.json(), { count: 2 });

    await db.query("delete from blocks where blocker_id = $1 and blocked_id = $2", [followerId, strangerId]);
    const visible = await request(`/posts/nouveautes?apres=${encodeURIComponent(baseline)}`, "GET", followerToken);
    assert.equal(visible.status, 200);
    assert.deepEqual(await visible.json(), { count: 3 });
  });

  it("publie les stories après traitement automatique, applique l’audience, les vues, les réactions et l’expiration", async () => {
    const created = await request(
      "/stories",
      "POST",
      ownerToken,
      { mediaIds: [mediaId], visibility: "followers" },
      "story-idempotency-key",
    );
    assert.equal(created.status, 201);
    const story = await created.json() as { id: string; status: string; expiresAt: string; ownerName: string; isMine: boolean };
    assert.equal(story.status, "published");
    assert.equal(new Date(story.expiresAt).getTime() - Date.now() <= 24 * 60 * 60 * 1000, true);
    assert.equal(story.ownerName, "PostOwner");
    assert.equal(story.isMine, true);
    assert.equal((await request(`/stories/${story.id}`, "GET", followerToken)).status, 200);
    const publishedStory = await request(`/stories/${story.id}`, "GET", followerToken).then((response) => response.json()) as { ownerName: string; isMine: boolean };
    const followedStories = await request("/stories?followingOnly=true", "GET", followerToken)
      .then((response) => response.json()) as { items: Array<{ id: string }> };
    assert.ok(followedStories.items.some((item) => item.id === story.id));
    assert.equal((await request("/stories?followingOnly=maybe", "GET", followerToken)).status, 400);
    assert.equal((await request(`/stories/${story.id}`, "GET", followerToken)).status, 200);
    assert.equal(publishedStory.ownerName, "PostOwner");
    assert.equal(publishedStory.isMine, false);
    assert.equal((await request(`/stories/${story.id}`, "GET", strangerToken)).status, 404);
    assert.equal((await request(`/stories/${story.id}/view`, "POST", followerToken)).status, 200);
    const storyResponse = await request(`/stories/${story.id}`, "GET", followerToken);
    assert.equal((await storyResponse.json() as { viewed: boolean }).viewed, true);
    assert.equal((await request(`/stories/${story.id}/reactions`, "POST", followerToken, { reaction: "👏" })).status, 200);
    assert.equal((await request(`/stories/${story.id}/reactions`, "POST", followerToken, { reaction: "message" })).status, 400);

    await db.query("update stories set expires_at = now() - interval '1 second' where id = $1", [story.id]);
    assert.equal((await request(`/stories/${story.id}`, "GET", followerToken)).status, 404);
    assert.equal((await request(`/stories/${story.id}/view`, "POST", followerToken)).status, 404);
  });
});
