import { ConflictException, Inject, Injectable } from "@nestjs/common";
import type { Pool, PoolClient } from "pg";
import { DB_POOL, type DatabaseTransaction } from "../db/database.ts";
import {
  seasonNextMatch,
  seasonWinnerForAbandonment,
  type SeasonMatchSeed,
} from "./seasons.ts";

export interface SeasonRecord {
  id: string;
  name: string;
  startsAt: Date;
  endsAt: Date;
  status: "scheduled" | "active" | "completed" | "cancelled";
  participantCount: number;
}

export interface SeasonMatchRecord extends SeasonMatchSeed {
  id: string;
  seasonId: string;
  status: "scheduled" | "ready" | "live" | "completed" | "cancelled";
  winnerId: string | null;
  battleId: string | null;
  duelId: string | null;
}

@Injectable()
export class SeasonsRepository {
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

  async createSeason(input: {
    id: string;
    name: string;
    startsAt: Date;
    endsAt: Date;
    createdBy: string;
    participantIds: readonly string[];
    matches: readonly (SeasonMatchSeed & { id: string })[];
  }): Promise<SeasonRecord> {
    return this.transaction(async (tx) => {
      const created = await tx.query<{
        id: string;
        name: string;
        starts_at: Date;
        ends_at: Date;
        status: SeasonRecord["status"];
        participant_count: number;
      }>(
        `insert into seasons (id, name, starts_at, ends_at, participant_count, created_by)
         values ($1, $2, $3, $4, $5, $6)
         returning id, name, starts_at, ends_at, status, participant_count`,
        [input.id, input.name, input.startsAt, input.endsAt, input.participantIds.length, input.createdBy],
      );
      for (let seed = 0; seed < input.participantIds.length; seed += 1) {
        await tx.query(
          "insert into season_participants (season_id, creator_id, seed) values ($1, $2, $3)",
          [input.id, input.participantIds[seed], seed],
        );
      }
      for (const match of input.matches) {
        await tx.query(
          `insert into season_matches
             (id, season_id, round, position, creator_a_id, creator_b_id, scheduled_at)
           values ($1, $2, $3, $4, $5, $6, $7)`,
          [
            match.id,
            input.id,
            match.round,
            match.position,
            match.creatorAId,
            match.creatorBId,
            match.scheduledAt,
          ],
        );
      }
      const row = created.rows[0]!;
      return {
        id: row.id,
        name: row.name,
        startsAt: row.starts_at,
        endsAt: row.ends_at,
        status: row.status,
        participantCount: row.participant_count,
      };
    });
  }

  async season(id: string): Promise<SeasonRecord | null> {
    const result = await this.pool.query<{
      id: string;
      name: string;
      starts_at: Date;
      ends_at: Date;
      status: SeasonRecord["status"];
      participant_count: number;
    }>(
      `select id, name, starts_at, ends_at, status, participant_count
       from seasons where id = $1`,
      [id],
    );
    const row = result.rows[0];
    return row
      ? {
          id: row.id,
          name: row.name,
          startsAt: row.starts_at,
          endsAt: row.ends_at,
          status: row.status,
          participantCount: row.participant_count,
        }
      : null;
  }

  async matches(seasonId: string): Promise<SeasonMatchRecord[]> {
    const result = await this.pool.query<{
      id: string;
      season_id: string;
      round: number;
      position: number;
      creator_a_id: string | null;
      creator_b_id: string | null;
      winner_id: string | null;
      scheduled_at: Date | null;
      status: SeasonMatchRecord["status"];
      battle_id: string | null;
      duel_id: string | null;
    }>(
      `select id, season_id, round, position, creator_a_id, creator_b_id,
              winner_id, scheduled_at, status, battle_id, duel_id
       from season_matches where season_id = $1 order by round, position`,
      [seasonId],
    );
    return result.rows.map((row) => ({
      id: row.id,
      seasonId: row.season_id,
      round: row.round,
      position: row.position,
      creatorAId: row.creator_a_id,
      creatorBId: row.creator_b_id,
      winnerId: row.winner_id,
      scheduledAt: row.scheduled_at,
      status: row.status,
      battleId: row.battle_id,
      duelId: row.duel_id,
    }));
  }

