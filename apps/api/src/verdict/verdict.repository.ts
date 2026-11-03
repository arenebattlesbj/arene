import { ConflictException, Inject, Injectable } from "@nestjs/common";
import type { Pool, PoolClient } from "pg";
import { DB_POOL, type DatabaseTransaction } from "../db/database.ts";

export interface SealedVerdict {
  id: string;
  sourceType: "duel" | "battle";
  sourceId: string;
  status: "sealed" | "revealed";
  revealAt: Date;
  createdAt: Date;
  revealedAt: Date | null;
  nonce: Buffer;
  ciphertext: Buffer;
  authTag: Buffer;
  encryptionKey: Buffer | null;
  effectsNonce: Buffer | null;
  effectsCiphertext: Buffer | null;
  effectsAuthTag: Buffer | null;
  effectsEncryptionKey: Buffer | null;
}

@Injectable()
export class VerdictRepository {
  private readonly pool: Pool;

  constructor(@Inject(DB_POOL) pool: Pool) {
    this.pool = pool;
  }

  async transaction<T>(work: (client: PoolClient) => Promise<T>): Promise<T> {
    const client = await this.pool.connect();
    try {
      await client.query("begin");
      const result = await work(client);
      await client.query("commit");
      return result;
    } catch (error) {
      await client.query("rollback");
      throw error;
    } finally {
      client.release();
    }
  }

  async saveSealedInTransaction(
    tx: DatabaseTransaction,
    input: {
      id: string;
      sourceType: "duel" | "battle";
      sourceId: string;
      revealAt: Date;
      nonce: Buffer;
      ciphertext: Buffer;
      authTag: Buffer;
      encryptionKey: Buffer;
      effectsNonce: Buffer;
      effectsCiphertext: Buffer;
      effectsAuthTag: Buffer;
      effectsEncryptionKey: Buffer;
    },
  ): Promise<SealedVerdict> {
    const inserted = await tx.query(
      `insert into verdicts
         (id, source_type, source_id, reveal_at, nonce, ciphertext, auth_tag,
          effects_nonce, effects_ciphertext, effects_auth_tag, effects_encryption_key)
       values ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11)
       on conflict (source_type, source_id) do nothing
       returning id`,
      [
        input.id,
        input.sourceType,
        input.sourceId,
        input.revealAt,
        input.nonce,
        input.ciphertext,
        input.authTag,
        input.effectsNonce,
        input.effectsCiphertext,
        input.effectsAuthTag,
        input.effectsEncryptionKey,
      ],
    );
    if (inserted.rowCount === 1) {
      await tx.query(
        `insert into verdict_keys (verdict_id, encryption_key) values ($1, $2)`,
        [input.id, input.encryptionKey],
      );
    }
    const found = await tx.query<{
      id: string;
      source_type: "duel" | "battle";
      source_id: string;
      status: "sealed" | "revealed";
      reveal_at: Date;
      created_at: Date;
      revealed_at: Date | null;
      nonce: Buffer;
      ciphertext: Buffer;
      auth_tag: Buffer;
      effects_nonce: Buffer | null;
      effects_ciphertext: Buffer | null;
      effects_auth_tag: Buffer | null;
      effects_encryption_key: Buffer | null;
    }>(
      `select id, source_type, source_id, status, reveal_at, created_at, revealed_at,
              nonce, ciphertext, auth_tag, effects_nonce, effects_ciphertext, effects_auth_tag, effects_encryption_key
       from verdicts where source_type = $1 and source_id = $2 for update`,
      [input.sourceType, input.sourceId],
    );
    const row = found.rows[0];
    if (!row) throw new ConflictException("Le paquet du verdict n’a pas été conservé.");
    const key = await tx.query<{ encryption_key: Buffer | null }>(
      `select encryption_key from verdict_keys where verdict_id = $1`,
      [row.id],
    );
    return {
      id: row.id,
      sourceType: row.source_type,
      sourceId: row.source_id,
      status: row.status,
      revealAt: row.reveal_at,
      createdAt: row.created_at,
      revealedAt: row.revealed_at,
      nonce: row.nonce,
      ciphertext: row.ciphertext,
      authTag: row.auth_tag,
      encryptionKey: key.rows[0]?.encryption_key ?? null,
      effectsNonce: row.effects_nonce,
      effectsCiphertext: row.effects_ciphertext,
      effectsAuthTag: row.effects_auth_tag,
      effectsEncryptionKey: row.effects_encryption_key,
    };
  }

