import "reflect-metadata";
import type { ArenaEvent, OfficialEvent } from "@arene/contracts";
import { NotFoundException, type INestApplication } from "@nestjs/common";
import { Test } from "@nestjs/testing";
import assert from "node:assert/strict";
import { randomBytes, randomUUID } from "node:crypto";
import { SignJWT } from "jose";
import type { AddressInfo } from "node:net";
import { after, before, describe, it } from "node:test";
import pg from "pg";
import { io, type Socket } from "socket.io-client";
import { AppModule, configureApp } from "../app.module.ts";
import { CLOCK } from "../clock.ts";
import { CONFIG } from "../config.ts";
import type { AppConfig } from "../config.ts";
import { createPool, migrate } from "../db/database.ts";
import { BattlesService } from "./battles.service.ts";
import { DuelsRepository } from "../duels/duels.repository.ts";
import { DuelsService } from "../duels/duels.service.ts";
import { GloryService } from "../glory/glory.service.ts";
import { MediaRepository } from "../media/media.repository.ts";
import { InMemoryMediaStorage, MEDIA_STORAGE } from "../media/media.storage.ts";
import { SeasonsService } from "../seasons/seasons.service.ts";
import { VerdictRepository } from "../verdict/verdict.repository.ts";
import { VerdictService } from "../verdict/verdict.service.ts";
import { NotificationsService } from "../notifications/push-sender.ts";
import { decryptVerdict, encryptVerdict } from "../verdict/verdict.ts";
import * as rules from "./rules.ts";

// Bout en bout contre un vrai PostgreSQL, dans un schéma jetable. Exemple :
// DATABASE_URL_TEST=postgres://arene:arene@localhost:5435/arene pnpm --filter @arene/api test
const databaseUrl = process.env.DATABASE_URL_TEST;
let TOKEN = "";
let REGIE_USER_ID = "";
const DAY = 24 * 3600 * 1000;
const JWT_SECRET_FOR_TESTS = "arene-test-secret-0123456789abcdef";

