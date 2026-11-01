export const MAX_IMAGE_BYTES = 10 * 1024 * 1024;
export const MAX_IMAGE_DIMENSION = 4096;
export const MAX_VIDEO_BYTES = 100 * 1024 * 1024;
export const MAX_VIDEO_DURATION_SECONDS = 60;
export const REFUSED_MEDIA_RETENTION_MS = 24 * 60 * 60 * 1000;

export const IMAGE_CONTENT_TYPES = ["image/jpeg", "image/png", "image/webp"] as const;
export const VIDEO_CONTENT_TYPES = ["video/mp4", "video/quicktime"] as const;

export type MediaType = "image" | "video";
export type MediaStatus =
  | "uploading"
  | "queued"
  | "processing"
  | "pending_moderation"
  | "ready"
  | "rejected"
  | "failed"
  | "expired";

export interface NewMediaInput {
  id: string;
  ownerId: string;
  idempotencyKey: string;
  mediaType: MediaType;
  contentType: string;
  sizeBytes: number;
  sourceKey: string;
  deleteAfter: Date;
}

export interface ProbedMedia {
  mediaType: MediaType;
  contentType: string;
  width: number;
  height: number;
  durationSeconds: number | null;
}

export function validateMediaUpload(input: {
  mediaType: string;
  contentType: string;
  sizeBytes: number;
}): input is { mediaType: MediaType; contentType: string; sizeBytes: number } {
  if (!Number.isSafeInteger(input.sizeBytes) || input.sizeBytes <= 0) return false;
  if (input.mediaType === "image") {
    return IMAGE_CONTENT_TYPES.includes(input.contentType as (typeof IMAGE_CONTENT_TYPES)[number]) &&
      input.sizeBytes <= MAX_IMAGE_BYTES;
  }
  if (input.mediaType === "video") {
    return VIDEO_CONTENT_TYPES.includes(input.contentType as (typeof VIDEO_CONTENT_TYPES)[number]) &&
      input.sizeBytes <= MAX_VIDEO_BYTES;
  }
  return false;
}

export function validateProbedMedia(
  expectedType: MediaType,
  declaredContentType: string,
  probe: ProbedMedia,
): boolean {
  if (probe.mediaType !== expectedType || probe.width <= 0 || probe.height <= 0) return false;
  if (expectedType === "image") {
    return probe.width <= MAX_IMAGE_DIMENSION &&
      probe.height <= MAX_IMAGE_DIMENSION &&
      probe.durationSeconds === null &&
      IMAGE_CONTENT_TYPES.includes(probe.contentType as (typeof IMAGE_CONTENT_TYPES)[number]) &&
      declaredContentType === probe.contentType;
  }
  return VIDEO_CONTENT_TYPES.includes(declaredContentType as (typeof VIDEO_CONTENT_TYPES)[number]) &&
    VIDEO_CONTENT_TYPES.includes(probe.contentType as (typeof VIDEO_CONTENT_TYPES)[number]) &&
    declaredContentType === probe.contentType &&
    probe.durationSeconds !== null &&
    Number.isFinite(probe.durationSeconds) &&
    probe.durationSeconds > 0 &&
    probe.durationSeconds <= MAX_VIDEO_DURATION_SECONDS;
}

export function canTransitionMedia(from: MediaStatus, to: MediaStatus): boolean {
  const transitions: Record<MediaStatus, readonly MediaStatus[]> = {
    uploading: ["queued", "expired"],
    queued: ["processing", "expired"],
    processing: ["queued", "pending_moderation", "failed", "expired"],
    pending_moderation: ["ready", "rejected"],
    ready: ["expired"],
    rejected: ["expired"],
    failed: ["queued", "expired"],
    expired: [],
  };
  return transitions[from].includes(to);
}
