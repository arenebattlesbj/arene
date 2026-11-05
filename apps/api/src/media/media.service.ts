import {
  BadRequestException,
  ConflictException,
  Inject,
  Injectable,
  NotFoundException,
  ServiceUnavailableException,
} from "@nestjs/common";
import { randomUUID } from "node:crypto";
import { CONFIG, type AppConfig } from "../config.ts";
import {
  MAX_IMAGE_BYTES,
  MAX_VIDEO_BYTES,
  REFUSED_MEDIA_RETENTION_MS,
  canTransitionMedia,
  validateMediaUpload,
  type MediaType,
} from "./media.ts";
import { MediaRepository, type MediaAsset } from "./media.repository.ts";
import { MEDIA_QUEUE, type MediaQueue } from "./media.queue.ts";
import { MEDIA_STORAGE, type MediaStorage } from "./media.storage.ts";
import { InvalidMediaError, isInvalidMediaError, processMediaFiles } from "./media.processor.ts";
import { withProcessingLease } from "./media.lease.ts";

const READ_URL_TTL_SECONDS = 300;
const APPROVED_READ_URL_TTL_SECONDS = 3600;
const MAX_IDEMPOTENCY_KEY_LENGTH = 128;
const MAX_REJECTION_REASON_LENGTH = 500;

export interface CreateMediaInput {
  ownerId: string;
  idempotencyKey: string;
  mediaType: MediaType;
  contentType: string;
  sizeBytes: number;
}

@Injectable()
export class MediaService {
  private readonly repository: MediaRepository;
  private readonly storage: MediaStorage;
  private readonly queue: MediaQueue;
  private readonly config: AppConfig;

  constructor(
    repository: MediaRepository,
    @Inject(MEDIA_STORAGE) storage: MediaStorage,
    @Inject(MEDIA_QUEUE) queue: MediaQueue,
    @Inject(CONFIG) config: AppConfig,
  ) {
    this.repository = repository;
    this.storage = storage;
    this.queue = queue;
    this.config = config;
  }

  async createUpload(input: CreateMediaInput) {
    const idempotencyKey = input.idempotencyKey.trim();
    if (idempotencyKey.length < 8 || idempotencyKey.length > MAX_IDEMPOTENCY_KEY_LENGTH) {
      throw new BadRequestException("La clé d’idempotence doit contenir de 8 à 128 caractères.");
    }
    const sizeLimit = input.mediaType === "image" ? MAX_IMAGE_BYTES : MAX_VIDEO_BYTES;
    if (!validateMediaUpload(input)) {
      throw new BadRequestException(
        `Format ou taille invalide. Les images sont limitées à ${formatMb(MAX_IMAGE_BYTES)} Mo et les vidéos à ${formatMb(sizeLimit)} Mo.`,
      );
    }

    const id = randomUUID();
    const sourceKey = `originals/${id}/source`;
    const media = await this.repository.createOrGet({
      id,
      ownerId: input.ownerId,
      idempotencyKey,
      mediaType: input.mediaType,
      contentType: input.contentType,
      sizeBytes: input.sizeBytes,
      sourceKey,
      deleteAfter: new Date(Date.now() + REFUSED_MEDIA_RETENTION_MS),
    });
    if (
      media.mediaType !== input.mediaType ||
      media.declaredContentType !== input.contentType ||
      media.declaredSizeBytes !== input.sizeBytes
    ) {
      throw new ConflictException("Cette clé d’envoi a déjà été utilisée avec d’autres données.");
    }
    if (media.status !== "uploading" || !media.sourceKey) {
      throw new ConflictException("Cet envoi n’est plus ouvert.");
    }

    const expiresInSeconds = this.config.mediaUploadUrlTtlSeconds ?? 900;
    if (!Number.isInteger(expiresInSeconds) || expiresInSeconds < 60 || expiresInSeconds > 900) {
      throw new ServiceUnavailableException("La durée du lien de dépôt média doit être entre 60 et 900 secondes.");
    }
    const uploadUrl = await this.storage.createUploadUrl(
      media.sourceKey,
      media.declaredContentType,
      media.declaredSizeBytes,
      expiresInSeconds,
    );
    return {
      mediaId: media.id,
      status: media.status,
      uploadUrl,
      headers: { "content-type": media.declaredContentType },
      expiresInSeconds,
    };
  }