describe("serveur temps réel et PostgreSQL", { skip: databaseUrl ? false : "DATABASE_URL_TEST absent" }, () => {
  const schema = `test_${randomBytes(4).toString("hex")}`;
  const admin = new pg.Pool({ connectionString: databaseUrl });
  const db = createPool({ databaseUrl: databaseUrl ?? "", databaseSchema: schema });
  let clock = Date.parse("2026-11-01T18:00:00Z");
  let app: INestApplication;
  let service: BattlesService;
  let verdictService: VerdictService;
  let url = "";
  const sockets: Socket[] = [];

  before(async () => {
    await admin.query(`create schema ${schema}`);
    await migrate(db);
    const regieUser = await db.query<{ id: string }>(
      "insert into users (email, email_verified_at, pseudo) values ('regie@example.test', now(), 'RegieE2e') returning id",
    );
    const regieUserId = regieUser.rows[0]!.id;
    REGIE_USER_ID = regieUserId;
    await db.query("insert into user_roles (user_id, role) values ($1, 'regie')", [regieUserId]);
    await db.query("insert into devices (user_id, device_key, platform) values ($1, 'regie-device', 'web')", [regieUserId]);
    TOKEN = await new SignJWT({
      roles: ["regie"],
      accountVerified: true,
      accountCreatedAt: new Date(clock - 10 * DAY).toISOString(),
      deviceId: "regie-device",
      deviceVersion: 0,
    })
      .setProtectedHeader({ alg: "HS256" })
      .setSubject(regieUserId)
      .setIssuedAt()
      .setExpirationTime("1h")
      .sign(new TextEncoder().encode(JWT_SECRET_FOR_TESTS));
    const config: AppConfig = {
      port: 0,
      databaseUrl: databaseUrl ?? "",
      databaseSchema: schema,
      redisUrl: "redis://localhost:6379",
      regieToken: "regie-test",
      devIdentity: true,
      tickMs: 0,
      nodeEnv: "test",
      jwtSecret: JWT_SECRET_FOR_TESTS,
      googleClientIds: [],
      facebookAppId: "",
      facebookAppSecret: "",
    };
    const moduleRef = await Test.createTestingModule({ imports: [AppModule.register(config, { now: () => new Date(clock) })] }).compile();
    app = moduleRef.createNestApplication({ logger: false });
    configureApp(app);
    await app.listen(0);
    url = `http://localhost:${(app.getHttpServer().address() as AddressInfo).port}`;
    service = app.get(BattlesService);
    verdictService = app.get(VerdictService);
  });

  after(async () => {
    for (const socket of sockets) socket.disconnect();
    await app?.close();
    await db.end();
    await admin.query(`drop schema ${schema} cascade`);
    await admin.end();
  });

  function regie(path: string, body?: unknown, token: string | null = TOKEN): Promise<Response> {
    const headers: Record<string, string> = { "content-type": "application/json" };
    if (token) headers.authorization = `Bearer ${token}`;
    return fetch(url + path, { method: "POST", headers, body: JSON.stringify(body ?? {}) });
  }

  function regieGet(path: string, token: string | null = TOKEN): Promise<Response> {
    const headers: Record<string, string> = {};
    if (token) headers.authorization = `Bearer ${token}`;
    return fetch(url + path, { headers });
  }

  async function ok(response: Promise<Response>): Promise<Response> {
    const res = await response;
    assert.ok(res.ok, `${res.status} ${await res.clone().text()}`);
    return res;
  }

  /** Un spectateur, avec un compte créé il y a 10 jours. */
  async function phone(userId: string, deviceId: string): Promise<{ socket: Socket; received: ArenaEvent[] }> {
    const socket = io(url, { auth: { userId, deviceId, accountCreatedAt: new Date(clock - 10 * DAY).toISOString() }, transports: ["websocket"] });
    sockets.push(socket);
    const received: ArenaEvent[] = [];
    socket.on("event", (event: ArenaEvent) => received.push(event));
    await new Promise<void>((resolve, reject) => socket.once("connect", resolve).once("connect_error", reject));
    return { socket, received };
  }

  const send = (socket: Socket, name: string, payload: unknown) => socket.timeout(2000).emitWithAck(name, payload);

  async function waitFor(condition: () => boolean): Promise<void> {
    for (let i = 0; i < 100 && !condition(); i++) await new Promise((r) => setTimeout(r, 20));
    assert.ok(condition(), "délai dépassé");
  }

  it("diffuse les réactions prédéfinies et l'audience sans séquence ni donnée de vote", async () => {
    const id = await newBattle();
    const p1 = await phone("reaction-user-1", "reaction-device-1");
    const p2 = await phone("reaction-user-2", "reaction-device-2");
    const p3 = await phone("reaction-user-3", "reaction-device-3");
    const guest = io(url, { transports: ["websocket"] });
    sockets.push(guest);
    await new Promise<void>((resolve, reject) => guest.once("connect", resolve).once("connect_error", reject));
    for (const socket of [p1.socket, p3.socket, guest]) {
      assert.deepEqual(await send(socket, "battle:join", { battleId: id, lastSeq: 0 }), { ok: true, events: [] });
    }

    assert.deepEqual(await send(guest, "battle:reaction", { battleId: id, reaction: "FIRE" }), {
      ok: false,
      reason: "NOT_AUTHENTICATED",
    });
    assert.deepEqual(await send(p2.socket, "battle:reaction", { battleId: id, reaction: "FIRE" }), {
      ok: false,
      reason: "NOT_JOINED",
    });
    assert.deepEqual(await send(p2.socket, "battle:join", { battleId: id, lastSeq: 0 }), { ok: true, events: [] });
    assert.deepEqual(await send(p1.socket, "battle:reaction", { battleId: id, reaction: "FREE_TEXT" }), {
      ok: false,
      reason: "BAD_REQUEST",
    });
    assert.equal(p2.received.some((event) => event.type === "REACTION"), false);

    await ok(regie(`/battles/${id}/preparation`));
    await ok(regie(`/battles/${id}/start`));
    await waitFor(() => p1.received.some(
      (event) => event.type === "AUDIENCE_COUNT" && event.viewers === 4 && event.supportersA === 0 && event.supportersB === 0,
    ));
    const audience = p1.received.find((event) => event.type === "AUDIENCE_COUNT");
    assert.ok(audience?.type === "AUDIENCE_COUNT");
    assert.deepEqual(Object.keys(audience).sort(), ["at", "battleId", "supportersA", "supportersB", "type", "viewers"]);

    assert.deepEqual(await send(p1.socket, "battle:reaction", { battleId: id, reaction: "HEART_EYES" }), { ok: true });
    await waitFor(() => p2.received.some((event) => event.type === "REACTION" && event.reaction === "HEART_EYES"));
    const reaction = p2.received.find((event) => event.type === "REACTION");
    assert.ok(reaction?.type === "REACTION");
    assert.deepEqual(Object.keys(reaction).sort(), ["at", "battleId", "reaction", "type"]);
    assert.deepEqual(service.audienceSupporterCounts(id), { A: 0, B: 0 });

    const rateLimited = await Promise.all(
      Array.from({ length: 11 }, () => send(p3.socket, "battle:reaction", { battleId: id, reaction: "CLAP" })),
    );
    assert.deepEqual(rateLimited, [
      ...Array.from({ length: 10 }, () => ({ ok: true })),
      { ok: false, reason: "RATE_LIMITED" },
    ]);

    p1.socket.emit("battle:drum", { battleId: id, side: "A" });
    await waitFor(() => p1.received.some(
      (event) => event.type === "AUDIENCE_COUNT" && event.supportersA === 1,
    ));
    p1.socket.emit("battle:drum", { battleId: id, side: "A" });
    await waitFor(() => p1.received.filter(
      (event) => event.type === "AUDIENCE_COUNT" && event.supportersA === 1,
    ).length >= 2);

    p2.socket.disconnect();
    await waitFor(() => p1.received.some(
      (event) => event.type === "AUDIENCE_COUNT" && event.viewers === 3 && event.supportersA === 1,
    ));
    assert.deepEqual(await send(p1.socket, "battle:leave", { battleId: id }), { ok: true });
    await waitFor(() => p3.received.some(
      (event) => event.type === "AUDIENCE_COUNT" && event.viewers === 2 && event.supportersA === 1,
    ));
  });

  async function newBattle(): Promise<string> {
    const res = await ok(regie("/battles", { creatorA: "crea-a", creatorB: "crea-b", specialEvent: true, jurors: ["j1", "j2"], finalTierMinSupporters: 3 }));
    return ((await res.json()) as { id: string }).id;
  }

  it("annonce les directs programmés, enregistre les rappels et notifie au lancement", async () => {
    const startingClock = clock;
    const now = Date.now();
    clock = now;
    try {
      async function createCreator(email: string, pseudo: string, campName: string) {
        const inserted = await db.query<{ id: string }>(
          "insert into users (email, email_verified_at, pseudo) values ($1, now(), $2) returning id",
          [email, pseudo],
        );
        const id = inserted.rows[0]!.id;
        await db.query("insert into user_roles (user_id, role) values ($1, 'createur_verifie')", [id]);
        await db.query(
          "insert into profiles (user_id, camp_name, camp_color_id) values ($1, $2, 'lagoon')",
          [id, campName],
        );
        await db.query("insert into creator_tribes (creator_id, name) values ($1, $2)", [id, `Tribu ${pseudo}`]);
        return id;
      }

      const creatorAId = await createCreator("orion-rappel-live@example.test", "Orion-Rappel", "Les Lions");
      const creatorBId = await createCreator("nova-rappel-live@example.test", "Nova-Rappel", "Les Étoiles");
      const viewer = await db.query<{ id: string }>(
        "insert into users (email, email_verified_at, pseudo) values ('rappel-live@example.test', now(), 'Afiavi') returning id",
      );
      const viewerId = viewer.rows[0]!.id;
      const deviceId = randomUUID();
      await db.query(
        "insert into devices (user_id, device_key, platform) values ($1, $2, 'android')",
        [viewerId, deviceId],
      );
      await db.query(
        "insert into follows (follower_id, followed_id) values ($1, $2)",
        [viewerId, creatorAId],
      );
      await db.query(
        "insert into creator_tribe_members (creator_id, user_id) values ($1, $2), ($3, $2)",
        [creatorAId, viewerId, creatorBId],
      );
      const scheduledAt = new Date(now + 30 * 60 * 1000);
      const id = await service.create({
        creators: { A: creatorAId, B: creatorBId },
        jurors: [],
        specialEvent: false,
        finalTierMinSupporters: 3,
        scheduledAt,
      });

      const upcoming = await ok(regieGet("/battles/upcoming", null));
      const listed = (await upcoming.json()) as Array<{
        id: string;
        campA: { creatorName: string; campName: string };
        campB: { creatorName: string; campName: string };
        reminded: boolean;
      }>;
      assert.deepEqual(
        listed.find((battle) => battle.id === id),
        {
          id,
          status: "SCHEDULED",
          startedAt: null,
          scheduledAt: scheduledAt.toISOString(),
          campA: { creatorId: creatorAId, creatorName: "Orion-Rappel", avatarUrl: null, campName: "Les Lions", campColorId: "lagoon" },
          campB: { creatorId: creatorBId, creatorName: "Nova-Rappel", avatarUrl: null, campName: "Les Étoiles", campColorId: "lagoon" },
          specialEvent: false,
          viewers: 0,
          reminded: false,
        },
      );

      const viewerToken = await new SignJWT({
        roles: ["membre"],
        accountVerified: true,
        accountCreatedAt: new Date(clock - 10 * DAY).toISOString(),
        deviceId,
        deviceVersion: 0,
      })
        .setProtectedHeader({ alg: "HS256" })
        .setSubject(viewerId)
        .setIssuedAt()
        .setExpirationTime("1h")
        .sign(new TextEncoder().encode(JWT_SECRET_FOR_TESTS));
      const reminder = await fetch(`${url}/battles/${id}/reminder`, {
        method: "POST",
        headers: { authorization: `Bearer ${viewerToken}` },
      });
      assert.equal(reminder.status, 201);
      assert.deepEqual(await reminder.json(), { reminded: true });

      clock = scheduledAt.getTime() - 15 * 60 * 1000;
      await service.tick();
      let notifications = await db.query<{ event_key: string; title: string; body: string }>(
        "select event_key, title, body from notifications where recipient_id = $1 order by created_at",
        [viewerId],
      );
      assert.deepEqual(notifications.rows, [{
        event_key: `live-reminder:${id}:${viewerId}`,
        title: "Le direct commence bientôt",
        body: "Dans 15 minutes, Orion-Rappel contre Nova-Rappel seront en direct.",
      }]);

      clock = scheduledAt.getTime();
      await service.openPreparation(id);
      await service.start(id);
      notifications = await db.query(
        "select event_key, title, body from notifications where recipient_id = $1 order by created_at",
        [viewerId],
      );
      assert.equal(notifications.rows.at(-1)?.event_key, `live:${id}:${viewerId}`);
      assert.equal(notifications.rows.at(-1)?.title, "Le direct est lancé");
      assert.equal(notifications.rows.at(-1)?.body, "Orion-Rappel contre Nova-Rappel : c’est parti, en direct.");
    } finally {
      clock = startingClock;
    }
  });

  it("fige les identités de profil dans la configuration officielle du direct", async () => {
    async function createCreator(label: string, campName: string, colorId: string) {
      const created = await db.query<{ id: string }>(
        "insert into users (email, email_verified_at, pseudo) values ($1, now(), $2) returning id",
        [`${label.toLowerCase()}@example.test`, label],
      );
      const id = created.rows[0]!.id;
      await db.query("insert into user_roles (user_id, role) values ($1, 'createur_verifie')", [id]);
      await db.query(
        "insert into profiles (user_id, camp_name, camp_color_id) values ($1, $2, $3)",
        [id, campName, colorId],
      );
      return id;
    }

    const creatorAId = await createCreator("Eclair", "Les Éclairs", "violet");
    const creatorBId = await createCreator("Requin", "Les Requins", "lagoon");
    const id = await service.create({
      creators: { A: creatorAId, B: creatorBId },
      jurors: [],
      specialEvent: false,
      finalTierMinSupporters: 1,
    });
    await db.query(
      "update profiles set camp_name = 'Nouveau camp', camp_color_id = 'jade' where user_id = $1",
      [creatorAId],
    );
    await service.openPreparation(id);
    const result = await db.query<{ event: OfficialEvent }>(
      "select event from battle_events where battle_id = $1 and type = 'BATTLE_CONFIGURED'",
      [id],
    );
    const event = result.rows[0]?.event;
    assert.ok(event?.type === "BATTLE_CONFIGURED");
    if (event?.type === "BATTLE_CONFIGURED") {
      assert.deepEqual(
        {
          creatorAName: event.creatorAName,
          creatorACampName: event.creatorACampName,
          creatorACampColorId: event.creatorACampColorId,
          creatorBName: event.creatorBName,
          creatorBCampName: event.creatorBCampName,
          creatorBCampColorId: event.creatorBCampColorId,
        },
        {
          creatorAName: "Eclair",
          creatorACampName: "Les Éclairs",
          creatorACampColorId: "violet",
          creatorBName: "Requin",
          creatorBCampName: "Les Requins",
          creatorBCampColorId: "lagoon",
        },
      );
    }
  });

  it("publie uniquement les grands directs actifs configurés et applique les blocages", async () => {
    const initialClock = clock;
    async function creator(label: string, campName: string, campColorId: string): Promise<string> {
      const created = await db.query<{ id: string }>(
        "insert into users (email, email_verified_at, pseudo) values ($1, now(), $2) returning id",
        [`live-${label.toLowerCase()}-${randomUUID()}@example.test`, label],
      );
      const id = created.rows[0]!.id;
      await db.query("insert into user_roles (user_id, role) values ($1, 'createur_verifie')", [id]);
      await db.query(
        "insert into profiles (user_id, camp_name, camp_color_id) values ($1, $2, $3)",
        [id, campName, campColorId],
      );
      return id;
    }

    async function startBattle(creatorAId: string, creatorBId: string): Promise<string> {
      const id = await service.create({
        creators: { A: creatorAId, B: creatorBId },
        jurors: [],
        specialEvent: false,
        finalTierMinSupporters: 1,
      });
      await service.openPreparation(id);
      await service.start(id);
      return id;
    }

    const creatorAId = await creator("Orion", "Les Orions", "violet");
    const creatorBId = await creator("Nova", "Les Novas", "lagoon");
    const liveId = await startBattle(creatorAId, creatorBId);

    await db.query("update profiles set camp_name = 'Identité modifiée', camp_color_id = 'jade' where user_id = $1", [creatorAId]);
    const prepared = await service.create({
      creators: { A: creatorAId, B: creatorBId }, jurors: [], specialEvent: false, finalTierMinSupporters: 1,
    });
    await service.openPreparation(prepared);

    const ended = await service.create({
      creators: { A: creatorAId, B: creatorBId }, jurors: [], specialEvent: false, finalTierMinSupporters: 1,
    });
    await service.openPreparation(ended);
    await service.start(ended);
    const endedVoter = {
      userId: randomUUID(), deviceId: `ended-device-${randomUUID()}`, accountVerified: true,
      accountCreatedAt: new Date(clock - 10 * DAY),
    };
    for (let round = 0; round < 3; round += 1) {
      await service.startRound(ended);
      await service.startPerformance(ended, "A");
      await service.markWatching(ended, endedVoter, "A");
      await service.startPerformance(ended, "B");
      await service.markWatching(ended, endedVoter, "B");
      await service.openVote(ended);
      assert.deepEqual(await service.submitVote(ended, endedVoter, "A"), { accepted: true });
      clock += rules.VOTE_WINDOW_MS;
      await service.tick();
      if (round === 2) await ok(regie(`/verdicts/battles/${ended}/truth`));
      await service.reveal(ended);
    }
    await service.end(ended);
    clock = initialClock + DAY;
    await verdictService.processDue();
    clock = initialClock;

    const interrupted = await service.create({
      creators: { A: creatorAId, B: creatorBId }, jurors: [], specialEvent: false, finalTierMinSupporters: 1,
    });
    await service.openPreparation(interrupted);
    await service.start(interrupted);
    await db.query("update battles set status = 'INTERRUPTED' where id = $1", [interrupted]);
    const unconfiguredId = randomUUID();
    await db.query(
      "insert into battles (id, creator_a, creator_b, jurors, final_tier_min_supporters, status, special_event) values ($1, $2, $3, '{}', 1, 'LIVE', false)",
      [unconfiguredId, creatorAId, creatorBId],
    );

    const guestResponse = await ok(fetch(`${url}/battles/live`));
    const guest = (await guestResponse.json()) as Array<Record<string, unknown>>;
    const live = guest.find((battle) => battle.id === liveId);
    assert.ok(live);
    assert.deepEqual(Object.keys(live).sort(), ["campA", "campB", "id", "specialEvent", "startedAt", "status", "viewers"]);
    assert.deepEqual(live.campA, {
      creatorId: creatorAId,
      creatorName: "Orion",
      avatarUrl: null,
      campName: "Les Orions",
      campColorId: "violet",
    });
    assert.deepEqual(live.campB, {
      creatorId: creatorBId,
      creatorName: "Nova",
      avatarUrl: null,
      campName: "Les Novas",
      campColorId: "lagoon",
    });
    assert.equal(live.viewers, 0);
    assert.equal(live.status, "LIVE");
    assert.equal(live.specialEvent, false);
    assert.equal(typeof live.startedAt, "string");
    assert.equal(JSON.stringify(live).includes("points"), false);
    assert.equal(JSON.stringify(live).includes("votes"), false);
    assert.equal(JSON.stringify(live).includes("energy"), false);
    assert.equal(guest.some((battle) => battle.id === prepared || battle.id === ended || battle.id === interrupted || battle.id === unconfiguredId), false);

    const viewer = await db.query<{ id: string }>(
      "insert into users (email, email_verified_at, pseudo) values ($1, now(), $2) returning id",
      [`viewer-${randomUUID()}@example.test`, `Viewer${randomUUID().slice(0, 8)}`],
    );
    const viewerId = viewer.rows[0]!.id;
    await db.query("insert into user_roles (user_id, role) values ($1, 'membre')", [viewerId]);
    const viewerDevice = randomUUID();
    await db.query("insert into devices (user_id, device_key, platform) values ($1, $2, 'web')", [viewerId, viewerDevice]);
    const token = await new SignJWT({
      roles: ["membre"], accountVerified: true,
      accountCreatedAt: new Date(clock - 10 * DAY).toISOString(), deviceId: viewerDevice, deviceVersion: 0,
    }).setProtectedHeader({ alg: "HS256" }).setSubject(viewerId).setIssuedAt().setExpirationTime("1h")
      .sign(new TextEncoder().encode(JWT_SECRET_FOR_TESTS));

    const visible = await ok(fetch(`${url}/battles/live`, { headers: { authorization: `Bearer ${token}` } }));
    assert.ok(((await visible.json()) as Array<{ id: string }>).some((battle) => battle.id === liveId));

    await db.query("insert into blocks (blocker_id, blocked_id) values ($1, $2)", [creatorAId, viewerId]);
    const blockedCreator = await fetch(`${url}/battles/live`, { headers: { authorization: `Bearer ${token}` } });
    assert.equal(blockedCreator.status, 200);
    assert.equal(((await blockedCreator.json()) as Array<{ id: string }>).some((battle) => battle.id === liveId), false);
    assert.equal((await regieGet("/battles", null)).status, 401);

    await db.query("delete from blocks where blocker_id = $1 and blocked_id = $2", [creatorAId, viewerId]);
    await db.query("insert into blocks (blocker_id, blocked_id) values ($1, $2)", [viewerId, creatorAId]);
    const blockedViewer = await fetch(`${url}/battles/live`, { headers: { authorization: `Bearer ${token}` } });
    assert.equal(blockedViewer.status, 200);
    assert.equal(((await blockedViewer.json()) as Array<{ id: string }>).some((battle) => battle.id === liveId), false);
  });

  /** Manche jusqu'à l'ouverture du vote ; les téléphones donnés regardent les deux passages. */
  async function toVote(id: string, watchers: Socket[]): Promise<void> {
    for (const side of ["A", "B"]) {
      await ok(regie(`/battles/${id}/performances`, { side }));
      for (const socket of watchers) assert.deepEqual(await send(socket, "battle:watching", { battleId: id, side }), { ok: true });
    }
    await ok(regie(`/battles/${id}/vote/open`));
  }

  it("une manche complète : votes uniques en base, événements enregistrés puis diffusés dans l'ordre", async () => {
    const id = await newBattle();
    const p1 = await phone("u1", "d1");
    const p2 = await phone("u2", "d2");
    const p3 = await phone("u3", "d1"); // même appareil que u1
    for (const { socket } of [p1, p2, p3]) {
      assert.deepEqual(await send(socket, "battle:join", { battleId: id, lastSeq: 0 }), { ok: true, events: [] });
    }

    for (const step of ["preparation", "start", "rounds"]) await ok(regie(`/battles/${id}/${step}`));
    await toVote(id, [p1.socket, p2.socket, p3.socket]);

    assert.deepEqual(await send(p1.socket, "battle:vote", { battleId: id, side: "A" }), { accepted: true });
    assert.deepEqual(await send(p1.socket, "battle:vote", { battleId: id, side: "B" }), { accepted: false, reason: "ALREADY_VOTED" });
    assert.deepEqual(await send(p2.socket, "battle:vote", { battleId: id, side: "B" }), { accepted: true });
    assert.deepEqual(await send(p3.socket, "battle:vote", { battleId: id, side: "A" }), { accepted: false, reason: "DEVICE_ALREADY_VOTED" });

    const votes = await db.query("select user_id, side from votes where battle_id = $1 order by user_id", [id]);
    assert.deepEqual(votes.rows, [{ user_id: "u1", side: "A" }, { user_id: "u2", side: "B" }]);

    // La base refuse d'elle-même un deuxième vote du même compte dans la manche.
    await assert.rejects(
      db.query("insert into votes (battle_id, round, user_id, device_id, side, cast_at) values ($1, 1, 'u1', 'd9', 'B', now())", [id]),
      { code: "23505", constraint: "votes_one_per_account" },
    );

    await ok(regie(`/battles/${id}/jury`, { jurorId: "j1", scoreA: 7, scoreB: 5 }));
    await ok(regie(`/battles/${id}/jury`, { jurorId: "j2", scoreA: 6, scoreB: 6 }));

    const early = await regie(`/battles/${id}/reveal`);
    assert.equal(early.status, 409);
    assert.equal(((await early.json()) as { code: string }).code, "VOTE_NOT_CLOSED");

    clock += rules.VOTE_WINDOW_MS;
    await service.tick();
    const reveal = await ok(regie(`/battles/${id}/reveal`));
    assert.equal(((await reveal.json()) as { winner: string }).winner, "A");

    const stored = (await db.query<{ event: OfficialEvent }>("select event from battle_events where battle_id = $1 order by seq", [id])).rows.map(
      (r) => r.event,
    );
    assert.equal(stored[0]?.type, "BATTLE_CONFIGURED");
    if (stored[0]?.type === "BATTLE_CONFIGURED") {
      assert.deepEqual(
        {
          specialEvent: stored[0].specialEvent,
          publicWeightPercent: stored[0].publicWeightPercent,
          juryWeightPercent: stored[0].juryWeightPercent,
        },
        { specialEvent: true, publicWeightPercent: 50, juryWeightPercent: 50 },
      );
    }
    assert.deepEqual(
      stored.map((e) => e.seq),
      stored.map((_, i) => i + 1),
    );
    assert.deepEqual(stored.slice(-2).map((e) => e.type), ["VOTE_CLOSED", "ROUND_REVEALED"]);

    const lastSeq = stored.length;
    await waitFor(() => p1.received.some((e) => "seq" in e && e.seq === lastSeq));
    const official = p1.received.filter((e): e is OfficialEvent => "seq" in e);
    assert.deepEqual(official, stored);
    assert.ok(p1.received.some((e) => e.type === "ENERGY_TICK"));

    // Resynchronisation : un écran qui a vu jusqu'au n° 3 reçoit le reste, par Socket.IO ou par HTTP.
    const rejoin = (await send(p2.socket, "battle:join", { battleId: id, lastSeq: 3 })) as { events: OfficialEvent[] };
    assert.deepEqual(rejoin.events, stored.slice(3));
    const guestHttp = await fetch(`${url}/battles/${id}/events?after=5`);
    assert.equal(guestHttp.status, 200);
    assert.deepEqual((await guestHttp.json()) as OfficialEvent[], stored.slice(5));
    const viewerHttp = await fetch(`${url}/battles/${id}/events?after=5`, { headers: { authorization: `Bearer ${TOKEN}` } });
    assert.equal(viewerHttp.status, 200);
    assert.deepEqual((await viewerHttp.json()) as OfficialEvent[], stored.slice(5));
    assert.equal((await fetch(`${url}/battles/${randomUUID()}/events`)).status, 404);

    // Le journal officiel est en ajout seul.
    await assert.rejects(db.query("update battle_events set type = 'X' where battle_id = $1", [id]), /ajout seul/);
    await assert.rejects(db.query("delete from battle_events where battle_id = $1", [id]), /ajout seul/);
  });

  it("une manche rejouée efface ses votes en base, et chacun peut revoter", async () => {
    const id = await newBattle();
    const p1 = await phone("u10", "d10");
    await send(p1.socket, "battle:join", { battleId: id, lastSeq: 0 });
    for (const step of ["preparation", "start", "rounds"]) await ok(regie(`/battles/${id}/${step}`));
    await toVote(id, [p1.socket]);
    assert.deepEqual(await send(p1.socket, "battle:vote", { battleId: id, side: "B" }), { accepted: true });

    await ok(regie(`/battles/${id}/replay`));
    const count = async () => (await db.query("select count(*)::int as n from votes where battle_id = $1", [id])).rows[0]?.n;
    assert.equal(await count(), 0);

    await toVote(id, [p1.socket]);
    assert.deepEqual(await send(p1.socket, "battle:vote", { battleId: id, side: "A" }), { accepted: true });
    assert.equal(await count(), 1);
  });

  it("la base a le dernier mot : un doublon qu'elle refuse est retiré du moteur", async () => {
    const id = await newBattle();
    const p1 = await phone("u30", "d30");
    await send(p1.socket, "battle:join", { battleId: id, lastSeq: 0 });
    for (const step of ["preparation", "start", "rounds"]) await ok(regie(`/battles/${id}/${step}`));
    await toVote(id, [p1.socket]);
    // Vote déjà en base mais inconnu du moteur (ex. un deuxième serveur) : la contrainte tranche.
    await db.query("insert into votes (battle_id, round, user_id, device_id, side, cast_at) values ($1, 1, 'u30', 'autre', 'A', now())", [id]);
    assert.deepEqual(await send(p1.socket, "battle:vote", { battleId: id, side: "B" }), { accepted: false, reason: "ALREADY_VOTED" });

    await ok(regie(`/battles/${id}/jury`, { jurorId: "j1", scoreA: 5, scoreB: 5 }));
    await ok(regie(`/battles/${id}/jury`, { jurorId: "j2", scoreA: 5, scoreB: 5 }));
    clock += rules.VOTE_WINDOW_MS;
    await service.tick();
    const result = (await (await ok(regie(`/battles/${id}/reveal`))).json()) as { winner: string | null };
    assert.equal(result.winner, null, "le vote refusé par la base ne compte pas : manche nulle");
  });

  it("une bataille sans jury se joue au vote public seul de bout en bout", async () => {
    const created = await ok(regie("/battles", { creatorA: "crea-a", creatorB: "crea-b", specialEvent: false, finalTierMinSupporters: 3 }));
    const id = ((await created.json()) as { id: string }).id;
    const storedBattle = await db.query<{ jurors: string[] }>("select jurors from battles where id = $1", [id]);
    assert.deepEqual(storedBattle.rows[0]?.jurors, []);

    const spectator = await phone("public-only-user", "public-only-device");
    assert.deepEqual(await send(spectator.socket, "battle:join", { battleId: id, lastSeq: 0 }), { ok: true, events: [] });
    for (const step of ["preparation", "start", "rounds"]) await ok(regie(`/battles/${id}/${step}`));
    await toVote(id, [spectator.socket]);
    assert.deepEqual(await send(spectator.socket, "battle:vote", { battleId: id, side: "A" }), { accepted: true });

    const juryResponse = await regie(`/battles/${id}/jury`, { jurorId: "j1", scoreA: 0, scoreB: 10 });
    assert.equal(juryResponse.status, 409);
    assert.match(await juryResponse.text(), /Cette bataille se joue au vote du public seul/u);

    clock += rules.VOTE_WINDOW_MS;
    await service.tick();
    const reveal = await ok(regie(`/battles/${id}/reveal`));
    assert.equal(((await reveal.json()) as { winner: string }).winner, "A");
    const configuration = await db.query<{ event: OfficialEvent }>(
      "select event from battle_events where battle_id = $1 and type = 'BATTLE_CONFIGURED'",
      [id],
    );
    const configured = configuration.rows[0]?.event;
    assert.ok(configured?.type === "BATTLE_CONFIGURED");
    assert.deepEqual(
      {
        specialEvent: configured.specialEvent,
        publicWeightPercent: configured.publicWeightPercent,
        juryWeightPercent: configured.juryWeightPercent,
      },
      { specialEvent: false, publicWeightPercent: 100, juryWeightPercent: 0 },
    );
    const events = await db.query<{ event: OfficialEvent }>(
      "select event from battle_events where battle_id = $1 and type = 'ROUND_REVEALED'",
      [id],
    );
    const revealed = events.rows[0]?.event;
    assert.ok(revealed?.type === "ROUND_REVEALED");
    assert.equal(revealed.juryCounted, false);
  });

  it("un blocage réciproque refuse les nouvelles actions du direct sans ajouter de voix", async () => {
    const createUser = async (label: string) => {
      const suffix = randomUUID();
      const result = await db.query<{ id: string }>(
        "insert into users (email, email_verified_at, pseudo) values ($1, now(), $2) returning id",
        [`${label.toLowerCase()}-${suffix}@example.test`, `${label}${suffix.slice(0, 8)}`],
      );
      return result.rows[0]!.id;
    };
    const creatorAId = await createUser("BlockCreatorA");
    const creatorBId = await createUser("BlockCreatorB");
    const viewerId = await createUser("BlockedViewer");
    const id = await service.create({
      creators: { A: creatorAId, B: creatorBId },
      jurors: [],
      specialEvent: false,
      finalTierMinSupporters: 10,
    });
    await service.openPreparation(id);
    await service.start(id);
    await service.startRound(id);
    await db.query("insert into blocks (blocker_id, blocked_id) values ($1, $2)", [viewerId, creatorAId]);
    const viewerDevice = randomUUID();
    await db.query("insert into devices (user_id, device_key, platform) values ($1, $2, 'web')", [viewerId, viewerDevice]);
    await db.query("insert into user_roles (user_id, role) values ($1, 'membre')", [viewerId]);
    const viewerToken = await new SignJWT({
      roles: ["membre"],
      accountVerified: true,
      accountCreatedAt: new Date(clock - 10 * DAY).toISOString(),
      deviceId: viewerDevice,
      deviceVersion: 0,
    })
      .setProtectedHeader({ alg: "HS256" })
      .setSubject(viewerId)
      .setIssuedAt()
      .setExpirationTime("1h")
      .sign(new TextEncoder().encode(JWT_SECRET_FOR_TESTS));
    assert.equal((await fetch(`${url}/battles/${id}/events`, { headers: { authorization: `Bearer ${viewerToken}` } })).status, 404);

    const { socket } = await phone(viewerId, randomUUID());
    assert.deepEqual(await send(socket, "battle:join", { battleId: id, lastSeq: 0 }), {
      ok: false,
      reason: "UNKNOWN_BATTLE",
    });
    const voter = {
      userId: viewerId,
      deviceId: randomUUID(),
      accountVerified: true,
      accountCreatedAt: new Date(clock - 10 * DAY),
    };
    await assert.rejects(service.markWatching(id, voter, "A"), NotFoundException);
    await assert.rejects(service.submitVote(id, voter, "A"), NotFoundException);
    await assert.rejects(service.drum(id, viewerId, "A"), NotFoundException);

    const votes = await db.query("select 1 from votes where battle_id = $1", [id]);
    assert.equal(votes.rowCount, 0);
    socket.disconnect();
  });

  it("refuse la création avec un seul juré", async () => {
    const response = await regie("/battles", {
      creatorA: "crea-a",
      creatorB: "crea-b",
      jurors: ["j1"],
      specialEvent: true,
      finalTierMinSupporters: 3,
    });
    assert.equal(response.status, 400);
  });

  it("la régie est fermée sans jeton, les requêtes invalides sont refusées", async () => {
    const id = await newBattle();
    assert.equal((await regie(`/battles/${id}/preparation`, {}, null)).status, 401);
    assert.equal((await regie(`/battles/${id}/preparation`, {}, "mauvais-jeton")).status, 401);
    assert.equal((await regie(`/battles/${id}/preparation`, {}, "regie-test")).status, 401);
    assert.equal((await regie("/battles/inconnue/preparation")).status, 404);
    assert.equal((await regie(`/battles/${id}/performances`, { side: "C" })).status, 400);
    assert.equal((await regie("/battles", { creatorA: "a", creatorB: "b", specialEvent: true, jurors: ["j1"], finalTierMinSupporters: 3 })).status, 400);

    const stranger = await phone("u20", "d20");
    assert.deepEqual(await send(stranger.socket, "battle:vote", { battleId: id, side: "A" }), { accepted: false, reason: "NOT_JOINED" });
    assert.deepEqual(await send(stranger.socket, "battle:join", { battleId: "inconnue", lastSeq: 0 }), { ok: false, reason: "UNKNOWN_BATTLE" });
  });

  it("la régie lit l’état opérationnel sans exposer de décompte de votes", async () => {
    const id = await newBattle();
    const response = await ok(regieGet("/battles"));
    const battles = (await response.json()) as Array<Record<string, unknown>>;
    const battle = battles.find((entry) => entry.id === id);
    assert.ok(battle);
    assert.equal(battle.status, "SCHEDULED");
    assert.equal(typeof battle.lastSeq, "number");
    assert.ok(!("votesA" in battle));
    assert.ok(!("votesB" in battle));
    assert.equal((await regieGet("/battles", null)).status, 401);
  });

  it("envoie un cadeau de l’inventaire une seule fois, même lors de requêtes concurrentes", async () => {
    const id = await newBattle();
    await ok(regie(`/battles/${id}/preparation`));
    await ok(regie(`/battles/${id}/start`));
    await db.query(
      `insert into wallet_gift_inventory (user_id, gift_id, quantity)
       values ($1, 'tambour', 2)
       on conflict (user_id, gift_id) do update set quantity = excluded.quantity`,
      [REGIE_USER_ID],
    );
    const path = `/battles/${id}/gifts/send`;
    const body = { giftId: "tambour", side: "A", idempotencyKey: "gift-concurrent-0001" };
    const responses = await Promise.all([regie(path, body), regie(path, body)]);
    for (const response of responses) assert.equal(response.status, 201, await response.clone().text());
    const receipts = await Promise.all(
      responses.map((response) =>
        response.json() as Promise<{
          transaction: { id: string; operation: string; creditDelta: number; amountFcfa: number };
          replay: boolean;
          energyGain: number;
          eventSeq: number;
        }>,
      ),
    );
    assert.deepEqual(receipts.map((receipt) => receipt.replay).sort(), [false, true]);
    assert.equal(receipts[0]?.transaction.id, receipts[1]?.transaction.id);
    assert.equal(receipts[0]?.transaction.operation, "gift_send");
    assert.equal(receipts[0]?.transaction.creditDelta, 0);
    assert.equal(receipts[0]?.transaction.amountFcfa, 0);
    assert.equal(receipts[0]?.energyGain, 5);
    assert.equal(receipts[0]?.eventSeq, receipts[1]?.eventSeq);

    const inventory = await db.query<{ quantity: number }>(
      "select quantity from wallet_gift_inventory where user_id = $1 and gift_id = 'tambour'",
      [REGIE_USER_ID],
    );
    assert.equal(inventory.rows[0]?.quantity, 1);
    const sends = await db.query<{ side: string; energy_gain: number; event_seq: number }>(
      "select side, energy_gain, event_seq from battle_gift_sends where battle_id = $1",
      [id],
    );
    assert.deepEqual(sends.rows, [{ side: "A", energy_gain: 5, event_seq: receipts[0]?.eventSeq }]);
    const giftEvent = await db.query<{ event: OfficialEvent }>(
      "select event from battle_events where battle_id = $1 and type = 'GIFT_CONFIRMED'",
      [id],
    );
    assert.equal(giftEvent.rows.length, 1);
    assert.equal(giftEvent.rows[0]?.event.type, "GIFT_CONFIRMED");
    if (giftEvent.rows[0]?.event.type === "GIFT_CONFIRMED") {
      assert.equal(giftEvent.rows[0].event.donorName, "RegieE2e");
      assert.equal(giftEvent.rows[0].event.side, "A");
    }
    const energy = await db.query<{ energy_a: number; energy_b: number }>(
      "select energy_a::int as energy_a, energy_b::int as energy_b from battles where id = $1",
      [id],
    );
    assert.deepEqual(energy.rows[0], { energy_a: 5, energy_b: 0 });

    const mismatch = await regie(path, { ...body, side: "B" });
    assert.equal(mismatch.status, 409);
    const noInventory = await regie(path, {
      giftId: "flamme",
      side: "B",
      idempotencyKey: "gift-empty-inventory",
    });
    assert.equal(noInventory.status, 409);
    const stillOne = await db.query<{ quantity: number }>(
      "select quantity from wallet_gift_inventory where user_id = $1 and gift_id = 'tambour'",
      [REGIE_USER_ID],
    );
    assert.equal(stillOne.rows[0]?.quantity, 1);

    const scheduled = await newBattle();
    await db.query(
      `insert into wallet_gift_inventory (user_id, gift_id, quantity)
       values ($1, 'flamme', 1)
       on conflict (user_id, gift_id) do update set quantity = wallet_gift_inventory.quantity + 1`,
      [REGIE_USER_ID],
    );
    const inactive = await regie(`/battles/${scheduled}/gifts/send`, {
      giftId: "flamme",
      side: "A",
      idempotencyKey: "gift-inactive-battle",
    });
    assert.equal(inactive.status, 409);
    const untouched = await db.query<{ quantity: number }>(
      "select quantity from wallet_gift_inventory where user_id = $1 and gift_id = 'flamme'",
      [REGIE_USER_ID],
    );
    assert.equal(untouched.rows[0]?.quantity, 1);
  });

  it("annule inventaire, journal, énergie et événement si l’écriture du cadeau échoue", async () => {
    const id = await newBattle();
    await ok(regie(`/battles/${id}/preparation`));
    await ok(regie(`/battles/${id}/start`));
    await db.query(
      `insert into wallet_gift_inventory (user_id, gift_id, quantity)
       values ($1, 'tambour', 1)
       on conflict (user_id, gift_id) do update set quantity = excluded.quantity`,
      [REGIE_USER_ID],
    );
    const trigger = "test_fail_gift_energy";
    await db.query(`
      create function ${trigger}() returns trigger language plpgsql as $$
      begin
        if new.energy_a <> old.energy_a then raise exception 'test failure'; end if;
        return new;
      end
      $$`);
    await db.query(`create trigger ${trigger} before update of energy_a on battles for each row execute function ${trigger}()`);
    const path = `/battles/${id}/gifts/send`;
    const body = { giftId: "tambour", side: "A", idempotencyKey: "gift-rollback-0001" };
    const failed = await regie(path, body);
    assert.equal(failed.status, 503);
    const rolledBack = await db.query<{ quantity: number }>(
      "select quantity from wallet_gift_inventory where user_id = $1 and gift_id = 'tambour'",
      [REGIE_USER_ID],
    );
    assert.equal(rolledBack.rows[0]?.quantity, 1);
    assert.equal(
      (await db.query("select 1 from wallet_ledger where user_id = $1 and idempotency_key = $2", [REGIE_USER_ID, body.idempotencyKey])).rowCount,
      0,
    );
    assert.equal((await db.query("select 1 from battle_gift_sends where battle_id = $1", [id])).rowCount, 0);
    assert.equal((await db.query("select 1 from battle_events where battle_id = $1 and type = 'GIFT_CONFIRMED'", [id])).rowCount, 0);
    assert.equal(
      (await db.query("select energy_a::int as energy_a from battles where id = $1", [id])).rows[0]?.energy_a,
      0,
    );

    await db.query(`drop trigger ${trigger} on battles`);
    await db.query(`drop function ${trigger}()`);
    const retried = await ok(regie(path, body));
    const receipt = (await retried.json()) as { replay: boolean; eventSeq: number };
    assert.equal(receipt.replay, false);
    assert.equal(
      (await db.query("select count(*)::int as count from battle_events where battle_id = $1 and type = 'GIFT_CONFIRMED'", [id])).rows[0]?.count,
      1,
    );
    assert.equal(
      (await db.query("select energy_a::int as energy_a from battles where id = $1", [id])).rows[0]?.energy_a,
      5,
    );
  });

  it("interrompt durablement les directs en cours au redémarrage sans révéler de résultat", async () => {
    const id = await newBattle();
    await ok(regie(`/battles/${id}/preparation`));
    await ok(regie(`/battles/${id}/start`));
    const before = await service.eventsAfter(id, 0);
    assert.ok(before);
    const interrupted = await service.recoverInterruptedBattles();
    assert.ok(interrupted.includes(id));

    const battle = await db.query<{ status: string }>("select status from battles where id = $1", [id]);
    assert.equal(battle.rows[0]?.status, "INTERRUPTED");
    const events = await service.eventsAfter(id, before.length);
    assert.deepEqual(events?.map((event) => event.type), ["BATTLE_STATUS_CHANGED"]);
    const statusEvent = events?.at(0);
    assert.ok(statusEvent?.type === "BATTLE_STATUS_CHANGED");
    assert.equal(statusEvent.status, "INTERRUPTED");
    assert.ok(!events?.some((event) => event.type === "ROUND_REVEALED" || event.type === "BATTLE_ENDED"));
  });

  it("persiste les supporters et l’énergie terminée, sans modifier le vainqueur", async () => {
    const creatorAId = (
      await db.query<{ id: string }>(
        "insert into users (email, email_verified_at, pseudo) values ($1, now(), $2) returning id",
        [`creator-a-${randomUUID()}@example.test`, `CreatorA${randomUUID().slice(0, 8)}`],
      )
    ).rows[0]!.id;
    const creatorBId = (
      await db.query<{ id: string }>(
        "insert into users (email, email_verified_at, pseudo) values ($1, now(), $2) returning id",
        [`creator-b-${randomUUID()}@example.test`, `CreatorB${randomUUID().slice(0, 8)}`],
      )
    ).rows[0]!.id;
    const id = await service.create({
      creators: { A: creatorAId, B: creatorBId },
      jurors: [],
      specialEvent: false,
      finalTierMinSupporters: 10,
    });
    await service.openPreparation(id);
    await service.start(id);
    const activeAId = randomUUID();
    const activeBId = randomUUID();
    await service.drum(id, activeAId, "A");
    await service.confirmGift(id, {
      giftId: "gift-1",
      side: "B",
      donorId: activeBId,
      donorName: "Supporter B",
      itemCode: "cadeau-test",
      giftTier: "LEGENDARY",
      energyGain: 1000,
    });

    const voter = {
      userId: randomUUID(),
      deviceId: "season-voter-device",
      accountVerified: true,
      accountCreatedAt: new Date(clock - 60_000),
    };
    const spectator = {
      userId: randomUUID(),
      deviceId: "active-spectator-device",
      accountVerified: true,
      accountCreatedAt: new Date(clock - 10 * DAY),
    };
    const verdictEvents: Array<{ type: string; seq: number; key?: string; resultJson?: string }> = [];
    const verdictSubscription = verdictService.broadcasts.subscribe((event) => verdictEvents.push(event));
    for (let round = 0; round < 3; round += 1) {
      await service.startRound(id);
      await service.startPerformance(id, "A");
      assert.equal(await service.markWatching(id, spectator, "A"), true);
      assert.equal(await service.markWatching(id, voter, "A"), true);
      await service.startPerformance(id, "B");
      assert.equal(await service.markWatching(id, voter, "B"), true);
      assert.equal(await service.markWatching(id, voter, "B"), true);
      await service.openVote(id);
      assert.deepEqual(await service.submitVote(id, voter, "A"), { accepted: true });
      clock += rules.VOTE_WINDOW_MS;
      await service.tick();
      if (round === 2) await ok(regie(`/verdicts/battles/${id}/truth`));
      await service.reveal(id);
    }

    await service.end(id);
    await verdictService.processDue();
    verdictSubscription.unsubscribe();
    const stored = await db.query<{ energy_a: string; energy_b: string }>(
      "select energy_a::text, energy_b::text from battles where id = $1",
      [id],
    );
    assert.deepEqual(stored.rows[0], { energy_a: String(rules.DRUM_ENERGY), energy_b: "1000" });
    const supporters = await db.query<{ side: string; user_id: string }>(
      "select side, user_id from battle_energy_supporters where battle_id = $1 order by side, user_id",
      [id],
    );
    assert.deepEqual(supporters.rows, [
      { side: "A", user_id: activeAId },
      { side: "B", user_id: activeBId },
    ]);
    const activityMetrics = await service.seasonActivityMetrics([id]);
    assert.deepEqual(activityMetrics, [
      { creatorId: creatorAId, activeSupporters: 3, energy: String(rules.DRUM_ENERGY) },
      { creatorId: creatorBId, activeSupporters: 2, energy: "1000" },
    ].sort((left, right) => left.creatorId.localeCompare(right.creatorId)));
    const ended = await db.query<{ event: OfficialEvent }>(
      "select event from battle_events where battle_id = $1 and type = 'BATTLE_ENDED'",
      [id],
    );
    assert.equal(ended.rows[0]?.event.type, "BATTLE_ENDED");
    if (ended.rows[0]?.event.type === "BATTLE_ENDED") assert.equal(ended.rows[0].event.winner, "A");
    assert.deepEqual(verdictEvents.map(({ type, seq }) => [type, seq]), [
      ["VERDICT_SEALED", 1],
      ["VERDICT_REVEALED", 2],
    ]);
    assert.equal("key" in verdictEvents[0]!, false);
    assert.ok(verdictEvents[1]?.key);
    assert.ok(verdictEvents[1]?.resultJson);
    const officialResult = await db.query<{ winner_side: string; points_a: number; points_b: number }>(
      "select winner_side, points_a, points_b from battle_official_results where battle_id = $1",
      [id],
    );
    assert.deepEqual(officialResult.rows[0], { winner_side: "A", points_a: 4, points_b: 0 });
    const returnedVerdict = await verdictService.getVerdictBySource("battle", id, creatorAId);
    assert.equal(returnedVerdict.status, "revealed");
    assert.equal((returnedVerdict as { result: { winnerId: string } }).result.winnerId, creatorAId);
    const resynchronized = await fetch(`${url}/verdicts/source/battle/${id}`, {
      headers: { authorization: `Bearer ${TOKEN}` },
    });
    assert.equal(resynchronized.status, 200);
    const resynchronizedVerdict = (await resynchronized.json()) as { status: string; key?: string };
    assert.equal(resynchronizedVerdict.status, "revealed");
    assert.ok(resynchronizedVerdict.key);
    await verdictService.processDue();
    assert.equal(
      (await db.query("select 1 from battle_official_results where battle_id = $1", [id])).rowCount,
      1,
    );
  });

  it("scelle le verdict du duel à la fermeture et ne révèle qu’à 21 h au Bénin", async () => {
    const previousClock = clock;
    const closesAt = new Date("2026-11-01T19:55:00Z");
    const verdictAt = new Date("2026-11-01T20:00:00Z");
    clock = closesAt.getTime() - 1;
    const subscriptionEvents: Array<{
      type: string;
      seq: number;
      key?: string;
      resultJson?: string;
      nonce?: string;
      ciphertext?: string;
      authTag?: string;
    }> = [];
    const subscription = verdictService.broadcasts.subscribe((event) => subscriptionEvents.push(event));

    try {
      async function createUser(label: string): Promise<string> {
        const suffix = randomUUID();
        const result = await db.query<{ id: string }>(
          "insert into users (email, email_verified_at, pseudo) values ($1, now(), $2) returning id",
          [`${label}-${suffix}@example.test`, `${label}${suffix.slice(0, 8)}`],
        );
        return result.rows[0]!.id;
      }

      async function createApprovedMedia(ownerId: string): Promise<string> {
        const id = randomUUID();
        await db.query(
          `insert into media_assets
             (id, owner_id, idempotency_key, media_type, declared_content_type, declared_size_bytes,
              source_key, variant_keys, status, delete_after)
           values ($1, $2, $3, 'image', 'image/jpeg', 1, $4, $5, 'pending_moderation', now() + interval '1 day')`,
          [
            id,
            ownerId,
            `verdict-${id}`,
            `originals/${id}/source`,
            JSON.stringify({ image: `processed/${id}/image`, preview: `processed/${id}/preview` }),
          ],
        );
        const approved = await app.get(MediaRepository).moderate(id, true, null, ownerId);
        assert.equal(approved?.status, "ready");
        const storage = app.get(MEDIA_STORAGE);
        if (!(storage instanceof InMemoryMediaStorage)) {
          throw new Error("Le test E2E exige le stockage média mémoire.");
        }
        storage.seed(`processed/${id}/image`, { sizeBytes: 1, contentType: "image/jpeg" });
        storage.seed(`processed/${id}/preview`, { sizeBytes: 1, contentType: "image/jpeg" });
        return id;
      }

      const creatorAId = await createUser("verdict-a");
      const creatorBId = await createUser("verdict-b");
      const voterIds = await Promise.all([
        createUser("verdict-voter-a1"),
        createUser("verdict-voter-a2"),
        createUser("verdict-voter-b"),
      ]);
      const mediaAId = await createApprovedMedia(creatorAId);
      const mediaBId = await createApprovedMedia(creatorBId);
      const duelId = randomUUID();
      await app.get(DuelsRepository).create({
        id: duelId,
        question: "Quel passage convainc le plus ?",
        category: "Création",
        opensAt: new Date("2026-11-01T19:00:00Z"),
        closesAt,
        verdictAt,
        createdBy: creatorAId,
        creatorAId,
        creatorACampName: "Les Créateurs A",
        creatorACampColorId: "lagoon",
        mediaAId,
        creatorBId,
        creatorBCampName: "Les Créateurs B",
        creatorBCampColorId: "electric_blue",
        mediaBId,
      });
      await db.query(
        `insert into duel_votes (duel_id, voter_id, device_id, candidate_id, idempotency_key)
         values ($1, $2, 'verdict-device-a1', $3, 'verdict-vote-a1'),
                ($1, $4, 'verdict-device-a2', $3, 'verdict-vote-a2'),
                ($1, $5, 'verdict-device-b', $6, 'verdict-vote-b')`,
        [duelId, voterIds[0], creatorAId, voterIds[1], voterIds[2], creatorBId],
      );
      await db.query(
        "insert into duel_pronostics (duel_id, user_id, candidate_id) values ($1, $2, $3)",
        [duelId, voterIds[2], creatorBId],
      );

      const todayResponse = await fetch(`${url}/verdicts/today`, {
        headers: { authorization: `Bearer ${TOKEN}` },
      });
      assert.equal(todayResponse.status, 200);
      const todayPending = (await todayResponse.json()) as {
        items: Array<{ sourceId: string; status: string; result?: unknown; duel: { candidates: unknown[] } }>;
        nextCursor: string | null;
      };
      assert.equal(todayPending.items.length, 1);
      assert.equal(todayPending.items[0]?.sourceId, duelId);
      assert.equal(todayPending.items[0]?.status, "pending");
      assert.equal("result" in (todayPending.items[0] ?? {}), false);
      assert.equal(todayPending.items[0]?.duel.candidates.length, 2);
      assert.equal(todayPending.nextCursor, null);
      const blockedViewerId = await createUser("verdict-blocked-viewer");
      await db.query(
        "insert into blocks (blocker_id, blocked_id) values ($1, $2)",
        [blockedViewerId, creatorAId],
      );
      assert.deepEqual((await verdictService.getToday(blockedViewerId)).items, []);
      await assert.rejects(
        verdictService.getVerdictBySource("duel", duelId, blockedViewerId),
        NotFoundException,
      );

      await verdictService.processDue();
      assert.deepEqual(subscriptionEvents, []);

      clock = closesAt.getTime();
      await verdictService.processDue();
      assert.deepEqual(subscriptionEvents.map(({ type, seq }) => [type, seq]), [["VERDICT_SEALED", 1]]);
      assert.equal("key" in subscriptionEvents[0]!, false);
      const sealedFromService = await verdictService.getVerdictBySource("duel", duelId, voterIds[0]!);
      assert.equal(sealedFromService.status, "sealed");
      const sealedResponse = await fetch(`${url}/verdicts/source/duel/${duelId}`, {
        headers: { authorization: `Bearer ${TOKEN}` },
      });
      const sealedBody = await sealedResponse.text();
      assert.equal(sealedResponse.status, 200, sealedBody);
      const sealed = JSON.parse(sealedBody) as Record<string, unknown>;
      assert.equal(sealed.status, "sealed");
      assert.equal("key" in sealed, false);
      assert.equal("result" in sealed, false);
      const todaySealed = await verdictService.getToday(voterIds[0]!);
      assert.equal(todaySealed.items[0]?.status, "sealed");
      assert.equal(todaySealed.items[0]?.myVoteCandidateId, null);
      assert.equal(todaySealed.items[0]?.isDecisiveVoter, false);
      assert.equal(
        (await db.query("select 1 from duel_official_results where duel_id = $1", [duelId])).rowCount,
        0,
      );
      assert.equal(
        (await db.query("select status from duels where id = $1", [duelId])).rows[0]?.status,
        "published",
      );

      clock = verdictAt.getTime();
      const restartedService = new VerdictService(
        app.get(VerdictRepository),
        app.get(DuelsService),
        app.get(GloryService),
        app.get(SeasonsService),
        app.get(BattlesService),
        app.get(CLOCK),
        app.get(CONFIG),
        app.get(NotificationsService),
      );
      const restartedEvents: Array<{
        type: string;
        seq: number;
        key?: string;
        resultJson?: string;
        nonce?: string;
        ciphertext?: string;
        authTag?: string;
      }> = [];
      const restartedSubscription = restartedService.broadcasts.subscribe((event) => restartedEvents.push(event));
      await Promise.all([verdictService.processDue(), restartedService.processDue()]);
      await verdictService.processDue();
      restartedSubscription.unsubscribe();
      const allEvents = [...subscriptionEvents, ...restartedEvents].sort((left, right) => left.seq - right.seq);
      assert.deepEqual(allEvents.map(({ type, seq }) => [type, seq]), [
        ["VERDICT_SEALED", 1],
        ["VERDICT_REVEALED", 2],
      ]);
      const sealedEvent = allEvents.find((event) => event.type === "VERDICT_SEALED");
      const revealedEvent = allEvents.find((event) => event.type === "VERDICT_REVEALED");
      assert.ok(sealedEvent?.nonce && sealedEvent.ciphertext && sealedEvent.authTag);
      assert.ok(revealedEvent?.key);
      const publicResult = decryptVerdict(
        {
          nonce: Buffer.from(sealedEvent.nonce, "base64url"),
          ciphertext: Buffer.from(sealedEvent.ciphertext, "base64url"),
          authTag: Buffer.from(sealedEvent.authTag, "base64url"),
        },
        Buffer.from(revealedEvent.key, "base64url"),
      );
      const publicResultJson = JSON.stringify(publicResult);
      for (const voterId of voterIds) assert.equal(publicResultJson.includes(voterId), false);
      assert.equal(publicResultJson.includes("decisiveVoterIds"), false);
      const revealed = await verdictService.getVerdictBySource("duel", duelId, voterIds[0]!) as {
        status: string;
        result: {
          winnerId: string;
          votesA: number;
          votesB: number;
        };
        myVoteCandidateId: string | null;
        isDecisiveVoter: boolean;
      };
      assert.equal(revealed.status, "revealed");
      assert.deepEqual(
        { winnerId: revealed.result.winnerId, votesA: revealed.result.votesA, votesB: revealed.result.votesB },
        { winnerId: creatorAId, votesA: 2, votesB: 1 },
      );
      assert.equal(revealed.myVoteCandidateId, creatorAId);
      assert.equal(revealed.isDecisiveVoter, true);
      const todayRevealed = await verdictService.getToday(voterIds[0]!);
      assert.equal(todayRevealed.items[0]?.status, "revealed");
      assert.equal(todayRevealed.items[0]?.myVoteCandidateId, creatorAId);
      assert.equal(todayRevealed.items[0]?.isDecisiveVoter, true);
      const otherViewer = await verdictService.getVerdictBySource("duel", duelId, voterIds[2]!) as {
        myVoteCandidateId: string | null;
        isDecisiveVoter: boolean;
      };
      assert.equal(otherViewer.myVoteCandidateId, creatorBId);
      assert.equal(otherViewer.isDecisiveVoter, false);
      assert.equal(
        (await db.query("select 1 from duel_official_results where duel_id = $1", [duelId])).rowCount,
        1,
      );

      await db.query(
        "update verdicts set effects_encryption_key = $1 where source_type = 'duel' and source_id = $2",
        [randomBytes(32), duelId],
      );
      const sourceAfterPrivateKeyLoss = await verdictService.getVerdictBySource("duel", duelId, voterIds[0]!);
      assert.deepEqual(
        {
          status: sourceAfterPrivateKeyLoss.status,
          winnerId: (sourceAfterPrivateKeyLoss as any).result.winnerId,
          myVoteCandidateId: sourceAfterPrivateKeyLoss.myVoteCandidateId,
          isDecisiveVoter: sourceAfterPrivateKeyLoss.isDecisiveVoter,
        },
        { status: "revealed", winnerId: creatorAId, myVoteCandidateId: creatorAId, isDecisiveVoter: true },
      );
      const todayAfterPrivateKeyLoss = await verdictService.getToday(voterIds[0]!);
      assert.deepEqual(
        {
          status: todayAfterPrivateKeyLoss.items[0]?.status,
          winnerId: (todayAfterPrivateKeyLoss.items[0] as any)?.result?.winnerId,
          myVoteCandidateId: todayAfterPrivateKeyLoss.items[0]?.myVoteCandidateId,
          isDecisiveVoter: todayAfterPrivateKeyLoss.items[0]?.isDecisiveVoter,
        },
        { status: "revealed", winnerId: creatorAId, myVoteCandidateId: creatorAId, isDecisiveVoter: true },
      );

      const legacyDuelId = randomUUID();
      const legacyVerdictId = randomUUID();
      await app.get(DuelsRepository).create({
        id: legacyDuelId,
        question: "Ancien verdict",
        category: "Création",
        opensAt: new Date("2026-11-01T19:00:00Z"),
        closesAt,
        verdictAt,
        createdBy: creatorAId,
        creatorAId,
        creatorACampName: "Les Créateurs A",
        creatorACampColorId: "lagoon",
        mediaAId,
        creatorBId,
        creatorBCampName: "Les Créateurs B",
        creatorBCampColorId: "electric_blue",
        mediaBId,
      });
      const legacyKey = randomBytes(32);
      const legacyPayload = {
        result: {
          sourceType: "duel",
          sourceId: legacyDuelId,
          decidedAt: verdictAt.toISOString(),
          candidateAId: creatorAId,
          candidateBId: creatorBId,
          winnerId: null,
          votesA: 0,
          votesB: 0,
          decisiveVoterIds: [],
        },
        effects: {
          creators: [],
          predictions: [],
          decisiveVoterIds: [],
          votedUserIds: [],
        },
      };
      const legacySealed = encryptVerdict(legacyPayload, legacyKey);
      await db.query(
        `insert into verdicts (id, source_type, source_id, reveal_at, nonce, ciphertext, auth_tag)
         values ($1, 'duel', $2, $3, $4, $5, $6)`,
        [
          legacyVerdictId,
          legacyDuelId,
          verdictAt,
          legacySealed.nonce,
          legacySealed.ciphertext,
          legacySealed.authTag,
        ],
      );
      await db.query(
        "insert into verdict_keys (verdict_id, encryption_key) values ($1, $2)",
        [legacyVerdictId, legacyKey],
      );
      await verdictService.processDue();
      const legacyRevealed = await verdictService.getVerdict(legacyVerdictId, voterIds[0]!) as {
        status: string;
        result: Record<string, unknown>;
      };
      assert.equal(legacyRevealed.status, "revealed");
      assert.equal("decisiveVoterIds" in legacyRevealed.result, false);
    } finally {
      subscription.unsubscribe();
      clock = previousClock;
    }
  });

  it("isole les échecs de scellement et de révélation sur VerdictService.processDue", async () => {
    const previousClock = clock;
    const now = new Date("2026-11-01T20:00:00Z");
    clock = now.getTime();
    const duelsService = app.get(DuelsService);
    const gloryService = app.get(GloryService);
    const duelsWithInternals = duelsService as any;
    const gloryWithInternals = gloryService as any;
    let originalSnapshot: any;
    let originalRevealEffects: any;
    try {
      async function createUser(label: string): Promise<string> {
        const suffix = randomUUID();
        const result = await db.query<{ id: string }>(
          "insert into users (email, email_verified_at, pseudo) values ($1, now(), $2) returning id",
          [`${label}-${suffix}@example.test`, `${label}${suffix.slice(0, 8)}`],
        );
        return result.rows[0]!.id;
      }
      async function createMedia(ownerId: string): Promise<string> {
        const id = randomUUID();
        await db.query(
          `insert into media_assets
             (id, owner_id, idempotency_key, media_type, declared_content_type, declared_size_bytes,
              source_key, variant_keys, status, delete_after)
           values ($1, $2, $3, 'image', 'image/jpeg', 1, $4, $5, 'ready', now() + interval '1 day')`,
          [id, ownerId, `isolation-${id}`, `originals/${id}/source`, JSON.stringify({ image: `processed/${id}/image`, preview: `processed/${id}/preview` })],
        );
        const storage = app.get(MEDIA_STORAGE);
        if (!(storage instanceof InMemoryMediaStorage)) throw new Error("Le test E2E exige le stockage média mémoire.");
        storage.seed(`processed/${id}/image`, { sizeBytes: 1, contentType: "image/jpeg" });
        storage.seed(`processed/${id}/preview`, { sizeBytes: 1, contentType: "image/jpeg" });
        return id;
      }

      const creatorA = await createUser("isolation-a");
      const creatorB = await createUser("isolation-b");
      const voter = await createUser("isolation-voter");
      const mediaA = await createMedia(creatorA);
      const mediaB = await createMedia(creatorB);
      const duelIds = [randomUUID(), randomUUID(), randomUUID()];
      for (const duelId of duelIds) {
        await app.get(DuelsRepository).create({
          id: duelId,
          question: "Test d'isolation",
          category: "Test",
          opensAt: new Date("2026-11-01T19:00:00Z"),
          closesAt: new Date("2026-11-01T19:55:00Z"),
          verdictAt: now,
          createdBy: creatorA,
          creatorAId: creatorA,
          creatorACampName: "Camp A",
          creatorACampColorId: "lagoon",
          mediaAId: mediaA,
          creatorBId: creatorB,
          creatorBCampName: "Camp B",
          creatorBCampColorId: "electric_blue",
          mediaBId: mediaB,
        });
        await db.query(
          "insert into duel_votes (duel_id, voter_id, device_id, candidate_id, idempotency_key) values ($1, $2, $3, $4, $5)",
          [duelId, voter, `isolation-${duelId}`, creatorA, `isolation-vote-${duelId}`],
        );
      }

      originalSnapshot = duelsWithInternals.officialSnapshotInTransaction;
      originalRevealEffects = gloryWithInternals.applyVerdictEffectsInTransaction;
      duelsWithInternals.officialSnapshotInTransaction = async (...args: any[]) => {
        if (args[1] === duelIds[0]) throw new Error("scellement simulé en échec");
        return originalSnapshot.apply(duelsService, args);
      };
      gloryWithInternals.applyVerdictEffectsInTransaction = async (...args: any[]) => {
        if (args[1]?.sourceId === duelIds[1]) throw new Error("révélation simulée en échec");
        return originalRevealEffects.apply(gloryService, args);
      };

      await verdictService.processDue();
      assert.equal((await db.query("select 1 from verdicts where source_id = $1", [duelIds[0]])).rowCount, 0);
      assert.equal((await db.query("select status from verdicts where source_id = $1", [duelIds[1]])).rows[0]?.status, "sealed");
      assert.equal((await db.query("select 1 from duel_official_results where duel_id = $1", [duelIds[1]])).rowCount, 0);
      assert.equal((await db.query("select status from verdicts where source_id = $1", [duelIds[2]])).rows[0]?.status, "revealed");

      duelsWithInternals.officialSnapshotInTransaction = originalSnapshot;
      gloryWithInternals.applyVerdictEffectsInTransaction = originalRevealEffects;
      await verdictService.processDue();
      await verdictService.processDue();
      for (const duelId of duelIds) {
        assert.equal((await db.query("select 1 from duel_official_results where duel_id = $1", [duelId])).rowCount, 1);
      }
      assert.equal((await db.query("select count(*)::int as count from notifications where recipient_id = $1 and event_key like 'duel-verdict:%'", [voter])).rows[0]?.count, 3);
      assert.equal((await db.query("select count(*)::int as count from (select recipient_id, event_key from notifications group by recipient_id, event_key having count(*) > 1) duplicates")).rows[0]?.count, 0);
    } finally {
      if (originalSnapshot) duelsWithInternals.officialSnapshotInTransaction = originalSnapshot;
      if (originalRevealEffects) gloryWithInternals.applyVerdictEffectsInTransaction = originalRevealEffects;
      clock = previousClock;
    }
  });
});
