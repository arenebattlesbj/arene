import { execFile as execFileCallback } from "node:child_process";
import { mkdtemp, open, rm, stat } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { promisify } from "node:util";
import type { MediaAsset } from "./media.repository.ts";
import {
  MAX_IMAGE_BYTES,
  MAX_VIDEO_BYTES,
  MAX_VIDEO_DURATION_SECONDS,
  validateProbedMedia,
  type ProbedMedia,
} from "./media.ts";
import type { MediaStorage } from "./media.storage.ts";

const execFile = promisify(execFileCallback);
const MAX_PROCESSING_TIME_MS = 120_000;

export class InvalidMediaError extends Error {}

export function isInvalidMediaError(error: unknown): boolean {
  if (error instanceof InvalidMediaError) return true;
  return error instanceof AggregateError && error.errors.some(isInvalidMediaError);
}

export interface ProcessedMediaOutput {
  keys: Record<string, string>;
  width: number;
  height: number;
  durationSeconds: number | null;
}

export async function processMediaFiles(media: MediaAsset, storage: MediaStorage): Promise<ProcessedMediaOutput> {
  if (!media.sourceKey) throw new Error("La clé du fichier source est absente.");
  const directory = await mkdtemp(join(tmpdir(), "arene-media-"));
  const inputPath = join(directory, "source");
  const outputFiles: Array<{ name: string; path: string; contentType: string }> = [];
  const uploadedKeys: string[] = [];
  try {
    await storage.download(media.sourceKey, inputPath);
    const file = await stat(inputPath);
    const maximumBytes = media.mediaType === "image" ? MAX_IMAGE_BYTES : MAX_VIDEO_BYTES;
    if (file.size !== media.declaredSizeBytes || file.size > maximumBytes) {
      throw new InvalidMediaError("La taille du fichier source ne correspond pas à l’envoi déclaré.");
    }

    const probe = await probeMedia(inputPath, media.mediaType);
    if (!validateProbedMedia(media.mediaType, media.declaredContentType, probe)) {
      throw new InvalidMediaError("Le contenu réel du fichier ne correspond pas à un média autorisé.");
    }

    if (media.mediaType === "image") {
      outputFiles.push(
        { name: "image", path: join(directory, "image.jpg"), contentType: "image/jpeg" },
        { name: "thumbnail", path: join(directory, "thumbnail.jpg"), contentType: "image/jpeg" },
        { name: "preview", path: join(directory, "preview.jpg"), contentType: "image/jpeg" },
      );
      await createImageOutputs(inputPath, outputFiles);
    } else {
      outputFiles.push(
        { name: "360p", path: join(directory, "360p.mp4"), contentType: "video/mp4" },
        { name: "540p", path: join(directory, "540p.mp4"), contentType: "video/mp4" },
        { name: "720p", path: join(directory, "720p.mp4"), contentType: "video/mp4" },
        { name: "thumbnail", path: join(directory, "thumbnail.jpg"), contentType: "image/jpeg" },
        { name: "preview", path: join(directory, "preview.jpg"), contentType: "image/jpeg" },
      );
      await createVideoOutputs(inputPath, outputFiles, probe.durationSeconds ?? 0);
    }

    const keys: Record<string, string> = {};
    for (const output of outputFiles) {
      const key = `processed/${media.id}/${output.name}`;
      await storage.upload(key, output.path, output.contentType);
      keys[output.name] = key;
      uploadedKeys.push(key);
    }
    return {
      keys,
      width: probe.width,
      height: probe.height,
      durationSeconds: probe.durationSeconds,
    };
  } catch (error) {
    const cleanupResults = await Promise.allSettled(uploadedKeys.map((key) => storage.delete(key)));
    const cleanupErrors = cleanupResults
      .filter((result): result is PromiseRejectedResult => result.status === "rejected")
      .map((result) => result.reason);
    if (cleanupErrors.length > 0) {
      throw new AggregateError([error, ...cleanupErrors], "Le traitement média et son nettoyage ont échoué.");
    }
    throw error;
  } finally {
    await rm(directory, { recursive: true, force: true });
  }
}

