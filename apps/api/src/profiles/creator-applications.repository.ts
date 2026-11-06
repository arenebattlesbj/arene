import { ConflictException, Inject, Injectable } from "@nestjs/common";
import type { Pool } from "pg";
import { DB_POOL, isUniqueViolation, type DatabaseTransaction } from "../db/database.ts";

export type CreatorApplicationStatus = "pending" | "accepted" | "rejected";

export interface CreatorApplication {
  id: string;
  userId: string;
  accountName: string;
  creatorName: string;
  category: string;
  mediaId: string;
  status: CreatorApplicationStatus;
  reason: string | null;
  createdAt: Date;
}

interface CreatorApplicationRow {
  id: string;
  user_id: string;
  account_name: string;
  creator_name: string;
  category: string;
  media_id: string;
  status: CreatorApplicationStatus;
  decision_reason: string | null;
  decision_idempotency_key: string | null;
  created_at: Date;
}

@Injectable()
export class CreatorApplicationsRepository {
  private readonly pool: Pool;

  constructor(@Inject(DB_POOL) pool: Pool) {
    this.pool = pool;
  }

  async mine(userId: string): Promise<CreatorApplication | null> {
    const result = await this.pool.query<CreatorApplicationRow>(
      `${APPLICATION_SELECT}
       where a.user_id = $1
       order by a.created_at desc, a.id desc
       limit 1`,
      [userId],
    );
    return result.rows[0] ? toApplication(result.rows[0]) : null;
  }

  async mineById(applicationId: string): Promise<CreatorApplication | null> {
    const result = await this.pool.query<CreatorApplicationRow>(
      `${APPLICATION_SELECT}
       where a.id = $1`,
      [applicationId],
    );
    return result.rows[0] ? toApplication(result.rows[0]) : null;
  }

  async submit(input: {
    userId: string;
    creatorName: string;
    category: string;
    mediaId: string;
    idempotencyKey: string;
  }): Promise<CreatorApplication> {
    try {
      const result = await this.pool.query<CreatorApplicationRow>(
        `insert into creator_applications
          (user_id, creator_name, category, media_id, idempotency_key)
         values ($1, $2, $3, $4, $5)
         on conflict (user_id, idempotency_key) do nothing`,
        [input.userId, input.creatorName, input.category, input.mediaId, input.idempotencyKey],
      );
      if (result.rowCount === 0) {
        const existing = await this.byIdempotencyKey(input.userId, input.idempotencyKey);
        if (existing) return existing;
      }
      const created = await this.byIdempotencyKey(input.userId, input.idempotencyKey);
      if (!created) throw new Error("La demande de créateur créée est introuvable.");
      return created;
    } catch (error) {
      if (isUniqueViolation(error)) {
        throw new ConflictException("Une demande de créateur est déjà en cours.");
      }
      throw error;
    }
  }

  async pending(limit: number): Promise<CreatorApplication[]> {
    const result = await this.pool.query<CreatorApplicationRow>(
      `${APPLICATION_SELECT}
       where a.status = 'pending'
       order by a.created_at, a.id
       limit $1`,
      [limit],
    );
    return result.rows.map(toApplication);
  }

  async decide(
    tx: DatabaseTransaction,
    input: {
      applicationId: string;
      moderatorId: string;
      status: Exclude<CreatorApplicationStatus, "pending">;
      reason: string | null;
      idempotencyKey: string;
    },
  ): Promise<CreatorApplication | null> {
    const locked = await tx.query<CreatorApplicationRow>(
      `${APPLICATION_SELECT}
       where a.id = $1
       for update of a`,
      [input.applicationId],
    );
    const application = locked.rows[0];
    if (!application) return null;
    if (application.status !== "pending") {
      if (
        application.status === input.status &&
        application.decision_idempotency_key === input.idempotencyKey
      ) return toApplication(application);
      throw new ConflictException("Cette demande a déjà été traitée.");
    }
    if (input.status === "accepted") {
      await tx.query(
        `insert into user_roles (user_id, role)
         values ($1, 'createur_verifie')
         on conflict (user_id, role) do nothing`,
        [application.user_id],
      );
      await tx.query(
        `insert into profiles (user_id, category)
         values ($1, $2)
         on conflict (user_id) do update set category = excluded.category, updated_at = now()`,
        [application.user_id, application.category],
      );
      await tx.query(
        `insert into creator_tribes (creator_id, name)
         values ($1, 'Tribu ' || $2)
         on conflict (creator_id) do nothing`,
        [application.user_id, application.creator_name],
      );
      await tx.query(
        "update users set pseudo = $2 where id = $1",
        [application.user_id, application.creator_name],
      );
    }
    const updated = await tx.query(
      `update creator_applications
       set status = $2, decision_reason = $3, decided_by = $4, decided_at = now(),
           decision_idempotency_key = $5
       where id = $1 and status = 'pending'
       returning id`,
      [input.applicationId, input.status, input.reason, input.moderatorId, input.idempotencyKey],
    );
    if (updated.rowCount !== 1) return null;
    const refreshed = await tx.query<CreatorApplicationRow>(
      `${APPLICATION_SELECT}
       where a.id = $1`,
      [input.applicationId],
    );
    return refreshed.rows[0] ? toApplication(refreshed.rows[0]) : null;
  }

  async transaction<T>(work: (tx: DatabaseTransaction) => Promise<T>): Promise<T> {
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

  private async byIdempotencyKey(userId: string, key: string): Promise<CreatorApplication | null> {
    const result = await this.pool.query<CreatorApplicationRow>(
      `${APPLICATION_SELECT}
       where a.user_id = $1 and a.idempotency_key = $2`,
      [userId, key],
    );
    return result.rows[0] ? toApplication(result.rows[0]) : null;
  }
}

const APPLICATION_SELECT = `select a.id, a.user_id, u.pseudo as account_name,
       a.creator_name, a.category, a.media_id, a.status, a.decision_reason,
       a.decision_idempotency_key, a.created_at
       from creator_applications a
       join users u on u.id = a.user_id`;

function toApplication(row: CreatorApplicationRow): CreatorApplication {
  return {
    id: row.id,
    userId: row.user_id,
    accountName: row.account_name,
    creatorName: row.creator_name,
    category: row.category,
    mediaId: row.media_id,
    status: row.status,
    reason: row.decision_reason,
    createdAt: row.created_at,
  };
}
