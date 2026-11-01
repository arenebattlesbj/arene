import assert from "node:assert/strict";
import { test } from "node:test";
import { ServiceUnavailableException } from "@nestjs/common";
import type { AppConfig } from "../config.ts";
import { AgoraVideoProvider } from "./agora-video-provider.ts";

const appId = "a1".repeat(16);
const certificate = "b2".repeat(16);

function config(overrides: Partial<AppConfig> = {}): AppConfig {
  return {
    port: 0,
    databaseUrl: "",
    databaseSchema: "public",
    redisUrl: "",
    regieToken: "",
    devIdentity: false,
    tickMs: 0,
    nodeEnv: "test",
    jwtSecret: "",
    googleClientIds: [],
    facebookAppId: "",
    facebookAppSecret: "",
    agoraAppId: appId,
    agoraAppCertificate: certificate,
    ...overrides,
  };
}

test("crée un jeton RTC temporaire sans retourner le certificat", () => {
  const now = new Date();
  const provider = new AgoraVideoProvider(config(), { now: () => now });
  const result = provider.issue({ battleId: "battle-uuid", userId: "account-uuid", role: "publisher" });

  assert.equal(result.appId, appId);
  assert.equal(result.channelName, "battle-uuid");
  assert.equal(result.userAccount, "account-uuid");
  assert.equal(result.role, "publisher");
  assert.equal(result.expiresAt, new Date(Math.floor(now.getTime() / 1000) * 1000 + 300_000).toISOString());
  assert.ok(result.token.startsWith("007"));
  assert.ok(!("appCertificate" in result));
});

test("refuse de générer un jeton spectateur sans autorisation Agora explicitement activée", () => {
  const provider = new AgoraVideoProvider(config(), { now: () => new Date() });
  assert.throws(
    () => provider.issue({ battleId: "battle-uuid", userId: "account-uuid", role: "subscriber" }),
    ServiceUnavailableException,
  );
});
