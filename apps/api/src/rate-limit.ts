import { HttpException, HttpStatus, Injectable, Logger, ServiceUnavailableException } from "@nestjs/common";
import { Redis } from "ioredis";

export const RATE_LIMIT_STORE = Symbol("RATE_LIMIT_STORE");

export interface RateLimitStore {
  consume(key: string, limit: number, windowMs: number): Promise<boolean>;
  reset?(): Promise<void>;
  close?(): Promise<void>;
}

const INCREMENT_SCRIPT = `
local count = redis.call('INCR', KEYS[1])
if count == 1 then
  redis.call('PEXPIRE', KEYS[1], ARGV[1])
end
return count
`;

@Injectable()
export class RedisRateLimitStore implements RateLimitStore {
  private readonly redis: Redis;
  private connection?: Promise<void>;

  constructor(redisUrl: string) {
    this.redis = new Redis(redisUrl, {
      lazyConnect: true,
      enableOfflineQueue: false,
      maxRetriesPerRequest: 1,
      connectTimeout: 1_000,
      retryStrategy: () => null,
    });
    this.redis.on("error", (error: Error) => {
      Logger.error("Redis indisponible.", error.stack, RedisRateLimitStore.name);
    });
  }

  async consume(key: string, limit: number, windowMs: number): Promise<boolean> {
    try {
      await this.connect();
      const count = await this.redis.eval(INCREMENT_SCRIPT, 1, key, windowMs);
      return typeof count === "number" && count <= limit;
    } catch (error) {
      throw new ServiceUnavailableException(
        "Le service de protection contre les abus est indisponible. Réessaie plus tard.",
        { cause: error },
      );
    }
  }

  async close(): Promise<void> {
    this.redis.disconnect();
  }

  private connect(): Promise<void> {
    if (this.redis.status === "ready") {
      return Promise.resolve();
    }

    this.connection ??= this.redis.connect().catch((error: unknown) => {
      this.connection = undefined;
      throw error;
    });
    return this.connection;
  }
}

@Injectable()
export class InMemoryRateLimitStore implements RateLimitStore {
  private readonly windows = new Map<string, { count: number; expiresAt: number }>();
  private readonly now: () => number;

  constructor(now: () => number = Date.now) {
    this.now = now;
  }

  async consume(key: string, limit: number, windowMs: number): Promise<boolean> {
    const now = this.now();
    const current = this.windows.get(key);
    if (!current || current.expiresAt <= now) {
      this.windows.set(key, { count: 1, expiresAt: now + windowMs });
      return true;
    }
    current.count += 1;
    return current.count <= limit;
  }

  async reset(): Promise<void> {
    this.windows.clear();
  }
}

export function rateLimitExceeded(message = "Trop de requêtes. Réessaie dans une minute."): HttpException {
  return new HttpException(message, HttpStatus.TOO_MANY_REQUESTS);
}
