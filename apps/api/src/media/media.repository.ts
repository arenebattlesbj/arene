import { Inject, Injectable } from "@nestjs/common";
import { randomUUID } from "node:crypto";
import type { Pool } from "pg";
import { DB_POOL } from "../db/database.ts";
import type { MediaStatus, NewMediaInput } from "./media.ts";

export interface ModerationQueueItem {
  id: string;
  mediaType: "image" | "video";
  durationSeconds: number | null;
  width: number | null;
  height: number | null;
  createdAt: Date;
  authorPseudo: string;
  authorVerified: boolean;
}

export interface ApprovedCreatorMedia {
  id: string;
  mediaType: "image" | "video";
  width: number | null;
  height: number | null;
  durationSeconds: number | null;
  createdAt: Date;
  variantKeys: Record<string, string>;
}

export interface MediaAsset {
  id: string;
  ownerId: string;
  idempotencyKey: string;
  mediaType: "image" | "video";
  declaredContentType: string;
  declaredSizeBytes: number;
  sourceKey: string | null;
  variantKeys: Record<string, string>;
  status: MediaStatus;
  width: number | null;
  height: number | null;
  durationSeconds: number | null;
  rejectionReason: string | null;
  deleteAfter: Date;
  createdAt: Date;
  processingLeaseToken?: string | null;
}

interface MediaRow {
  id: string;
  owner_id: string;
  idempotency_key: string;
  media_type: "image" | "video";
  declared_content_type: string;
  declared_size_bytes: string;
  source_key: string | null;
  variant_keys: Record<string, string>;
  status: MediaStatus;
  width: number | null;
  height: number | null;
  duration_seconds: string | null;
  rejection_reason: string | null;
  delete_after: Date;
  created_at: Date;
  processing_lease_token?: string | null;
}

@Injectable()
export class MediaRepository {
  private readonly pool: Pool;

  constructor(@Inject(DB_POOL) pool: Pool) {
    this.pool = pool;
  }

  async createOrGet(input: NewMediaInput): Promise<MediaAsset> {
    await this.pool.query(
      `insert into media_assets
        (id, owner_id, idempotency_key, media_type, declared_content_type, declared_size_bytes, source_key, status, delete_after)
       values ($1, $2, $3, $4, $5, $6, $7, 'uploading', $8)
       on conflict (owner_id, idempotency_key) do nothing`,
      [input.id, input.ownerId, input.idempotencyKey, input.mediaType, input.contentType, input.sizeBytes, input.sourceKey, input.deleteAfter],
    );
    const result = await this.pool.query<MediaRow>(
      `select id, owner_id, idempotency_key, media_type, declared_content_type, declared_size_bytes,
              source_key, variant_keys, status, width, height, duration_seconds, rejection_reason,
              delete_after, created_at
       from media_assets where owner_id = $1 and idempotency_key = $2`,
      [input.ownerId, input.idempotencyKey],
    );
    return toMediaAsset(result.rows[0]!);
  }

  async find(id: string): Promise<MediaAsset | null> {
    const result = await this.pool.query<MediaRow>(
      `select id, owner_id, idempotency_key, media_type, declared_content_type, declared_size_bytes,
              source_key, variant_keys, status, width, height, duration_seconds, rejection_reason,
              delete_after, created_at
       from media_assets where id = $1`,
      [id],
    );
    return result.rows[0] ? toMediaAsset(result.rows[0]) : null;
  }

  async findMany(ids: string[]): Promise<MediaAsset[]> {
    if (ids.length === 0) return [];
    const result = await this.pool.query<MediaRow>(
      `select id, owner_id, idempotency_key, media_type, declared_content_type, declared_size_bytes,
              source_key, variant_keys, status, width, height, duration_seconds, rejection_reason,
              delete_after, created_at
       from media_assets where id = any($1::uuid[])`,
      [ids],
    );
    return result.rows.map(toMediaAsset);
  }

  async queue(id: string): Promise<void> {
    await this.pool.query(
      `update media_assets set status = 'queued', updated_at = now(),
              processing_lease_until = null, processing_lease_token = null
       where id = $1 and status in ('uploading', 'failed')`,
      [id],
    );
  }

  async rejectUpload(id: string): Promise<void> {
    await this.pool.query(
      `update media_assets set status = 'failed', delete_after = now() + interval '1 day', updated_at = now()
       where id = $1 and status = 'uploading'`,
      [id],
    );
  }

