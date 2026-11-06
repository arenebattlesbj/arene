import assert from "node:assert/strict";
import { test } from "node:test";
import {
  decryptPushToken,
  categoriesForFilter,
  encryptPushToken,
  hashPushToken,
  isNotificationCategory,
  isNotificationRouteType,
} from "./notifications.ts";

const key = Buffer.alloc(32, 7).toString("base64");

test("les jetons push sont chiffrés avec un nonce unique et récupérables", () => {
  const token = "fcm-registration-token-that-must-not-be-returned";
  const first = encryptPushToken(token, key);
  const second = encryptPushToken(token, key);

  assert.notEqual(first, second);
  assert.equal(decryptPushToken(first, key), token);
  assert.equal(hashPushToken(token).length, 64);
});

test("un jeton altéré ou une clé de taille incorrecte ne sont pas acceptés", () => {
  const encrypted = encryptPushToken("secret", key);
  const [nonce, tag, body] = encrypted.split(".");
  assert.ok(nonce && tag && body);

  const alteredBody = `${body.startsWith("A") ? "B" : "A"}${body.slice(1)}`;
  assert.throws(() => decryptPushToken(`${nonce}.${tag}.${alteredBody}`, key));
  assert.throws(() => encryptPushToken("secret", Buffer.alloc(16).toString("base64")));
});

test("les catégories de notification sont fermées", () => {
  assert.equal(isNotificationCategory("duel_verdict"), true);
  assert.equal(isNotificationCategory("payment"), false);
});

test("les filtres de la boîte regroupent les catégories serveur", () => {
  assert.deepEqual(categoriesForFilter("duels"), ["duel_verdict", "decisive_vote"]);
  assert.deepEqual(categoriesForFilter("communities"), ["challenge", "follow", "comment"]);
  assert.deepEqual(categoriesForFilter("system"), ["badge", "live", "moderation"]);
  assert.equal(categoriesForFilter("all"), null);
});

test("la notification quotidienne ouvre la page des verdicts du jour", () => {
  assert.equal(isNotificationRouteType("verdict_today"), true);
  assert.equal(isNotificationRouteType("jury_invitation"), true);
  assert.equal(isNotificationRouteType("challenge"), true);
  assert.equal(isNotificationRouteType("challenge_results"), false);
  assert.equal(isNotificationRouteType("unknown"), false);
});