  async matchesPage(
    seasonId: string,
    cursor: { round: number; position: number } | null,
    limit: number,
  ): Promise<{ items: SeasonMatchRecord[]; hasMore: boolean }> {
    const result = await this.pool.query<{
      id: string;
      season_id: string;
      round: number;
      position: number;
      creator_a_id: string | null;
      creator_b_id: string | null;
      winner_id: string | null;
      scheduled_at: Date | null;
      status: SeasonMatchRecord["status"];
      battle_id: string | null;
      duel_id: string | null;
    }>(
      `select id, season_id, round, position, creator_a_id, creator_b_id,
              winner_id, scheduled_at, status, battle_id, duel_id
       from season_matches
       where season_id = $1
         and ($2::integer is null or (round, position) > ($2::integer, $3::integer))
       order by round, position
       limit $4`,
      [seasonId, cursor?.round ?? null, cursor?.position ?? null, limit + 1],
    );
    const hasMore = result.rows.length > limit;
    const rows = hasMore ? result.rows.slice(0, limit) : result.rows;
    return {
      hasMore,
      items: rows.map((row) => ({
        id: row.id,
        seasonId: row.season_id,
        round: row.round,
        position: row.position,
        creatorAId: row.creator_a_id,
        creatorBId: row.creator_b_id,
        winnerId: row.winner_id,
        scheduledAt: row.scheduled_at,
        status: row.status,
        battleId: row.battle_id,
        duelId: row.duel_id,
      })),
    };
  }

  async seasonParticipants(seasonId: string): Promise<string[]> {
    const result = await this.pool.query<{ creator_id: string }>(
      `select creator_id from season_participants where season_id = $1 order by seed`,
      [seasonId],
    );
    return result.rows.map((row) => row.creator_id);
  }

  async battleIdsForSeason(seasonId: string): Promise<string[]> {
    const result = await this.pool.query<{ battle_id: string }>(
      `select battle_id from season_matches
       where season_id = $1 and battle_id is not null and status = 'completed'
       order by round, position`,
      [seasonId],
    );
    return result.rows.map((row) => row.battle_id);
  }

  async matchForEventInTransaction(
    tx: DatabaseTransaction,
    sourceType: "battle" | "duel",
    sourceId: string,
  ): Promise<{ seasonId: string; matchId: string } | null> {
    const column = sourceType === "battle" ? "battle_id" : "duel_id";
    const result = await tx.query<{ season_id: string; id: string }>(
      `select season_id, id from season_matches where ${column} = $1 for update`,
      [sourceId],
    );
    const row = result.rows[0];
    return row ? { seasonId: row.season_id, matchId: row.id } : null;
  }

  async matchParticipantsInTransaction(
    tx: DatabaseTransaction,
    matchId: string,
  ): Promise<{ creatorAId: string; creatorBId: string } | null> {
    const result = await tx.query<{ creatorAId: string | null; creatorBId: string | null }>(
      `select creator_a_id as "creatorAId", creator_b_id as "creatorBId"
       from season_matches where id = $1`,
      [matchId],
    );
    const row = result.rows[0];
    return row?.creatorAId && row.creatorBId
      ? { creatorAId: row.creatorAId, creatorBId: row.creatorBId }
      : null;
  }

  async voterCreditsPage(
    seasonId: string,
    cursor: string | null,
    limit: number,
  ) {
    const result = await this.pool.query<{
      user_id: string;
      display_name: string;
      credited_at: Date;
    }>(
      `select user_id, display_name, credited_at
       from season_voter_credits
       where season_id = $1
         and ($2::uuid is null or user_id > $2::uuid)
       order by user_id
       limit $3`,
      [seasonId, cursor, limit + 1],
    );
    const hasMore = result.rows.length > limit;
    const rows = hasMore ? result.rows.slice(0, limit) : result.rows;
    return {
      hasMore,
      items: rows.map((row) => ({
        userId: row.user_id,
        displayName: row.display_name,
        creditedAt: row.credited_at,
      })),
    };
  }

