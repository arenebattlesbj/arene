import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { describe, it } from "node:test";
import { RedisRateLimitStore } from "./rate-limit.ts";

const redisUrl = process.env.REDIS_URL_TEST;

describe("limitation de fréquence Redis", { skip: redisUrl ? false : "REDIS_URL_TEST absent" }, () => {
  it("compte atomiquement les appels concurrents et expire la fenêtre", async () => {
    const store = new RedisRateLimitStore(redisUrl!);
    const key = `test:rate-limit:${randomUUID()}`;
    try {
      const attempts = await Promise.all(
        Array.from({ length: 20 }, () => store.consume(key, 10, 150)),
      );
      assert.equal(attempts.filter(Boolean).length, 10);
      assert.equal(attempts.filter((allowed) => !allowed).length, 10);

      await new Promise((resolve) => setTimeout(resolve, 200));
      assert.equal(await store.consume(key, 10, 150), true);
    } finally {
      await store.close();
    }
  });
});
