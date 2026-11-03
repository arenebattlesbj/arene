import assert from "node:assert/strict";
import { execFile as execFileCallback } from "node:child_process";
import { copyFile, mkdtemp, rm, stat } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { promisify } from "node:util";
import { test } from "node:test";
import type { MediaAsset } from "./media.repository.ts";
import { InvalidMediaError, processMediaFiles } from "./media.processor.ts";
import type { MediaStorage, StoredObjectMetadata } from "./media.storage.ts";

const execFile = promisify(execFileCallback);

class FixtureMediaStorage implements MediaStorage {
  readonly uploaded = new Map<string, { sizeBytes: number; contentType: string }>();
  private readonly sourcePath: string;

  constructor(sourcePath: string) {
    this.sourcePath = sourcePath;
  }

  async createUploadUrl(): Promise<string> {
    return "https://storage.test/upload";
  }

  async head(): Promise<StoredObjectMetadata | null> {
    return null;
  }

  async download(_key: string, destination: string): Promise<void> {
    await copyFile(this.sourcePath, destination);
  }

  async upload(key: string, source: string, contentType: string): Promise<void> {
    this.uploaded.set(key, { sizeBytes: (await stat(source)).size, contentType });
  }

  async createReadUrl(key: string): Promise<string> {
    return `https://storage.test/read/${encodeURIComponent(key)}`;
  }

  async delete(key: string): Promise<void> {
    this.uploaded.delete(key);
  }
}

function mediaAsset(sourcePath: string, contentType: string, mediaType: "image" | "video"): MediaAsset {
  return {
    id: "123e4567-e89b-12d3-a456-426614174000",
    ownerId: "123e4567-e89b-12d3-a456-426614174001",
    idempotencyKey: "test-key-12345678",
    mediaType,
    declaredContentType: contentType,
    declaredSizeBytes: 0,
    sourceKey: sourcePath,
    variantKeys: {},
    status: "processing",
    width: null,
    height: null,
    durationSeconds: null,
    rejectionReason: null,
    deleteAfter: new Date(),
    createdAt: new Date(),
  };
}

async function createFixtureMedia(
  mediaType: "image" | "video",
  contentType: string,
  args: string[],
  fileName = mediaType === "image" ? "source.png" : "source.mp4",
): Promise<{ directory: string; media: MediaAsset; storage: FixtureMediaStorage }> {
  const directory = await mkdtemp(join(tmpdir(), "arene-media-test-"));
  const sourcePath = join(directory, fileName);
  await execFile("ffmpeg", ["-nostdin", "-v", "error", ...args, sourcePath], {
    timeout: 30_000,
    maxBuffer: 1_000_000,
  });
  const file = await stat(sourcePath);
  const media = mediaAsset(sourcePath, contentType, mediaType);
  media.declaredSizeBytes = file.size;
  return { directory, media, storage: new FixtureMediaStorage(sourcePath) };
}

test("le traitement photo produit l’image, la vignette et l’aperçu flou", async () => {
  const fixture = await createFixtureMedia("image", "image/png", [
    "-f", "lavfi", "-i", "color=c=red:s=64x48", "-frames:v", "1", "-threads", "1",
  ]);
  try {
    const result = await processMediaFiles(fixture.media, fixture.storage);
    assert.deepEqual(Object.keys(result.keys).sort(), ["image", "preview", "thumbnail"]);
    assert.equal(result.width, 64);
    assert.equal(result.height, 48);
    assert.ok([...fixture.storage.uploaded.values()].every((output) => output.contentType === "image/jpeg"));
    assert.ok([...fixture.storage.uploaded.values()].every((output) => output.sizeBytes > 0));
  } finally {
    await rm(fixture.directory, { recursive: true, force: true });
  }
});

test("une photo verticale de téléphone produit aussi son aperçu flou", async () => {
  // 720 x 1280 donne un aperçu de 27 x 48 : l'ancien flou (boxblur=8:5) dépassait la chrominance et échouait.
  const fixture = await createFixtureMedia("image", "image/jpeg", [
    "-f", "lavfi", "-i", "color=c=violet:s=720x1280", "-frames:v", "1", "-pix_fmt", "yuvj420p", "-threads", "1",
  ], "source.jpg");
  try {
    const result = await processMediaFiles(fixture.media, fixture.storage);
    assert.deepEqual(Object.keys(result.keys).sort(), ["image", "preview", "thumbnail"]);
    assert.equal(result.width, 720);
    assert.equal(result.height, 1280);
  } finally {
    await rm(fixture.directory, { recursive: true, force: true });
  }
});

test("le traitement vidéo produit les trois résolutions et deux aperçus", async () => {
  const fixture = await createFixtureMedia("video", "video/mp4", [
    "-f", "lavfi", "-i", "color=c=blue:s=160x120:r=12", "-t", "1",
    "-c:v", "libx264", "-threads", "1", "-pix_fmt", "yuv420p", "-movflags", "+faststart",
  ]);
  try {
    const result = await processMediaFiles(fixture.media, fixture.storage);
    assert.deepEqual(Object.keys(result.keys).sort(), ["360p", "540p", "720p", "preview", "thumbnail"]);
    assert.ok(["360p", "540p", "720p"].every((name) =>
      fixture.storage.uploaded.get(result.keys[name]!)?.contentType === "video/mp4",
    ));
    assert.ok([...fixture.storage.uploaded.values()].every((output) => output.sizeBytes > 0));
    assert.equal(result.durationSeconds, 1);
  } finally {
    await rm(fixture.directory, { recursive: true, force: true });
  }
});

test("le type déclaré qui ne correspond pas au fichier est rejeté avant transcodage", async () => {
  const fixture = await createFixtureMedia("image", "image/jpeg", [
    "-f", "lavfi", "-i", "color=c=green:s=64x48", "-frames:v", "1", "-threads", "1",
  ]);
  try {
    await assert.rejects(processMediaFiles(fixture.media, fixture.storage), InvalidMediaError);
    assert.equal(fixture.storage.uploaded.size, 0);
  } finally {
    await rm(fixture.directory, { recursive: true, force: true });
  }
});
