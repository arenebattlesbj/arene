import { Inject, Injectable } from "@nestjs/common";
import type { Pool } from "pg";
import { DB_POOL, type DatabaseTransaction } from "../db/database.ts";
import type { NotificationCategory, NotificationCursor, NotificationInput } from "./notifications.ts";

export interface NotificationRecord {
  id: string;
  category: NotificationCategory;
  title: string;
  body: string;
  routeType: string;
  routeId: string;
  createdAt: Date;
  readAt: Date | null;
  sourceUserName: string | null;
  sourceAvatarMediaId: string | null;
}

interface NotificationRow {
  id: string;
  category: NotificationCategory;
  title: string;
  body: string;
  route_type: string;
  route_id: string;
  created_at: Date;
  read_at: Date | null;
  source_user_name: string | null;
  source_avatar_media_id: string | null;
}

@Injectable()
export class NotificationsRepository {
  private readonly pool: Pool;

  constructor(@Inject(DB_POOL) pool: Pool) {
    this.pool = pool;
  }

  async registerToken(userId: string, deviceId: string, tokenHash: string, tokenCiphertext: string): Promise<void> {
    await this.transaction(async (client) => {
      await client.query(
        "delete from push_tokens where token_hash = $1 and (user_id <> $2 or device_id <> $3)",
        [tokenHash, userId, deviceId],
      );
      await client.query(
        `insert into push_tokens (user_id, device_id, token_hash, token_ciphertext, active)
         values ($1, $2, $3, $4, true)
         on conflict (user_id, device_id) do update
         set token_hash = excluded.token_hash, token_ciphertext = excluded.token_ciphertext,
             active = true, updated_at = now()`,
        [userId, deviceId, tokenHash, tokenCiphertext],
      );
    });
  }

  unregisterDevice(userId: string, deviceId: string): Promise<void> {
    return this.pool.query(
      "update push_tokens set active = false, updated_at = now() where user_id = $1 and device_id = $2 and active",
      [userId, deviceId],
    ).then(() => undefined);
  }

  async create(input: NotificationInput): Promise<string | null> {
    return this.transaction((client) => this.createInTransaction(client, input));
  }

  async createInTransaction(tx: DatabaseTransaction, input: NotificationInput): Promise<string | null> {
    const inserted = await tx.query<{ id: string }>(
      `insert into notifications
        (recipient_id, source_user_id, event_key, category, title, body, route_type, route_id)
       values ($1, $2, $3, $4, $5, $6, $7, $8)
       on conflict (recipient_id, event_key) do nothing
       returning id`,
      [
        input.recipientId,
        input.sourceUserId ?? null,
        input.eventKey,
        input.category,
        input.title,
        input.body,
        input.routeType,
        input.routeId,
      ],
    );
    const notificationId = inserted.rows[0]?.id;
    if (!notificationId) return null;
    await tx.query(
      `insert into push_deliveries (notification_id, token_id)
       select $1, t.id
       from push_tokens t
       left join notification_preferences p on p.user_id = t.user_id and p.category = $2
       where t.user_id = $3 and t.active and coalesce(p.push_enabled, true)
       on conflict (notification_id, token_id) do nothing`,
      [notificationId, input.category, input.recipientId],
    );
    return notificationId;
  }

  async createForEnabledUsers(input: Omit<NotificationInput, "recipientId">): Promise<void> {
    await this.pool.query(
      `with inserted as (
         insert into notifications
           (recipient_id, event_key, category, title, body, route_type, route_id)
         select u.id, $1, $2, $3, $4, $5, $6
         from users u
         left join notification_preferences p on p.user_id = u.id and p.category = $2
         where coalesce(p.push_enabled, true)
         on conflict (recipient_id, event_key) do nothing
         returning id, recipient_id
       )
       insert into push_deliveries (notification_id, token_id)
       select inserted.id, t.id
       from inserted
       join push_tokens t on t.user_id = inserted.recipient_id and t.active
       left join notification_preferences p on p.user_id = t.user_id and p.category = $2
       where coalesce(p.push_enabled, true)
       on conflict (notification_id, token_id) do nothing`,
      [
        input.eventKey,
        input.category,
        input.title,
        input.body,
        input.routeType,
        input.routeId,
      ],
    );
  }

  async inbox(
    userId: string,
    excludedSourceIds: string[],
    cursor: NotificationCursor | null,
    limit: number,
    categories: string[] | null,
  ): Promise<NotificationRecord[]> {
    const result = await this.pool.query<NotificationRow>(
      `select n.id, n.category, n.title, n.body, n.route_type, n.route_id, n.created_at, n.read_at,
              u.pseudo as source_user_name, p.avatar_media_id as source_avatar_media_id
       from notifications n
       left join users u on u.id = n.source_user_id
       left join profiles p on p.user_id = n.source_user_id
       where n.recipient_id = $1 and (n.source_user_id is null or not (n.source_user_id = any($2::uuid[])))
         and ($3::text[] is null or n.category = any($3::text[]))
         and ($4::timestamptz is null or (n.created_at, n.id) < ($4::timestamptz, $5::uuid))
       order by n.created_at desc, n.id desc limit $6`,
      [userId, excludedSourceIds, categories, cursor?.createdAt ?? null, cursor?.id ?? null, limit + 1],
    );
    return result.rows.map(toRecord);
  }