  async verdict(id: string): Promise<SealedVerdict | null> {
    const result = await this.pool.query<{
      id: string;
      source_type: "duel" | "battle";
      source_id: string;
      status: "sealed" | "revealed";
      reveal_at: Date;
      created_at: Date;
      revealed_at: Date | null;
      nonce: Buffer;
      ciphertext: Buffer;
      auth_tag: Buffer;
      effects_nonce: Buffer | null;
      effects_ciphertext: Buffer | null;
      effects_auth_tag: Buffer | null;
      effects_encryption_key: Buffer | null;
    }>(
      `select id, source_type, source_id, status, reveal_at, created_at, revealed_at,
              nonce, ciphertext, auth_tag, effects_nonce, effects_ciphertext, effects_auth_tag, effects_encryption_key
       from verdicts where id = $1`,
      [id],
    );
    const row = result.rows[0];
    if (!row) return null;
    const key =
      row.status === "revealed"
        ? await this.pool.query<{ encryption_key: Buffer }>(
            "select encryption_key from verdict_keys where verdict_id = $1 and revealed_at is not null",
            [id],
          )
        : null;
    return {
      id: row.id,
      sourceType: row.source_type,
      sourceId: row.source_id,
      status: row.status,
      revealAt: row.reveal_at,
      createdAt: row.created_at,
      revealedAt: row.revealed_at,
      nonce: row.nonce,
      ciphertext: row.ciphertext,
      authTag: row.auth_tag,
      encryptionKey: key?.rows[0]?.encryption_key ?? null,
      effectsNonce: row.effects_nonce,
      effectsCiphertext: row.effects_ciphertext,
      effectsAuthTag: row.effects_auth_tag,
      effectsEncryptionKey: row.effects_encryption_key,
    };
  }

  async verdictBySource(sourceType: "duel" | "battle", sourceId: string): Promise<SealedVerdict | null> {
    const result = await this.pool.query<{ id: string }>(
      "select id from verdicts where source_type = $1 and source_id = $2",
      [sourceType, sourceId],
    );
    const id = result.rows[0]?.id;
    return id ? this.verdict(id) : null;
  }

  async verdictsForSources(sourceType: "duel" | "battle", sourceIds: string[]): Promise<SealedVerdict[]> {
    if (sourceIds.length === 0) return [];
    const result = await this.pool.query<{
      id: string;
      source_type: "duel" | "battle";
      source_id: string;
      status: "sealed" | "revealed";
      reveal_at: Date;
      created_at: Date;
      revealed_at: Date | null;
      nonce: Buffer;
      ciphertext: Buffer;
      auth_tag: Buffer;
      encryption_key: Buffer | null;
      effects_nonce: Buffer | null;
      effects_ciphertext: Buffer | null;
      effects_auth_tag: Buffer | null;
      effects_encryption_key: Buffer | null;
    }>(
      `select v.id, v.source_type, v.source_id, v.status, v.reveal_at, v.created_at, v.revealed_at,
              v.nonce, v.ciphertext, v.auth_tag, k.encryption_key,
              v.effects_nonce, v.effects_ciphertext, v.effects_auth_tag, v.effects_encryption_key
       from verdicts v
       left join verdict_keys k on k.verdict_id = v.id and k.revealed_at is not null
       where v.source_type = $1 and v.source_id = any($2::text[])`,
      [sourceType, sourceIds],
    );
    return result.rows.map((row) => ({
      id: row.id,
      sourceType: row.source_type,
      sourceId: row.source_id,
      status: row.status,
      revealAt: row.reveal_at,
      createdAt: row.created_at,
      revealedAt: row.revealed_at,
      nonce: row.nonce,
      ciphertext: row.ciphertext,
      authTag: row.auth_tag,
      encryptionKey: row.encryption_key,
      effectsNonce: row.effects_nonce,
      effectsCiphertext: row.effects_ciphertext,
      effectsAuthTag: row.effects_auth_tag,
      effectsEncryptionKey: row.effects_encryption_key,
    }));
  }