  async beginProcessing(id: string): Promise<MediaAsset | null> {
    for (;;) {
      const leaseToken = randomUUID();
      const result = await this.pool.query<MediaRow>(
        `update media_assets
         set status = 'processing', updated_at = now(),
             processing_lease_until = now() + interval '2 minutes',
             processing_lease_token = $2
         where id = $1 and (
           status = 'queued' or
           (status = 'processing' and (processing_lease_until is null or processing_lease_until <= now()))
         )
         returning id, owner_id, idempotency_key, media_type, declared_content_type, declared_size_bytes,
                   source_key, variant_keys, status, width, height, duration_seconds, rejection_reason,
                   delete_after, created_at, processing_lease_token`,
        [id, leaseToken],
      );
      if (result.rows[0]) return toMediaAsset(result.rows[0]);

      const current = await this.pool.query<{ status: MediaStatus; processing_lease_until: Date | null }>(
        "select status, processing_lease_until from media_assets where id = $1",
        [id],
      );
      const row = current.rows[0];
      if (!row || row.status !== "processing") return null;
      const waitMs = row.processing_lease_until
        ? Math.max(100, Math.min(row.processing_lease_until.getTime() - Date.now() + 50, 30_000))
        : 100;
      await new Promise((resolve) => setTimeout(resolve, waitMs));
    }
  }

  async renewProcessingLease(id: string, leaseToken: string): Promise<boolean> {
    const result = await this.pool.query(
      `update media_assets
       set processing_lease_until = now() + interval '2 minutes', updated_at = now()
       where id = $1 and status = 'processing' and processing_lease_token = $2`,
      [id, leaseToken],
    );
    return result.rowCount === 1;
  }

  async completeProcessing(
    id: string,
    leaseToken: string,
    output: { keys: Record<string, string>; width: number; height: number; durationSeconds: number | null },
  ): Promise<void> {
    const result = await this.pool.query(
      `update media_assets set status = 'ready', variant_keys = $2, width = $3, height = $4,
              duration_seconds = $5, source_delete_after = now(),
              processing_lease_until = null, processing_lease_token = null, updated_at = now()
       where id = $1 and status = 'processing' and processing_lease_token = $6`,
      [id, JSON.stringify(output.keys), output.width, output.height, output.durationSeconds, leaseToken],
    );
    if (result.rowCount !== 1) throw new Error("Le bail de traitement du média a expiré avant sa publication.");
  }

  async failProcessing(id: string, retry: boolean, leaseToken: string): Promise<void> {
    await this.pool.query(
      `update media_assets set status = $2, delete_after = case when $2 = 'failed' then now() + interval '1 day' else delete_after end,
              processing_lease_until = null, processing_lease_token = null, updated_at = now()
       where id = $1 and status = 'processing' and processing_lease_token = $3`,
      [id, retry ? "queued" : "failed", leaseToken],
    );
  }

  async moderate(id: string, approved: boolean, reason: string | null, moderatorId: string): Promise<MediaAsset | null> {
    const status: MediaStatus = approved ? "ready" : "rejected";
    const result = await this.pool.query<MediaRow>(
      `update media_assets set status = $2, rejection_reason = $3, moderator_id = $4,
              delete_after = case when $2 = 'rejected' then now() + interval '1 day' else delete_after end,
              source_delete_after = case when $2 = 'ready' then now() else null end,
              updated_at = now()
       where id = $1 and status = 'pending_moderation'
       returning id, owner_id, idempotency_key, media_type, declared_content_type, declared_size_bytes,
                 source_key, variant_keys, status, width, height, duration_seconds, rejection_reason,
                 delete_after, created_at`,
      [id, status, reason, moderatorId],
    );
    return result.rows[0] ? toMediaAsset(result.rows[0]) : null;
  }