  async unreadCount(userId: string, excludedSourceIds: string[]): Promise<number> {
    const result = await this.pool.query<{ count: number }>(
      `select count(*)::int as count
       from notifications n
       where n.recipient_id = $1 and n.read_at is null
         and (n.source_user_id is null or not (n.source_user_id = any($2::uuid[])))`,
      [userId, excludedSourceIds],
    );
    return result.rows[0]?.count ?? 0;
  }

  async markRead(userId: string, notificationId: string): Promise<boolean> {
    const result = await this.pool.query(
      "update notifications set read_at = coalesce(read_at, now()) where id = $1 and recipient_id = $2",
      [notificationId, userId],
    );
    return result.rowCount !== 0;
  }

  async markAllRead(userId: string): Promise<number> {
    const result = await this.pool.query(
      "update notifications set read_at = now() where recipient_id = $1 and read_at is null",
      [userId],
    );
    return result.rowCount ?? 0;
  }

  async preferences(userId: string): Promise<Array<{ category: NotificationCategory; pushEnabled: boolean }>> {
    const result = await this.pool.query<{ category: NotificationCategory; push_enabled: boolean }>(
      `select category, push_enabled from notification_preferences
       where user_id = $1 order by category`,
      [userId],
    );
    return result.rows.map((row) => ({ category: row.category, pushEnabled: row.push_enabled }));
  }

  async setPreference(userId: string, category: NotificationCategory, pushEnabled: boolean): Promise<void> {
    await this.pool.query(
      `insert into notification_preferences (user_id, category, push_enabled)
       values ($1, $2, $3)
       on conflict (user_id, category) do update
       set push_enabled = excluded.push_enabled, updated_at = now()`,
      [userId, category, pushEnabled],
    );
  }

  async claimDue(limit: number): Promise<Array<{
    id: string;
    tokenId: string;
    tokenCiphertext: string;
    title: string;
    body: string;
    routeType: string;
    routeId: string;
  }>> {
    return this.transaction(async (client) => {
      await client.query(
        `update push_deliveries set status = 'failed', lease_until = null, last_error_code = 'retry-limit'
         where status = 'sending' and lease_until <= now() and attempts >= 5`,
      );
      const result = await client.query<{
        id: string;
        token_id: string;
        token_ciphertext: string;
        title: string;
        body: string;
        route_type: string;
        route_id: string;
      }>(
        `with due as (
           select d.id
           from push_deliveries d
           where ((d.status = 'pending' and d.next_attempt_at <= now())
              or (d.status = 'sending' and d.lease_until <= now()))
             and d.attempts < 5
           order by d.next_attempt_at, d.created_at
           for update skip locked
           limit $1
         )
         update push_deliveries d
         set status = 'sending', attempts = d.attempts + 1, lease_until = now() + interval '1 minute'
         from due, push_tokens t, notifications n
         where d.id = due.id and t.id = d.token_id and t.active and n.id = d.notification_id
           and not exists (
             select 1 from blocks b
             where (b.blocker_id = n.recipient_id and b.blocked_id = n.source_user_id)
                or (b.blocker_id = n.source_user_id and b.blocked_id = n.recipient_id)
           )
           and not exists (
             select 1 from notification_preferences p
             where p.user_id = n.recipient_id and p.category = n.category and not p.push_enabled
           )
         returning d.id, t.id as token_id, t.token_ciphertext, n.title, n.body,
                   n.route_type, n.route_id`,
        [limit],
      );
      return result.rows.map((row) => ({
        id: row.id,
        tokenId: row.token_id,
        tokenCiphertext: row.token_ciphertext,
        title: row.title,
        body: row.body,
        routeType: row.route_type,
        routeId: row.route_id,
      }));
    });
  }

  async completeDelivery(id: string): Promise<void> {
    await this.pool.query(
      `update push_deliveries
       set status = 'sent', sent_at = now(), lease_until = null, last_error_code = null
       where id = $1 and status = 'sending'`,
      [id],
    );
  }

  async failDelivery(id: string, tokenId: string, errorCode: string, invalidToken: boolean): Promise<void> {
    await this.transaction(async (client) => {
      if (invalidToken) {
        await client.query(
          "update push_tokens set active = false, updated_at = now() where id = $1",
          [tokenId],
        );
      }
      await client.query(
        `update push_deliveries
         set status = case when attempts >= 5 or $3 then 'failed' else 'pending' end,
             next_attempt_at = now() + least(interval '1 hour', interval '15 seconds' * power(2, greatest(attempts - 1, 0))),
             lease_until = null, last_error_code = $2
         where id = $1 and status = 'sending'`,
        [id, errorCode.slice(0, 100), invalidToken],
      );
    });
  }

  private async transaction<T>(work: (client: import("pg").PoolClient) => Promise<T>): Promise<T> {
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
}

function toRecord(row: NotificationRow): NotificationRecord {
  return {
    id: row.id,
    category: row.category,
    title: row.title,
    body: row.body,
    routeType: row.route_type,
    routeId: row.route_id,
    createdAt: row.created_at,
    readAt: row.read_at,
    sourceUserName: row.source_user_name,
    sourceAvatarMediaId: row.source_avatar_media_id,
  };
}