async function probeMedia(inputPath: string, type: MediaAsset["mediaType"]): Promise<ProbedMedia> {
  let output: string;
  try {
    const result = await execFile(
      "ffprobe",
      [
        "-v", "error",
        "-protocol_whitelist", "file,pipe",
        "-show_entries", "format=format_name,duration:stream=codec_type,codec_name,width,height",
        "-of", "json",
        inputPath,
      ],
      { timeout: 15_000, maxBuffer: 1_000_000 },
    );
    output = result.stdout;
  } catch (error) {
    throw new InvalidMediaError("Le fichier média est illisible ou son format est invalide.", { cause: error });
  }

  let parsed: {
    format?: { format_name?: string; duration?: string };
    streams?: Array<{ codec_type?: string; codec_name?: string; width?: number; height?: number }>;
  };
  try {
    parsed = JSON.parse(output) as typeof parsed;
  } catch (error) {
    throw new InvalidMediaError("Les métadonnées du média sont illisibles.", { cause: error });
  }
  const videoStream = parsed.streams?.find((stream) => stream.codec_type === "video");
  if (!videoStream?.width || !videoStream.height || !videoStream.codec_name) {
    throw new InvalidMediaError("Le fichier ne contient pas de piste média exploitable.");
  }
  const formatNames = parsed.format?.format_name?.split(",") ?? [];
  const duration = Number(parsed.format?.duration);
  const durationSeconds = Number.isFinite(duration) && duration > 0 ? duration : null;

  if (type === "image") {
    const imageContentType =
      videoStream.codec_name === "mjpeg" ? "image/jpeg" :
      videoStream.codec_name === "png" ? "image/png" :
      videoStream.codec_name === "webp" ? "image/webp" :
      "";
    return { mediaType: "image", contentType: imageContentType, width: videoStream.width, height: videoStream.height, durationSeconds: null };
  }
  const isVideoContainer = formatNames.some((name) =>
    ["mov", "mp4", "m4a", "3gp", "3g2", "mj2"].includes(name),
  );
  const containerContentType = isVideoContainer ? await detectVideoContentType(inputPath, formatNames) : "";
  return {
    mediaType: isVideoContainer ? "video" : "image",
    contentType: containerContentType,
    width: videoStream.width,
    height: videoStream.height,
    durationSeconds,
  };
}

async function detectVideoContentType(inputPath: string, formatNames: string[]): Promise<string> {
  const file = await open(inputPath, "r");
  try {
    const header = Buffer.alloc(12);
    const { bytesRead } = await file.read(header, 0, header.length, 0);
    if (bytesRead >= 12 && header.toString("ascii", 4, 8) === "ftyp") {
      return header.toString("ascii", 8, 12) === "qt  " ? "video/quicktime" : "video/mp4";
    }
  } finally {
    await file.close();
  }
  return formatNames.includes("mov") ? "video/quicktime" : "";
}

async function createImageOutputs(
  inputPath: string,
  outputs: Array<{ name: string; path: string; contentType: string }>,
): Promise<void> {
  await runFfmpeg([
    "-i", inputPath, "-frames:v", "1",
    "-vf", "scale=w='min(1080,iw)':h='min(1080,ih)':force_original_aspect_ratio=decrease",
    "-q:v", "3", outputs[0]!.path,
  ]);
  await runFfmpeg([
    "-i", inputPath, "-frames:v", "1",
    "-vf", "scale=w='min(640,iw)':h='min(640,ih)':force_original_aspect_ratio=decrease",
    "-q:v", "5", outputs[1]!.path,
  ]);
  await runFfmpeg([
    "-i", inputPath, "-frames:v", "1",
    "-vf", "scale=w='min(48,iw)':h='min(48,ih)':force_original_aspect_ratio=decrease,gblur=sigma=6",
    "-q:v", "8", outputs[2]!.path,
  ]);
}

async function createVideoOutputs(
  inputPath: string,
  outputs: Array<{ name: string; path: string; contentType: string }>,
  durationSeconds: number,
): Promise<void> {
  for (const height of [360, 540, 720]) {
    const output = outputs.find((item) => item.name === `${height}p`)!;
    await runFfmpeg([
      "-i", inputPath,
      "-map", "0:v:0",
      "-map", "0:a:0?",
      "-vf", `scale=w='if(gte(iw,ih),min(iw,${height}),-2)':h='if(gte(iw,ih),-2,min(ih,${height}))'`,
      "-c:v", "libx264", "-preset", "veryfast", "-crf", "26", "-threads", "1",
      "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "96k",
      "-movflags", "+faststart", "-t", String(MAX_VIDEO_DURATION_SECONDS), output.path,
    ]);
  }
  const thumbnail = outputs.find((item) => item.name === "thumbnail")!;
  const preview = outputs.find((item) => item.name === "preview")!;
  const seek = String(Math.min(1, durationSeconds / 2));
  await runFfmpeg(["-ss", seek, "-i", inputPath, "-frames:v", "1", "-vf", "scale=w='min(640,iw)':h='min(640,ih)':force_original_aspect_ratio=decrease", "-q:v", "5", thumbnail.path]);
  await runFfmpeg(["-ss", seek, "-i", inputPath, "-frames:v", "1", "-vf", "scale=w='min(48,iw)':h='min(48,ih)':force_original_aspect_ratio=decrease,gblur=sigma=6", "-q:v", "8", preview.path]);
}

async function runFfmpeg(args: string[]): Promise<void> {
  try {
    await execFile("ffmpeg", ["-nostdin", "-v", "error", "-protocol_whitelist", "file,pipe", ...args], {
      timeout: MAX_PROCESSING_TIME_MS,
      maxBuffer: 1_000_000,
    });
  } catch (error) {
    throw new Error("Le traitement FFmpeg du média a échoué.", { cause: error });
  }
}
