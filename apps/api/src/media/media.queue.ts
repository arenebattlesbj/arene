import { Queue } from "bullmq";
import { Inject, Injectable, ServiceUnavailableException, type OnApplicationShutdown } from "@nestjs/common";
import { Redis } from "ioredis";
import { CONFIG, type AppConfig } from "../config.ts";

export const MEDIA_QUEUE = Symbol("MEDIA_QUEUE");
export const MEDIA_QUEUE_NAME = "arene-media";

export interface MediaQueue {
  enqueue(mediaId: string): Promise<void>;
  close(): Promise<void>;
}

@Injectable()
export class BullMediaQueue implements MediaQueue {
  private readonly redis: Redis;
  private readonly queue: Queue<{ mediaId: string }>;

  constructor(@Inject(CONFIG) config: AppConfig) {
    this.redis = new Redis(config.redisUrl, { maxRetriesPerRequest: null, enableOfflineQueue: false });
    this.redis.on("error", (error: Error) => {
      console.error("Redis de la file média indisponible.", error.message);
    });
    this.queue = new Queue<{ mediaId: string }>(MEDIA_QUEUE_NAME, { connection: this.redis });
  }

  async enqueue(mediaId: string): Promise<void> {
    try {
      await this.queue.add("process-media", { mediaId }, {
        jobId: `media-${mediaId}`,
        attempts: 3,
        backoff: { type: "exponential", delay: 5_000 },
        removeOnComplete: 100,
        removeOnFail: 500,
      });
    } catch (error) {
      throw new ServiceUnavailableException("La file de traitement des médias est indisponible.", { cause: error });
    }
  }

  async close(): Promise<void> {
    await this.queue.close();
    this.redis.disconnect();
  }
}

@Injectable()
export class InMemoryMediaQueue implements MediaQueue {
  readonly jobs: string[] = [];

  async enqueue(mediaId: string): Promise<void> {
    if (!this.jobs.includes(mediaId)) this.jobs.push(mediaId);
  }

  async close(): Promise<void> {}
}

@Injectable()
export class MediaQueueShutdown implements OnApplicationShutdown {
  private readonly queue: MediaQueue;

  constructor(@Inject(MEDIA_QUEUE) queue: MediaQueue) {
    this.queue = queue;
  }

  async onApplicationShutdown(): Promise<void> {
    await this.queue.close();
  }
}