  async moderationQueue(limit: number, cursor: { createdAt: Date; id: string } | null): Promise<ModerationQueueItem[]> {
    const result = await this.pool.query<{
      id: string; media_type: "image" | "video"; duration_seconds: string | null;
      width: number | null; height: number | null; created_at: Date; pseudo: string; verified: boolean;
    }>(
      `select m.id, m.media_type, m.duration_seconds, m.width, m.height, m.created_at, u.pseudo,
              exists (select 1 from user_roles r where r.user_id = u.id and r.role = 'createur_verifie') as verified
       from media_assets m join users u on u.id = m.owner_id
       where m.status = 'pending_moderation'
         and ($2::timestamptz is null or (date_trunc('milliseconds', m.created_at), m.id) > ($2::timestamptz, $3::uuid))
       order by date_trunc('milliseconds', m.created_at), m.id
       limit $1`,
      [limit, cursor?.createdAt ?? null, cursor?.id ?? null],
    );
    return result.rows.map((row) => ({
      id: row.id,
      mediaType: row.media_type,
      durationSeconds: row.duration_seconds === null ? null : Number(row.duration_seconds),
      width: row.width,
      height: row.height,
      createdAt: row.created_at,
      authorPseudo: row.pseudo,
      authorVerified: row.verified,
    }));
  }

  async approvedByOwner(ownerId: string, limit: number, cursor: { createdAt: Date; id: string } | null): Promise<ApprovedCreatorMedia[]> {
    const result = await this.pool.query<{
      id: string; media_type: "image" | "video"; width: number | null; height: number | null;
      duration_seconds: string | null; created_at: Date; variant_keys: Record<string, string>;
    }>(
      `select id, media_type, width, height, duration_seconds, created_at, variant_keys
       from media_assets
       where owner_id = $1 and status = 'ready'
         and ($3::timestamptz is null or (date_trunc('milliseconds', created_at), id) < ($3::timestamptz, $4::uuid))
       order by date_trunc('milliseconds', created_at) desc, id desc
       limit $2`,
      [ownerId, limit, cursor?.createdAt ?? null, cursor?.id ?? null],
    );
    return result.rows.map((row) => ({
      id: row.id,
      mediaType: row.media_type,
      width: row.width,
      height: row.height,
      durationSeconds: row.duration_seconds === null ? null : Number(row.duration_seconds),
      createdAt: row.created_at,
      variantKeys: row.variant_keys,
    }));
  }

  async expired(now: Date): Promise<MediaAsset[]> {
    const result = await this.pool.query<MediaRow>(
      `select id, owner_id, idempotency_key, media_type, declared_content_type, declared_size_bytes,
              source_key, variant_keys, status, width, height, duration_seconds, rejection_reason,
              delete_after, created_at
       from media_assets
       where status in ('uploading', 'rejected', 'failed') and delete_after <= $1
       order by delete_after, id limit 100`,
      [now],
    );
    return result.rows.map(toMediaAsset);
  }

  async markExpired(id: string, now: Date): Promise<void> {
    await this.pool.query(
      `update media_assets set status = 'expired', source_key = null, variant_keys = '{}'::jsonb,
              rejection_reason = null, updated_at = $2
       where id = $1 and status in ('uploading', 'rejected', 'failed') and delete_after <= $2`,
      [id, now],
    );
  }

  async readySourcesToDelete(now: Date): Promise<Array<{ id: string; sourceKey: string }>> {
    const result = await this.pool.query<{ id: string; source_key: string }>(
      `select id, source_key from media_assets
       where status = 'ready' and source_key is not null and source_delete_after <= $1
       order by source_delete_after, id limit 100`,
      [now],
    );
    return result.rows.map((row) => ({ id: row.id, sourceKey: row.source_key }));
  }

  async clearReadySource(id: string, sourceKey: string, now: Date): Promise<void> {
    await this.pool.query(
      `update media_assets set source_key = null, source_delete_after = null, updated_at = $3
       where id = $1 and status = 'ready' and source_key = $2 and source_delete_after <= $3`,
      [id, sourceKey, now],
    );
  }
}

function toMediaAsset(row: MediaRow): MediaAsset {
  return {
    id: row.id,
    ownerId: row.owner_id,
    idempotencyKey: row.idempotency_key,
    mediaType: row.media_type,
    declaredContentType: row.declared_content_type,
    declaredSizeBytes: Number(row.declared_size_bytes),
    sourceKey: row.source_key,
    variantKeys: row.variant_keys,
    status: row.status,
    width: row.width,
    height: row.height,
    durationSeconds: row.duration_seconds === null ? null : Number(row.duration_seconds),
    rejectionReason: row.rejection_reason,
    deleteAfter: row.delete_after,
    createdAt: row.created_at,
    processingLeaseToken: row.processing_lease_token ?? null,
  };
}
