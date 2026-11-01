import assert from "node:assert/strict";
import { test } from "node:test";
import { ServiceUnavailableException } from "@nestjs/common";
import { InMemoryRateLimitStore, RedisRateLimitStore } from "./rate-limit.ts";

test("la limite mémoire de test compte les appels concurrents et ouvre une nouvelle fenêtre", async () => {
  let now = 1_000;
  const store = new InMemoryRateLimitStore(() => now);
  const results = await Promise.all(Array.from({ length: 12 }, () => store.consume("auth:ip", 10, 60_000)));
  assert.equal(results.filter(Boolean).length, 10);
  assert.equal(results.filter((allowed) => !allowed).length, 2);

  now += 60_000;
  assert.equal(await store.consume("auth:ip", 10, 60_000), true);
});

test("une panne Redis est refusée explicitement au lieu de désactiver la limite", async () => {
  const store = new RedisRateLimitStore("redis://127.0.0.1:1");
  try {
    await assert.rejects(store.consume("auth:ip", 10, 60_000), (error: unknown) => {
      return error instanceof ServiceUnavailableException && error.getStatus() === 503;
    });
  } finally {
    await store.close();
  }
});
