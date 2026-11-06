import { Inject, Injectable, NotFoundException } from "@nestjs/common";
import type { Pool } from "pg";
import { DB_POOL, type DatabaseTransaction } from "../db/database.ts";
import type { ContentCursor } from "../posts/posts.ts";
import type { ReportCategory, ReportTargetType } from "./moderation.ts";

export interface ReportRecord {
  id: string;
  reporterId: string;
  targetType: ReportTargetType;
  targetId: string;
  category: ReportCategory;
  comment: string | null;
  status: "open" | "resolved" | "dismissed";
  createdAt: Date;
}

interface ReportRow {
  id: string;
  reporter_id: string;
  target_type: ReportTargetType;
  target_id: string;
  category: ReportCategory;
  comment: string | null;
  status: ReportRecord["status"];
  created_at: Date;
}

@Injectable()
export class ModerationRepository {
  private readonly pool: Pool;

  constructor(@Inject(DB_POOL) pool: Pool) {
    this.pool = pool;
  }

  async duelReportTargetExists(duelId: string): Promise<boolean> {
    const result = await this.pool.query("select 1 from duels where id = $1", [duelId]);
    return result.rowCount !== 0;
  }

  async challengeReportTargetExists(challengeId: string): Promise<boolean> {
    const result = await this.pool.query("select 1 from creator_challenges where id = $1", [challengeId]);
    return result.rowCount !== 0;
  }

  async createReport(input: {
    reporterId: string;
    targetType: ReportTargetType;
    targetId: string;
    category: ReportCategory;
    comment: string | null;
  }): Promise<ReportRecord> {
    const result = await this.pool.query<ReportRow>(
      `insert into reports (reporter_id, target_type, target_id, category, comment)
       values ($1, $2, $3, $4, $5)
       on conflict (reporter_id, target_type, target_id, category) do update
         set comment = coalesce(reports.comment, excluded.comment)
       returning id, reporter_id, target_type, target_id, category, comment, status, created_at`,
      [input.reporterId, input.targetType, input.targetId, input.category, input.comment],
    );
    return toReport(result.rows[0]!);
  }

  async reports(cursor: ContentCursor | null, limit: number): Promise<ReportRecord[]> {
    const result = await this.pool.query<ReportRow>(
      `select id, reporter_id, target_type, target_id, category, comment, status, created_at
       from reports where status = 'open'
         and ($1::timestamptz is null or (created_at, id) > ($1::timestamptz, $2::uuid))
       order by created_at, id limit $3`,
      [cursor?.createdAt ?? null, cursor?.id ?? null, limit + 1],
    );
    return result.rows.map(toReport);
  }

  async reportInTransaction(tx: DatabaseTransaction, reportId: string): Promise<ReportRecord | null> {
    const result = await tx.query<ReportRow>(
      `select id, reporter_id, target_type, target_id, category, comment, status, created_at
       from reports where id = $1 for update`,
      [reportId],
    );
    return result.rows[0] ? toReport(result.rows[0]) : null;
  }

  async findDecision(reportId: string): Promise<{ action: string } | null> {
    const result = await this.pool.query<{ action: string }>(
      "select action from moderation_actions where report_id = $1",
      [reportId],
    );
    return result.rows[0] ?? null;
  }

  async recordDecisionInTransaction(
    tx: DatabaseTransaction,
    input: {
      reportId: string;
      moderatorId: string;
      targetType: ReportTargetType;
      targetId: string;
      action: "dismiss" | "hide" | "restore" | "suspend_7_days";
      reason: string;
      correlationId: string;
    },
  ): Promise<void> {
    const status = input.action === "dismiss" ? "dismissed" : "resolved";
    const updated = await tx.query(
      `update reports
       set status = $2, resolved_at = now(), resolved_by = $3, resolution_action = $4
       where id = $1 and status = 'open'`,
      [input.reportId, status, input.moderatorId, input.action],
    );
    if (updated.rowCount !== 1) throw new NotFoundException("Ce signalement a déjà été traité.");
    await tx.query(
      `insert into moderation_actions
        (report_id, moderator_id, target_type, target_id, action, reason, correlation_id)
       values ($1, $2, $3, $4, $5, $6, $7)`,
      [
        input.reportId,
        input.moderatorId,
        input.targetType,
        input.targetId,
        input.action,
        input.reason,
        input.correlationId,
      ],
    );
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
}

function toReport(row: ReportRow): ReportRecord {
  return {
    id: row.id,
    reporterId: row.reporter_id,
    targetType: row.target_type,
    targetId: row.target_id,
    category: row.category,
    comment: row.comment,
    status: row.status,
    createdAt: row.created_at,
  };
}
