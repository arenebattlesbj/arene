import { ConflictException, Inject, Injectable, NotFoundException } from "@nestjs/common";
import type { Pool } from "pg";
import { DB_POOL, type DatabaseTransaction } from "../db/database.ts";

@Injectable()
export class BlocksService {
  private readonly pool: Pool;

  constructor(@Inject(DB_POOL) pool: Pool) {
    this.pool = pool;
  }

  async block(blockerId: string, blockedId: string): Promise<void> {
    if (blockerId === blockedId) throw new ConflictException("Tu ne peux pas bloquer ton propre compte.");
    try {
      await this.pool.query(
        "insert into blocks (blocker_id, blocked_id) values ($1, $2) on conflict (blocker_id, blocked_id) do nothing",
        [blockerId, blockedId],
      );
    } catch (error) {
      if (isForeignKeyViolation(error)) throw new NotFoundException("Ce compte est introuvable.");
      throw error;
    }
  }

  async unblock(blockerId: string, blockedId: string): Promise<void> {
    await this.pool.query("delete from blocks where blocker_id = $1 and blocked_id = $2", [blockerId, blockedId]);
  }

  async areBlocked(firstUserId: string, secondUserId: string): Promise<boolean> {
    if (firstUserId === secondUserId) return false;
    const result = await this.pool.query(
      `select 1 from blocks
       where (blocker_id = $1 and blocked_id = $2) or (blocker_id = $2 and blocked_id = $1)
       limit 1`,
      [firstUserId, secondUserId],
    );
    return result.rowCount !== 0;
  }

  async areBlockedInTransaction(
    tx: DatabaseTransaction,
    firstUserId: string,
    secondUserId: string,
  ): Promise<boolean> {
    if (firstUserId === secondUserId) return false;
    const result = await tx.query(
      `select 1 from blocks
       where (blocker_id = $1 and blocked_id = $2) or (blocker_id = $2 and blocked_id = $1)
       limit 1`,
      [firstUserId, secondUserId],
    );
    return result.rowCount !== 0;
  }

  async blockedIds(userId: string): Promise<string[]> {
    const result = await this.pool.query<{ user_id: string }>(
      `select blocked_id as user_id from blocks where blocker_id = $1
       union
       select blocker_id as user_id from blocks where blocked_id = $1`,
      [userId],
    );
    return result.rows.map((row) => row.user_id);
  }

  async list(userId: string): Promise<Array<{ userId: string; name: string; createdAt: Date }>> {
    const result = await this.pool.query<{ blocked_id: string; pseudo: string; created_at: Date }>(
      `select b.blocked_id, u.pseudo, b.created_at
       from blocks b join users u on u.id = b.blocked_id
       where b.blocker_id = $1
       order by b.created_at desc, b.blocked_id desc`,
      [userId],
    );
    return result.rows.map((row) => ({
      userId: row.blocked_id,
      name: row.pseudo,
      createdAt: row.created_at,
    }));
  }
}

function isForeignKeyViolation(error: unknown): boolean {
  return typeof error === "object" && error !== null && "code" in error && error.code === "23503";
}
