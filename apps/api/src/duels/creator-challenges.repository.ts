import { ConflictException, Inject, Injectable } from "@nestjs/common";
import type { Pool } from "pg";
import { DB_POOL, type DatabaseTransaction } from "../db/database.ts";

export type CreatorChallengeStatus = "pending" | "accepted" | "rejected" | "expired" | "scheduled";

export interface CreatorChallenge {
  id: string;
  challengerId: string;
  challengerName: string;
  challengedId: string;
  challengedName: string;
  question: string;
  mediaId: string;
  responseMediaId: string | null;
  status: CreatorChallengeStatus;
  expiresAt: Date;
  createdAt: Date;
  scheduledDuelId: string | null;
}

interface CreatorChallengeRow {
  id: string;
  challenger_id: string;
  challenger_name: string;
  challenged_id: string;
  challenged_name: string;
  question: string;
  media_id: string;
  response_media_id: string | null;
  status: CreatorChallengeStatus;
  expires_at: Date;
  created_at: Date;
  scheduled_duel_id: string | null;
}

@Injectable()
export class CreatorChallengesRepository {
  private readonly pool: Pool;

  constructor(@Inject(DB_POOL) pool: Pool) {
    this.pool = pool;
  }

  async create(input: {
    id: string;
    challengerId: string;
    challengedId: string;
    question: string;
    mediaId: string;
    idempotencyKey: string;
    now: Date;
  }): Promise<CreatorChallenge> {
    const client = await this.pool.connect();
    try {
      await client.query("begin");
      await client.query("select id from users where id = $1 for update", [input.challengerId]);
      const prior = await client.query<CreatorChallengeRow>(
        `${CREATOR_CHALLENGE_SELECT}
         where c.challenger_id = $1 and c.idempotency_key = $2`,
        [input.challengerId, input.idempotencyKey],
      );
      if (prior.rows[0]) {
        await client.query("commit");
        return toChallenge(prior.rows[0]);
      }
      const pending = await client.query<{ count: number }>(
        `select count(*)::int as count from creator_challenges
         where challenger_id = $1 and status = 'pending' and expires_at > $2`,
        [input.challengerId, input.now],
      );
      if ((pending.rows[0]?.count ?? 0) >= 3) {
        throw new ConflictException("Tu as déjà trois défis en attente.");
      }
      const inserted = await client.query(
        `insert into creator_challenges
          (id, challenger_id, challenged_id, question, media_id, idempotency_key, expires_at)
         values ($1, $2, $3, $4, $5, $6, $7::timestamptz + interval '48 hours')
         returning id`,
        [
          input.id,
          input.challengerId,
          input.challengedId,
          input.question,
          input.mediaId,
          input.idempotencyKey,
          input.now,
        ],
      );
      const result = await client.query<CreatorChallengeRow>(
        `${CREATOR_CHALLENGE_SELECT} where c.id = $1`,
        [inserted.rows[0]?.id],
      );
      if (!result.rows[0]) throw new Error("Le défi créé est introuvable.");
      await client.query("commit");
      return toChallenge(result.rows[0]);
    } catch (error) {
      await client.query("rollback");
      throw error;
    } finally {
      client.release();
    }
  }

  async listForUser(userId: string, now: Date): Promise<CreatorChallenge[]> {
    await this.pool.query(
      `update creator_challenges set status = 'expired', responded_at = $2
       where status = 'pending' and expires_at <= $2 and (challenger_id = $1 or challenged_id = $1)`,
      [userId, now],
    );
    const result = await this.pool.query<CreatorChallengeRow>(
      `${CREATOR_CHALLENGE_SELECT}
       where c.challenger_id = $1 or c.challenged_id = $1
       order by c.created_at desc, c.id desc
       limit 100`,
      [userId],
    );
    return result.rows.map(toChallenge);
  }

  async respond(
    challengeId: string,
    challengedId: string,
    status: "accepted" | "rejected",
    responseMediaId: string | null,
    now: Date,
  ): Promise<CreatorChallenge | null> {
    const outcome = await this.transaction(async (tx) => {
      const locked = await tx.query<CreatorChallengeRow>(
        `${CREATOR_CHALLENGE_SELECT} where c.id = $1 for update of c`,
        [challengeId],
      );
      const current = locked.rows[0];
      if (!current || current.challenged_id !== challengedId) {
        return { expired: false, challenge: null };
      }
      if (current.status !== "pending") {
        if (current.status === status) {
          return { expired: false, challenge: toChallenge(current) };
        }
        throw new ConflictException("Ce défi a déjà reçu une réponse.");
      }
      if (current.expires_at <= now) {
        await tx.query(
          "update creator_challenges set status = 'expired', responded_at = $2 where id = $1",
          [challengeId, now],
        );
        return { expired: true, challenge: null };
      }
      await tx.query(
        `update creator_challenges
         set status = $2, response_media_id = $3, responded_at = $4
         where id = $1`,
        [challengeId, status, responseMediaId, now],
      );
      const updated = await tx.query<CreatorChallengeRow>(
        `${CREATOR_CHALLENGE_SELECT} where c.id = $1`,
        [challengeId],
      );
      return {
        expired: false,
        challenge: updated.rows[0] ? toChallenge(updated.rows[0]) : null,
      };
    });
    if (outcome.expired) {
      throw new ConflictException("Le délai de réponse à ce défi est dépassé.");
    }
    return outcome.challenge;
  }