  async completeUpload(ownerId: string, id: string) {
    const media = await this.ownedMedia(ownerId, id);
    if (media.status === "uploading") {
      if (!media.sourceKey) throw new ConflictException("La clé du fichier source est absente.");
      const stored = await this.storage.head(media.sourceKey);
      if (!stored) throw new ConflictException("Le fichier n’est pas encore présent dans le stockage.");
      if (stored.sizeBytes !== media.declaredSizeBytes || stored.contentType !== media.declaredContentType) {
        await this.repository.rejectUpload(media.id);
        throw new BadRequestException("Le fichier reçu ne correspond pas à la taille et au type déclarés.");
      }
      await this.repository.queue(media.id);
    }

    const queued = await this.repository.find(media.id);
    if (!queued) throw new NotFoundException("Ce média est introuvable.");
    if (queued.status === "queued") await this.queue.enqueue(queued.id);
    return { mediaId: queued.id, status: queued.status };
  }

  async status(ownerId: string, id: string) {
    const media = await this.ownedMedia(ownerId, id);
    const result = publicMediaStatus(media);
    if (media.status === "ready") {
      result.variants = await this.signedVariants(
        media.variantKeys,
        media.mediaType,
        APPROVED_READ_URL_TTL_SECONDS,
      );
    }
    return result;
  }

  async requireOwned(ownerId: string, ids: string[]): Promise<void> {
    const assets = await this.repository.findMany(ids);
    if (assets.length !== ids.length || assets.some((asset) => asset.ownerId !== ownerId)) {
      throw new BadRequestException("Chaque média doit appartenir à l’auteur.");
    }
  }

  async ownedVariants(ownerId: string, ids: string[]) {
    const found = await this.repository.findMany(ids);
    const byId = new Map(found.map((asset) => [asset.id, asset]));
    const assets = ids.map((id) => byId.get(id));
    return Promise.all(assets.map(async (asset) => {
      if (!asset || asset.ownerId !== ownerId || asset.status === "rejected" || asset.status === "failed" || asset.status === "expired") return null;
      return {
        mediaId: asset.id,
        mediaType: asset.mediaType,
        width: asset.width,
        height: asset.height,
        durationSeconds: asset.durationSeconds,
        variants: await this.signedVariants(asset.variantKeys, asset.mediaType),
      };
    }));
  }

  async requireApprovedOwned(ownerId: string, ids: string[]): Promise<void> {
    const assets = await this.repository.findMany(ids);
    if (assets.length !== ids.length || assets.some((asset) => asset.ownerId !== ownerId || asset.status !== "ready")) {
      throw new BadRequestException("Chaque média doit appartenir à l’auteur et avoir été approuvé.");
    }
  }

  async requireOwnedReadyOrPendingModeration(ownerId: string, ids: string[]): Promise<void> {
    const assets = await this.repository.findMany(ids);
    if (
      assets.length !== ids.length ||
      assets.some(
        (asset) =>
          asset.ownerId !== ownerId ||
          asset.mediaType !== "image" ||
          !["ready", "pending_moderation"].includes(asset.status),
      )
    ) {
      throw new BadRequestException("La photo doit appartenir à l’auteur et être disponible pour modération.");
    }
  }

  async approvedVariants(ids: string[]) {
    const variants = await this.displayVariants(ids);
    if (variants.some((asset) => asset === null)) {
      throw new ServiceUnavailableException("Un média approuvé n’est plus disponible.");
    }
    return variants.filter((asset): asset is NonNullable<typeof asset> => asset !== null);
  }

  async displayVariants(ids: string[]) {
    const found = await this.repository.findMany(ids);
    const byId = new Map(found.map((asset) => [asset.id, asset]));
    const assets = ids.map((id) => byId.get(id));
    return Promise.all(assets.map(async (asset) => {
      if (!asset || asset.status !== "ready") return null;
      return {
        mediaId: asset.id,
        mediaType: asset.mediaType,
        width: asset.width,
        height: asset.height,
        durationSeconds: asset.durationSeconds,
        variants: await this.signedVariants(
          asset.variantKeys,
          asset.mediaType,
          APPROVED_READ_URL_TTL_SECONDS,
        ),
      };
    }));
  }

