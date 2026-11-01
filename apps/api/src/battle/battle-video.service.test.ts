import assert from "node:assert/strict";
import { test } from "node:test";
import { ConflictException, ForbiddenException, NotFoundException } from "@nestjs/common";
import type { AuthenticatedIdentity } from "../auth/auth.service.ts";
import { BattleVideoService } from "./battle-video.service.ts";
import type { BattleVideoCredentials } from "./agora-video-provider.ts";

const creator = "creator-a";
const audience: AuthenticatedIdentity = {
  userId: "spectator",
  deviceId: "device",
  accountCreatedAt: new Date(0),
  accountVerified: true,
  roles: ["membre"],
};

function createService(status: string | null, creatorAId = creator, blocked = false) {
  const issued: BattleVideoCredentials[] = [];
  const video = new BattleVideoService(
    {
      async findVideoContext() {
        return status === null ? null : { creatorAId, creatorBId: "creator-b", status };
      },
    },
    {
      issue(credentials) {
        issued.push(credentials);
        return {
          appId: "public-app-id",
          channelName: credentials.battleId,
          userAccount: credentials.userId,
          token: "opaque-token",
          role: credentials.role,
          expiresAt: new Date(Date.now() + 300_000).toISOString(),
        };
      },
    },
    { async areBlocked() { return blocked; } },
  );
  return { service: video, issued };
}

test("émet un accès spectateur seulement pour une bataille active et un compte vérifié", async () => {
  const { service, issued } = createService("LIVE");
  const token = await service.issueAccess("battle-1", audience);
  assert.equal(token.role, "subscriber");
  assert.deepEqual(issued, [{ battleId: "battle-1", userId: "spectator", role: "subscriber" }]);
});

test("n’émet un accès de publication qu’au créateur vérifié de la bataille", async () => {
  const { service, issued } = createService("LIVE");
  const identity: AuthenticatedIdentity = { ...audience, userId: creator, roles: ["createur_verifie"] };
  const token = await service.issueAccess("battle-1", identity);
  assert.equal(token.role, "publisher");
  assert.deepEqual(issued, [{ battleId: "battle-1", userId: creator, role: "publisher" }]);
});

test("refuse les comptes non vérifiés, les créateurs non vérifiés et les batailles inconnues ou inactives", async () => {
  const { service } = createService("LIVE");
  await assert.rejects(service.issueAccess("battle-1", { ...audience, accountVerified: false }), ForbiddenException);
  await assert.rejects(service.issueAccess("battle-1", { ...audience, userId: creator }), ForbiddenException);

  const missing = createService(null).service;
  await assert.rejects(missing.issueAccess("battle-1", audience), NotFoundException);

  const scheduled = createService("SCHEDULED").service;
  await assert.rejects(scheduled.issueAccess("battle-1", audience), ConflictException);
});

test("refuse un accès vidéo si le spectateur est bloqué par un créateur de la bataille", async () => {
  const { service, issued } = createService("LIVE", creator, true);
  await assert.rejects(service.issueAccess("battle-1", audience), NotFoundException);
  assert.deepEqual(issued, []);
});