  async acceptedForRegie(): Promise<CreatorChallenge[]> {
    const result = await this.pool.query<CreatorChallengeRow>(
      `${CREATOR_CHALLENGE_SELECT}
       where c.status = 'accepted'
       order by c.responded_at, c.id
       limit 100`,
    );
    return result.rows.map(toChallenge);
  }

  async scheduleInTransaction(
    tx: DatabaseTransaction,
    challengeId: string,
    duelId: string,
    scheduledAt: Date,
    duel: {
      question: string;
      category: string;
      opensAt: Date;
      closesAt: Date;
      verdictAt: Date;
      createdBy: string;
      creatorAId: string;
      campAName: string;
      campAColorId: string;
      mediaAId: string;
      creatorBId: string;
      campBName: string;
      campBColorId: string;
      mediaBId: string;
    },
  ): Promise<{ duelId: string; alreadyScheduled: boolean }> {
    const locked = await tx.query<CreatorChallengeRow>(
      `${CREATOR_CHALLENGE_SELECT} where c.id = $1 for update of c`,
      [challengeId],
    );
    const challenge = locked.rows[0];
    if (!challenge) throw new ConflictException("Ce défi est introuvable.");
    if (challenge.status === "scheduled" && challenge.scheduled_duel_id) {
      return { duelId: challenge.scheduled_duel_id, alreadyScheduled: true };
    }
    if (
      challenge.status !== "accepted" ||
      challenge.response_media_id !== duel.mediaBId ||
      challenge.media_id !== duel.mediaAId ||
      challenge.challenger_id !== duel.creatorAId ||
      challenge.challenged_id !== duel.creatorBId
    ) {
      throw new ConflictException("Ce défi n’est pas prêt à être programmé.");
    }
    await tx.query(
      `insert into duels
        (id, question, category, opens_at, voting_closes_at, verdict_at, created_by)
       values ($1, $2, $3, $4, $5, $6, $7)`,
      [duelId, duel.question, duel.category, duel.opensAt, duel.closesAt, duel.verdictAt, duel.createdBy],
    );
    await tx.query(
      `insert into duel_candidates (duel_id, creator_id, media_id, side, camp_name, camp_color_id)
       values ($1, $2, $3, 'A', $4, $5), ($1, $6, $7, 'B', $8, $9)`,
      [
        duelId,
        duel.creatorAId,
        duel.mediaAId,
        duel.campAName,
        duel.campAColorId,
        duel.creatorBId,
        duel.mediaBId,
        duel.campBName,
        duel.campBColorId,
      ],
    );
    await tx.query(
      `update creator_challenges
       set status = 'scheduled', scheduled_duel_id = $2, scheduled_at = $3
       where id = $1 and status = 'accepted'`,
      [challengeId, duelId, scheduledAt],
    );
    return { duelId, alreadyScheduled: false };
  }

  async transaction<T>(work: (tx: DatabaseTransaction) => Promise<T>): Promise<T> {
    const client = await this.pool.connect();
    try {
      await client.query("begin");
      const value = await work(client);
      await client.query("commit");
      return value;
    } catch (error) {
      await client.query("rollback");
      throw error;
    } finally {
      client.release();
    }
  }
}

const CREATOR_CHALLENGE_SELECT = `select c.id, c.challenger_id, a.pseudo as challenger_name,
       c.challenged_id, b.pseudo as challenged_name, c.question, c.media_id,
       c.response_media_id, c.status, c.expires_at, c.created_at, c.scheduled_duel_id
       from creator_challenges c
       join users a on a.id = c.challenger_id
       join users b on b.id = c.challenged_id`;

function toChallenge(row: CreatorChallengeRow): CreatorChallenge {
  return {
    id: row.id,
    challengerId: row.challenger_id,
    challengerName: row.challenger_name,
    challengedId: row.challenged_id,
    challengedName: row.challenged_name,
    question: row.question,
    mediaId: row.media_id,
    responseMediaId: row.response_media_id,
    status: row.status,
    expiresAt: row.expires_at,
    createdAt: row.created_at,
    scheduledDuelId: row.scheduled_duel_id,
  };
}