  async attachBattleInTransaction(tx: DatabaseTransaction, matchId: string, battleId: string): Promise<boolean> {
    const updated = await tx.query(
      `update season_matches set battle_id = $2, status = 'ready'
       where id = $1 and status in ('scheduled', 'ready') and battle_id is null and duel_id is null
       returning id`,
      [matchId, battleId],
    );
    if (updated.rowCount === 1) return true;
    const existing = await tx.query<{ battle_id: string | null }>(
      `select battle_id from season_matches where id = $1`,
      [matchId],
    );
    if (existing.rows[0]?.battle_id === battleId) return false;
    throw new ConflictException("La bataille ne peut pas être associée à ce match de saison.");
  }

  async attachDuelInTransaction(tx: DatabaseTransaction, matchId: string, duelId: string): Promise<boolean> {
    const updated = await tx.query(
      `update season_matches set duel_id = $2, status = 'ready'
       where id = $1 and status in ('scheduled', 'ready') and battle_id is null and duel_id is null
       returning id`,
      [matchId, duelId],
    );
    if (updated.rowCount === 1) return true;
    const existing = await tx.query<{ duel_id: string | null }>(
      `select duel_id from season_matches where id = $1`,
      [matchId],
    );
    if (existing.rows[0]?.duel_id === duelId) return false;
    throw new ConflictException("Le duel ne peut pas être associé à ce match de saison.");
  }

  async startMatchInTransaction(
    tx: DatabaseTransaction,
    matchId: string,
    now: Date,
  ): Promise<boolean> {
    const result = await tx.query<{ season_id: string }>(
      `update season_matches set status = 'live'
       where id = $1 and status = 'ready'
         and creator_a_id is not null and creator_b_id is not null
         and (scheduled_at is null or scheduled_at <= $2)
       returning season_id`,
      [matchId, now],
    );
    if (result.rowCount === 1) {
      await tx.query(
        `update seasons set status = 'active' where id = $1 and status = 'scheduled'`,
        [result.rows[0]!.season_id],
      );
      return true;
    }
    const current = await tx.query<{ status: SeasonMatchRecord["status"] }>(
      `select status from season_matches where id = $1`,
      [matchId],
    );
    if (current.rows[0]?.status === "live") return false;
    throw new ConflictException("Le match n’est pas prêt ou son horaire n’est pas atteint.");
  }