  async dueSealed(now: Date, limit = 100): Promise<string[]> {
    const result = await this.pool.query<{ id: string }>(
      `select id from verdicts where status = 'sealed' and reveal_at <= $1
       and (
         source_type = 'duel'
         or exists (
           select 1 from battles b where b.id = verdicts.source_id and b.status = 'ENDED'
         )
       )
       order by reveal_at, id limit $2`,
      [now, limit],
    );
    return result.rows.map((row) => row.id);
  }

  async revealInTransaction(
    tx: DatabaseTransaction,
    verdictId: string,
    now: Date,
    applyEffects: (verdict: SealedVerdict) => Promise<void>,
  ): Promise<SealedVerdict | null> {
    const result = await tx.query<{
      id: string;
      source_type: "duel" | "battle";
      source_id: string;
      status: "sealed" | "revealed";
      reveal_at: Date;
      created_at: Date;
      nonce: Buffer;
      ciphertext: Buffer;
      auth_tag: Buffer;
      effects_nonce: Buffer | null;
      effects_ciphertext: Buffer | null;
      effects_auth_tag: Buffer | null;
      effects_encryption_key: Buffer | null;
    }>(
      `select id, source_type, source_id, status, reveal_at, created_at, nonce, ciphertext, auth_tag,
              effects_nonce, effects_ciphertext, effects_auth_tag, effects_encryption_key
       from verdicts
       where id = $1 and reveal_at <= $2
         and (
           source_type = 'duel'
           or exists (
             select 1 from battles b where b.id = verdicts.source_id and b.status = 'ENDED'
           )
         )
       for update`,
      [verdictId, now],
    );
    const row = result.rows[0];
    if (!row || row.status === "revealed") return null;
    const storedKey = await tx.query<{ encryption_key: Buffer }>(
      `select encryption_key from verdict_keys
       where verdict_id = $1 and revealed_at is null`,
      [verdictId],
    );
    if (!storedKey.rows[0]) throw new ConflictException("La clé du verdict scellé est indisponible.");
    const sealed: SealedVerdict = {
      id: row.id,
      sourceType: row.source_type,
      sourceId: row.source_id,
      status: "sealed",
      revealAt: row.reveal_at,
      createdAt: row.created_at,
      revealedAt: null,
      nonce: row.nonce,
      ciphertext: row.ciphertext,
      authTag: row.auth_tag,
      encryptionKey: storedKey.rows[0].encryption_key,
      effectsNonce: row.effects_nonce,
      effectsCiphertext: row.effects_ciphertext,
      effectsAuthTag: row.effects_auth_tag,
      effectsEncryptionKey: row.effects_encryption_key,
    };
    await applyEffects(sealed);
    const key = await tx.query<{ encryption_key: Buffer }>(
      `update verdict_keys set revealed_at = $2
       where verdict_id = $1 and revealed_at is null
       returning encryption_key`,
      [verdictId, now],
    );
    if (!key.rows[0]) return null;
    const updated = await tx.query(
      `update verdicts set status = 'revealed', revealed_at = $2
       where id = $1 and status = 'sealed'`,
      [verdictId, now],
    );
    if (updated.rowCount !== 1) throw new ConflictException("Le verdict n’a pas pu être révélé.");
    return {
      ...sealed,
      status: "revealed",
      revealedAt: now,
      encryptionKey: key.rows[0].encryption_key,
    };
  }
}
