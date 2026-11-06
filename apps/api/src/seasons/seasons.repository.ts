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

  private beninWeekStart(now: Date): Date {
    const beninTime = new Date(now.getTime() + 60 * 60 * 1000);
    beninTime.setUTCHours(0, 0, 0, 0);
    beninTime.setUTCDate(beninTime.getUTCDate() - ((beninTime.getUTCDay() + 6) % 7));
    return new Date(beninTime.getTime() - 60 * 60 * 1000);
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

  async currentSeason(now: Date): Promise<SeasonRecord | null> {
    const result = await this.pool.query<{
      id: string;
      name: string;
      starts_at: Date;
      ends_at: Date;
      status: SeasonRecord["status"];
      participant_count: number;
    }>(
      `select id, name, starts_at, ends_at, status, participant_count
       from seasons
       where (status = 'active' and ends_at >= $1)
          or (status = 'scheduled' and starts_at >= $1)
          or status = 'completed'
       order by case status when 'active' then 0 when 'scheduled' then 1 else 2 end,
                case when status = 'completed' then ends_at end desc,
                starts_at, id
       limit 1`,
      [now],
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

  async creatorRanking(
    seasonId: string,
    period: "week" | "season",
    now: Date,
    startsAt: Date,
    endsAt: Date,
  ): Promise<Array<{ creatorId: string; wins: number; votesReceived: number; winStreak: number }>> {
    const from = period === "week" ? this.beninWeekStart(now) : startsAt;
    const to = period === "week" ? now : endsAt;
    const result = await this.pool.query<{
      creator_id: string;
      wins: number;
      votes_received: number;
      win_streak: number;
    }>(
      `select participant.creator_id,
              count(*) filter (
                where sm.winner_id = participant.creator_id
                  and sm.scheduled_at >= $2 and sm.scheduled_at <= $3
              )::int as wins,
              coalesce(sum(
                case when sm.battle_id is not null then
                  (select count(*) from votes vote
                   where vote.battle_id = sm.battle_id
                     and vote.cast_at >= $2 and vote.cast_at <= $3
                     and ((vote.side = 'A' and sm.creator_a_id = participant.creator_id)
                       or (vote.side = 'B' and sm.creator_b_id = participant.creator_id)))
                else 0 end
                +
                case when sm.duel_id is not null then
                  (select count(*) from duel_votes vote
                   where vote.duel_id = sm.duel_id
                     and vote.created_at >= $2 and vote.created_at <= $3
                     and vote.candidate_id = participant.creator_id)
                else 0 end
              ), 0)::int as votes_received,
              (select count(*)::int
               from season_matches recent
               where recent.season_id = participant.season_id
                 and recent.status = 'completed'
                 and recent.winner_id = participant.creator_id
                 and recent.scheduled_at >= $2 and recent.scheduled_at <= $3
                 and recent.round > coalesce((
                   select max(lost.round) from season_matches lost
                   where lost.season_id = participant.season_id
                     and lost.status = 'completed'
                     and lost.creator_a_id = participant.creator_id
                     and lost.winner_id <> participant.creator_id
                     and lost.scheduled_at >= $2 and lost.scheduled_at <= $3
                 ), 0)
                 and recent.round > coalesce((
                   select max(lost.round) from season_matches lost
                   where lost.season_id = participant.season_id
                     and lost.status = 'completed'
                     and lost.creator_b_id = participant.creator_id
                     and lost.winner_id <> participant.creator_id
                     and lost.scheduled_at >= $2 and lost.scheduled_at <= $3
                 ), 0)
              ) as win_streak
       from season_participants participant
       left join season_matches sm
         on sm.season_id = participant.season_id
        and sm.status = 'completed'
       where participant.season_id = $1
         and (sm.creator_a_id = participant.creator_id or sm.creator_b_id = participant.creator_id
              or sm.id is null)
       group by participant.season_id, participant.creator_id
       order by wins desc, votes_received desc, participant.creator_id`,
      [seasonId, from, to],
    );
    return result.rows.map((row) => ({
      creatorId: row.creator_id,
      wins: row.wins,
      votesReceived: row.votes_received,
      winStreak: row.win_streak,
    }));
  }

  async voterRanking(
    seasonId: string,
    viewerId: string,
    period: "week" | "season",
    now: Date,
    startsAt: Date,
    endsAt: Date,
    limit: number,
  ): Promise<{ items: Array<{ userId: string; rank: number; flair: number }>; myRank: number | null }> {
    const from = period === "week" ? this.beninWeekStart(now) : startsAt;
    const to = period === "week" ? now : endsAt;
    const result = await this.pool.query<{
      user_id: string;
      rank: number;
      flair: number;
    }>(
      `with eligible_voters as (
         select subject_id as user_id
         from glory_subjects where family = 'voter'
         union
         select user_id from season_voter_credits where season_id = $1
       ), balances as (
         select eligible.user_id,
                greatest(coalesce(sum(ledger.delta), 0), 0)::int as flair
         from eligible_voters eligible
         left join flair_ledger ledger
           on ledger.user_id = eligible.user_id
          and ledger.created_at >= $3 and ledger.created_at <= $4
         group by eligible.user_id
       ), ranked as (
         select user_id, flair,
                row_number() over (order by flair desc, user_id)::int as rank
         from balances
       )
       select user_id, rank, flair
       from ranked
       where rank <= $5 or user_id = $2
       order by rank`,
      [seasonId, viewerId, from, to, limit],
    );
    const items = result.rows.map((row) => ({
      userId: row.user_id,
      rank: row.rank,
      flair: row.flair,
    }));
    return {
      items,
      myRank: items.find((item) => item.userId === viewerId)?.rank ?? null,
    };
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

  async battleIdsForSeason(
    seasonId: string,
    from: Date,
    to: Date,
  ): Promise<string[]> {
    const result = await this.pool.query<{ battle_id: string }>(
      `select battle_id from season_matches
       where season_id = $1 and battle_id is not null and status = 'completed'
         and scheduled_at >= $2 and scheduled_at <= $3
       order by round, position`,
      [seasonId, from, to],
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

  async creditsRollDetails(seasonId: string): Promise<{
    seasonName: string;
    voteCount: string;
    championName: string | null;
    creatorNames: string[];
    juryNames: string[];
    peopleJuryNames: string[];
    decisiveVoiceNames: string[];
    finalEventId: string | null;
    finalEventType: "battle" | "duel" | null;
  } | null> {
    const season = await this.pool.query<{
      name: string;
      vote_count: string;
      champion_name: string | null;
      final_battle_id: string | null;
      final_duel_id: string | null;
    }>(
      `select s.name,
              coalesce((
                select sum(
                  case when match.battle_id is not null then
                    (select count(*) from votes where battle_id = match.battle_id)
                  else 0 end
                  +
                  case when match.duel_id is not null then
                    (select count(*) from duel_votes where duel_id = match.duel_id)
                  else 0 end
                )
                from season_matches match
                where match.season_id = s.id and match.status = 'completed'
              ), 0)::text as vote_count,
              champion.pseudo as champion_name,
              final.battle_id as final_battle_id,
              final.duel_id as final_duel_id
       from seasons s
       left join lateral (
         select winner_id, battle_id, duel_id
         from season_matches
         where season_id = s.id
         order by round desc, position
         limit 1
       ) final on true
       left join users champion on champion.id = final.winner_id
       where s.id = $1`,
      [seasonId],
    );
    const row = season.rows[0];
    if (!row) return null;
    const creatorNames = await this.pool.query<{ pseudo: string }>(
      `select u.pseudo
       from season_participants participant
       join users u on u.id = participant.creator_id
       where participant.season_id = $1
       order by participant.seed`,
      [seasonId],
    );
    const finalEventId = row.final_battle_id ?? row.final_duel_id;
    const finalEventType = row.final_battle_id
      ? "battle"
      : row.final_duel_id
        ? "duel"
        : null;
    const [juryNames, peopleJuryNames, decisiveVoiceNames] = row.final_battle_id
      ? await Promise.all([
          this.pool.query<{ pseudo: string }>(
            `select u.pseudo
             from battles b
             cross join lateral unnest(b.jurors) jury(user_id)
             join users u on u.id::text = jury.user_id
             where b.id = $1
             order by u.pseudo`,
            [row.final_battle_id],
          ),
          this.pool.query<{ pseudo: string }>(
            `select u.pseudo
             from people_jury_draws draw
             join people_jury_invitations invitation on invitation.draw_id = draw.id
             join users u on u.id = invitation.user_id
             where draw.battle_id = $1 and draw.status = 'revealed'
               and invitation.status = 'accepted'
             order by invitation.invitation_order`,
            [row.final_battle_id],
          ),
          this.pool.query<{ pseudo: string }>(
            `select distinct u.pseudo
             from notifications notification
             join users u on u.id = notification.recipient_id
             where notification.category = 'decisive_vote'
               and notification.route_type = 'ceremony'
               and notification.route_id = $1
             order by u.pseudo`,
            [row.final_battle_id],
          ),
        ])
      : row.final_duel_id
        ? await Promise.all([
            Promise.resolve({ rows: [] as Array<{ pseudo: string }> }),
            Promise.resolve({ rows: [] as Array<{ pseudo: string }> }),
            this.pool.query<{ pseudo: string }>(
              `select distinct u.pseudo
               from notifications notification
               join users u on u.id = notification.recipient_id
               where notification.category = 'decisive_vote'
                 and notification.route_type = 'ceremony'
                 and notification.route_id = $1
               order by u.pseudo`,
              [row.final_duel_id],
            ),
          ])
        : [
            { rows: [] as Array<{ pseudo: string }> },
            { rows: [] as Array<{ pseudo: string }> },
            { rows: [] as Array<{ pseudo: string }> },
          ];
    return {
      seasonName: row.name,
      voteCount: row.vote_count,
      championName: row.champion_name,
      creatorNames: creatorNames.rows.map(({ pseudo }) => pseudo),
      juryNames: juryNames.rows.map(({ pseudo }) => pseudo),
      peopleJuryNames: peopleJuryNames.rows.map(({ pseudo }) => pseudo),
      decisiveVoiceNames: decisiveVoiceNames.rows.map(({ pseudo }) => pseudo),
      finalEventId,
      finalEventType,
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

  async activateDueMatches(now: Date): Promise<number> {
    return this.transaction(async (tx) => {
      const result = await tx.query<{ season_id: string }>(
        `update season_matches match
         set status = 'live'
         from seasons season
         where match.season_id = season.id
           and match.status = 'ready'
           and (match.duel_id is not null or match.battle_id is not null)
           and match.scheduled_at <= $1
           and season.status in ('scheduled', 'active')
         returning match.season_id`,
        [now],
      );
      const seasonIds = [...new Set(result.rows.map((row) => row.season_id))];
      if (seasonIds.length > 0) {
        await tx.query(
        `update seasons set status = 'active'
         where id = any($1::uuid[]) and status = 'scheduled'`,
        [seasonIds],
      );
      }
      return result.rowCount ?? 0;
    });
  }

  async matchParticipants(
    seasonId: string,
    matchId: string,
  ): Promise<{ creatorAId: string; creatorBId: string } | null> {
    const result = await this.pool.query<{
      creator_a_id: string | null;
      creator_b_id: string | null;
    }>(
      `select creator_a_id, creator_b_id from season_matches
       where season_id = $1 and id = $2`,
      [seasonId, matchId],
    );
    const row = result.rows[0];
    return row?.creator_a_id && row.creator_b_id
      ? { creatorAId: row.creator_a_id, creatorBId: row.creator_b_id }
      : null;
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