  async moderationQueue(cursorInput: string | undefined, limitInput = 20) {
    if (!Number.isSafeInteger(limitInput) || limitInput < 1) throw new BadRequestException("La taille de page est invalide.");
    const limit = Math.min(limitInput, 50);
    const cursor = decodeMediaCursor(cursorInput);
    if (cursorInput && !cursor) throw new BadRequestException("Le curseur de pagination est invalide.");
    const rows = await this.repository.moderationQueue(limit + 1, cursor);
    const hasMore = rows.length > limit;
    const items = rows.slice(0, limit);
    const last = items.at(-1);
    return { items, nextCursor: hasMore && last ? encodeMediaCursor({ createdAt: last.createdAt, id: last.id }) : null };
  }

  async approvedCreatorMedia(ownerId: string, cursorInput: string | undefined, limitInput = 20) {
    if (!Number.isSafeInteger(limitInput) || limitInput < 1) throw new BadRequestException("La taille de page est invalide.");
    const limit = Math.min(limitInput, 50);
    const cursor = decodeMediaCursor(cursorInput);
    if (cursorInput && !cursor) throw new BadRequestException("Le curseur de pagination est invalide.");
    const rows = await this.repository.approvedByOwner(ownerId, limit + 1, cursor);
    const items = await Promise.all(rows.slice(0, limit).map(async (media) => {
      const previewKey = media.mediaType === "image" ? media.variantKeys.image : media.variantKeys["360p"] ?? media.variantKeys.preview;
      if (!previewKey) throw new ServiceUnavailableException("L’aperçu du média approuvé n’est pas disponible.");
      return {
        id: media.id,
        mediaType: media.mediaType,
        width: media.width,
        height: media.height,
        durationSeconds: media.durationSeconds,
        previewUrl: await this.storage.createReadUrl(previewKey, READ_URL_TTL_SECONDS),
      };
    }));
    const last = rows.slice(0, limit).at(-1);
    return { items, nextCursor: rows.length > limit && last ? encodeMediaCursor({ createdAt: last.createdAt, id: last.id }) : null };
  }

  async moderationPreview(id: string) {
    const media = await this.requireMedia(id);
    if (media.status !== "pending_moderation") {
      throw new ConflictException("Ce média n’attend pas une décision de modération.");
    }
    const previewKey = media.mediaType === "image" ? media.variantKeys.image : media.variantKeys["360p"];
    if (!previewKey) throw new ServiceUnavailableException("L’aperçu de modération n’est pas disponible.");
    return {
      mediaId: media.id,
      mediaType: media.mediaType,
      previewUrl: await this.storage.createReadUrl(previewKey, READ_URL_TTL_SECONDS),
    };
  }

  async moderate(id: string, approved: boolean, reason: string | undefined, moderatorId: string) {
    const normalizedReason = reason?.trim() || null;
    if (!approved && (!normalizedReason || normalizedReason.length > MAX_REJECTION_REASON_LENGTH)) {
      throw new BadRequestException("Un motif de refus de 1 à 500 caractères est requis.");
    }
    if (approved && normalizedReason) {
      throw new BadRequestException("Un motif ne peut être fourni que pour un refus.");
    }

    const current = await this.requireMedia(id);
    if (current.status !== "pending_moderation") {
      if (current.status === (approved ? "ready" : "rejected") && current.rejectionReason === normalizedReason) {
        return publicMediaStatus(current);
      }
      throw new ConflictException("Ce média n’attend pas une décision de modération.");
    }
    if (!canTransitionMedia(current.status, approved ? "ready" : "rejected")) {
      throw new ConflictException("La transition de modération est invalide.");
    }
    const media = await this.repository.moderate(id, approved, normalizedReason, moderatorId);
    if (!media) throw new ConflictException("Une autre décision de modération vient d’être enregistrée.");
    const result = publicMediaStatus(media);
    if (media.status === "ready") {
      result.variants = await this.signedVariants(
        media.variantKeys,
        media.mediaType,
        APPROVED_READ_URL_TTL_SECONDS,
      );
    }
    return result;
  }

