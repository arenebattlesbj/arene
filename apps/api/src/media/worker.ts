import { UnrecoverableError, Worker } from "bullmq";
import { Redis } from "ioredis";
import { createPool } from "../db/database.ts";
import { loadConfig } from "../config.ts";
import { MEDIA_QUEUE_NAME } from "./media.queue.ts";
import { MediaRepository } from "./media.repository.ts";
import { InvalidMediaError, isInvalidMediaError, processMediaFiles } from "./media.processor.ts";
import { withProcessingLease } from "./media.lease.ts";
import { S3MediaStorage } from "./media.storage.ts";

const config = loadConfig();
const pool = createPool(config);
const repository = new MediaRepository(pool);
const storage = new S3MediaStorage(config);
const connection = new Redis(config.redisUrl, { maxRetriesPerRequest: null, enableOfflineQueue: false });
connection.on("error", (error: Error) => {
  console.error("Redis du worker média indisponible.", error.message);
});

const worker = new Worker<{ mediaId: string }>(
  MEDIA_QUEUE_NAME,
  async (job) => {
    const media = await repository.beginProcessing(job.data.mediaId);
    if (!media) return;
    const leaseToken = media.processingLeaseToken;
    if (!leaseToken) throw new Error("Le bail de traitement du média est absent.");
    if (!media.sourceKey) {
      await repository.failProcessing(media.id, false, leaseToken);
      throw new UnrecoverableError("La clé du fichier source est absente.");
    }

    try {
      const output = await withProcessingLease(
        () => repository.renewProcessingLease(media.id, leaseToken),
        () => processMediaFiles(media, storage),
      );
      await repository.completeProcessing(media.id, leaseToken, output);
    } catch (error) {
      const attempts = job.opts.attempts ?? 1;
      const retry = !isInvalidMediaError(error) && job.attemptsMade + 1 < attempts;
      await repository.failProcessing(media.id, retry, leaseToken);
      if (isInvalidMediaError(error)) {
        const message = error instanceof InvalidMediaError ? error.message : "Le média est invalide et son nettoyage a échoué.";
        throw new UnrecoverableError(message);
      }
      throw error;
    }
  },
  { connection },
);

worker.on("error", (error) => {
  console.error("Erreur du worker média.", error);
});
worker.on("failed", (job, error) => {
  console.error(`Échec du traitement média ${job?.data.mediaId ?? "inconnu"}.`, error);
});

async function cleanupExpiredMedia(): Promise<void> {
  for (;;) {
    const expired = await repository.expired(new Date());
    if (expired.length === 0) break;
    for (const media of expired) {
      const keys = [media.sourceKey, ...Object.values(media.variantKeys)].filter(
        (key): key is string => key !== null,
      );
      for (const key of keys) await storage.delete(key);
      await repository.markExpired(media.id, new Date());
    }
  }
  for (;;) {
    const readySources = await repository.readySourcesToDelete(new Date());
    if (readySources.length === 0) return;
    for (const media of readySources) {
      await storage.delete(media.sourceKey);
      await repository.clearReadySource(media.id, media.sourceKey, new Date());
    }
  }
}

await cleanupExpiredMedia();
const cleanupTimer = setInterval(() => {
  void cleanupExpiredMedia().catch((error: unknown) => {
    console.error("Le nettoyage des médias expirés a échoué.", error);
  });
}, 60 * 60 * 1000);
console.log("Worker média prêt.");

let closing: Promise<void> | undefined;
async function shutdown(): Promise<void> {
  if (closing) return closing;
  clearInterval(cleanupTimer);
  closing = (async () => {
    await worker.close();
    await connection.quit();
    storage.onApplicationShutdown();
    await pool.end();
  })();
  return closing;
}

process.once("SIGINT", () => {
  void shutdown().catch((error: unknown) => {
    console.error("Arrêt du worker média en erreur.", error);
    process.exitCode = 1;
  });
});
process.once("SIGTERM", () => {
  void shutdown().catch((error: unknown) => {
    console.error("Arrêt du worker média en erreur.", error);
    process.exitCode = 1;
  });
});