  async applyOutcomeInTransaction(
    tx: DatabaseTransaction,
    input: {
      seasonId: string;
      matchId: string;
      sourceType: "battle" | "duel" | "abandonment";
      sourceId: string;
      winnerId: string | null;
      abandonedCreatorId: string | null;
      voterCredits: readonly { userId: string; displayName: string }[];
    },
  ): Promise<boolean> {
    const matchResult = await tx.query<{
      round: number;
      position: number;
      creator_a_id: string | null;
      creator_b_id: string | null;
      winner_id: string | null;
      status: SeasonMatchRecord["status"];
      battle_id: string | null;
      duel_id: string | null;
    }>(
      `select round, position, creator_a_id, creator_b_id, winner_id, status, battle_id, duel_id
       from season_matches where id = $1 and season_id = $2 for update`,
      [input.matchId, input.seasonId],
    );
    const match = matchResult.rows[0];
    if (!match) throw new ConflictException("Le match n’appartient pas à cette saison.");
    let winnerId = input.winnerId;
    if (input.sourceType === "abandonment") {
      if (!input.abandonedCreatorId || !match.creator_a_id || !match.creator_b_id) {
        throw new ConflictException("Les deux créateurs doivent être connus pour confirmer un abandon.");
      }
      winnerId = seasonWinnerForAbandonment(
        match.creator_a_id,
        match.creator_b_id,
        input.abandonedCreatorId,
      );
    } else if (winnerId === null) {
      throw new ConflictException("Le gagnant du match est requis.");
    }
    if (
      winnerId !== match.creator_a_id &&
      winnerId !== match.creator_b_id
    ) {
      throw new ConflictException("Le gagnant officiel ne participe pas à ce match.");
    }
    if (
      (input.sourceType === "battle" && match.battle_id !== input.sourceId) ||
      (input.sourceType === "duel" && match.duel_id !== input.sourceId)
    ) {
      throw new ConflictException("Le résultat ne correspond pas à l’événement associé au match.");
    }
    if (input.abandonedCreatorId !== null) {
      if (
        input.sourceType !== "abandonment" ||
        (input.abandonedCreatorId !== match.creator_a_id && input.abandonedCreatorId !== match.creator_b_id) ||
        input.abandonedCreatorId === winnerId
      ) {
        throw new ConflictException("L’abandon confirmé ne correspond pas au gagnant du match.");
      }
    } else if (input.sourceType === "abandonment") {
      throw new ConflictException("L’identité du créateur qui abandonne est requise.");
    }

    const existing = await tx.query<{ source_type: string; source_id: string; winner_id: string }>(
      `select source_type, source_id, winner_id from season_match_results where match_id = $1`,
      [input.matchId],
    );
    if (existing.rows[0]) {
      if (
        existing.rows[0].source_type === input.sourceType &&
        existing.rows[0].source_id === input.sourceId &&
        existing.rows[0].winner_id === winnerId
      ) {
        return false;
      }
      throw new ConflictException("Un résultat officiel est déjà appliqué à ce match.");
    }
    if (match.status !== "live") {
      throw new ConflictException("Ce match ne peut plus recevoir de résultat.");
    }

    await tx.query(
      `insert into season_match_results
         (match_id, source_type, source_id, winner_id, abandoned_creator_id)
       values ($1, $2, $3, $4, $5)`,
      [input.matchId, input.sourceType, input.sourceId, winnerId, input.abandonedCreatorId],
    );
    for (const voter of input.voterCredits) {
      await tx.query(
        `insert into season_voter_credits (season_id, user_id, display_name)
         values ($1, $2, $3)
         on conflict (season_id, user_id) do nothing`,
        [input.seasonId, voter.userId, voter.displayName],
      );
    }
    await tx.query(
      `update season_matches set winner_id = $2, status = 'completed'
       where id = $1`,
      [input.matchId, winnerId],
    );
    await tx.query(
      `update seasons set status = 'active'
       where id = $1 and status = 'scheduled'`,
      [input.seasonId],
    );

    const nextMatch = seasonNextMatch(match.round, match.position);
    const nextRound = nextMatch.round;
    const nextPosition = nextMatch.position;
    const nextSide = nextMatch.side === "A" ? "creator_a_id" : "creator_b_id";
    const next = await tx.query<{ id: string; creator_a_id: string | null; creator_b_id: string | null }>(
      `select id, creator_a_id, creator_b_id from season_matches
       where season_id = $1 and round = $2 and position = $3 for update`,
      [input.seasonId, nextRound, nextPosition],
    );
    if (next.rows[0]) {
      const currentCreator = next.rows[0][nextSide];
      if (currentCreator !== null && currentCreator !== winnerId) {
        throw new ConflictException("Le créneau du match suivant est déjà attribué à un autre créateur.");
      }
      await tx.query(
        `update season_matches set ${nextSide} = $2
         where id = $1`,
        [next.rows[0].id, winnerId],
      );
      await tx.query(
        `update season_matches set status = 'ready'
         where id = $1 and status = 'scheduled'
           and creator_a_id is not null and creator_b_id is not null`,
        [next.rows[0].id],
      );
    } else {
      const laterMatches = await tx.query(
        `select 1 from season_matches
         where season_id = $1 and id <> $2 and status <> 'completed'
         limit 1`,
        [input.seasonId, input.matchId],
      );
      if (laterMatches.rows.length > 0) {
        throw new ConflictException("Le tableau de la saison est incomplet après ce match.");
      }
      await tx.query(
        `update seasons set status = 'completed'
         where id = $1 and status <> 'cancelled'`,
        [input.seasonId],
      );
    }
    return true;
  }
}