  async process(mediaId: string, attempt: number, maxAttempts: number): Promise<void> {
    const media = await this.repository.beginProcessing(mediaId);
    if (!media) return;
    const leaseToken = media.processingLeaseToken;
    if (!leaseToken) throw new Error("Le bail de traitement du média est absent.");
    if (!media.sourceKey) {
      await this.repository.failProcessing(media.id, false, leaseToken);
      throw new InvalidMediaError("La clé du fichier source est absente.");
    }
    try {
      const output = await withProcessingLease(
        () => this.repository.renewProcessingLease(media.id, leaseToken),
        () => processMediaFiles(media, this.storage),
      );
      await this.repository.pendingModeration(media.id, leaseToken, output);
    } catch (error) {
      await this.repository.failProcessing(
        media.id,
        !isInvalidMediaError(error) && attempt < maxAttempts,
        leaseToken,
      );
      throw error;
    }
  }

  async cleanupExpired(now = new Date()): Promise<number> {
    const expired = await this.repository.expired(now);
    for (const media of expired) {
      const keys = [media.sourceKey, ...Object.values(media.variantKeys)].filter((key): key is string => key !== null);
      for (const key of keys) await this.storage.delete(key);
      await this.repository.markExpired(media.id, now);
    }
    const readySources = await this.repository.readySourcesToDelete(now);
    for (const media of readySources) {
      await this.storage.delete(media.sourceKey);
      await this.repository.clearReadySource(media.id, media.sourceKey, now);
    }
    return expired.length + readySources.length;
  }

  private async signedVariants(
    keys: Record<string, string>,
    mediaType: MediaAsset["mediaType"],
    expiresSeconds = READ_URL_TTL_SECONDS,
  ) {
    const variants: Record<string, string> = {};
    for (const [name, key] of Object.entries(keys)) {
      // « preview » est la miniature floue de 48 px (attente de chargement) : jamais exposée.
      if (name !== "preview") variants[name] = await this.storage.createReadUrl(key, expiresSeconds);
    }
    // L'aperçu d'une vidéo est la vignette nette de 640 px, prise à 1 seconde.
    const posterKey = keys.thumbnail ?? keys.preview;
    if (mediaType === "video" && posterKey) {
      variants.poster = await this.storage.createReadUrl(posterKey, expiresSeconds);
    }
    return variants;
  }

  private async ownedMedia(ownerId: string, id: string): Promise<MediaAsset> {
    const media = await this.requireMedia(id);
    if (media.ownerId !== ownerId) throw new NotFoundException("Ce média est introuvable.");
    return media;
  }

  private async requireMedia(id: string): Promise<MediaAsset> {
    const media = await this.repository.find(id);
    if (!media) throw new NotFoundException("Ce média est introuvable.");
    return media;
  }
}

function publicMediaStatus(media: MediaAsset) {
  return {
    mediaId: media.id,
    status: media.status,
    mediaType: media.mediaType,
    width: media.width,
    height: media.height,
    durationSeconds: media.durationSeconds,
    rejectionReason: media.rejectionReason,
    variants: undefined as Record<string, string> | undefined,
  };
}

function decodeMediaCursor(cursor: string | undefined): { createdAt: Date; id: string } | null {
  if (!cursor) return null;
  try {
    const value = JSON.parse(Buffer.from(cursor, "base64url").toString("utf8")) as { createdAt?: unknown; id?: unknown };
    if (typeof value.createdAt !== "string" || typeof value.id !== "string") return null;
    const createdAt = new Date(value.createdAt);
    return Number.isFinite(createdAt.getTime()) ? { createdAt, id: value.id } : null;
  } catch {
    return null;
  }
}

function encodeMediaCursor(cursor: { createdAt: Date; id: string }): string {
  return Buffer.from(JSON.stringify({ createdAt: cursor.createdAt.toISOString(), id: cursor.id })).toString("base64url");
}

function formatMb(bytes: number): number {
  return bytes / (1024 * 1024);
}
