import { ConflictException, Inject, Injectable } from "@nestjs/common";
import type { Pool, PoolClient, QueryResult } from "pg";
import { DB_POOL, isUniqueViolation, type DatabaseTransaction } from "../db/database.ts";
import type { DuelCursor, SponsorCampaignStatus } from "./duels.ts";

export interface NewDuelRecord {
  id: string;
  question: string;
  category: string;
  opensAt: Date;
  closesAt: Date;
  verdictAt: Date;
  createdBy: string;
  creatorAId: string;
  creatorACampName: string;
  creatorACampColorId: string;
  mediaAId: string;
  creatorBId: string;
  creatorBCampName: string;
  creatorBCampColorId: string;
  mediaBId: string;
}

export interface DuelCandidateRecord {
  id: string;
  name: string;
  side: "A" | "B";
  mediaId: string;
  campName: string;
  campColorId: string;
  avatarMediaId?: string | null;
}

export interface DuelRecord {
  id: string;
  question: string;
  category: string;
  opensAt: Date;
  closesAt: Date;
  verdictAt: Date;
  createdAt: Date;
  candidates: DuelCandidateRecord[];
  voterCount: number;
  voteCandidateId: string | null;
  votesA: number;
  votesB: number;
  pronosticCandidateId: string | null;
  sponsorBrandName: string | null;
  feedRank?: number;
  rankingScore?: number;
}

export interface SponsorCampaignRecord {
  id: string;
  brandName: string;
  duelId: string;
  startsAt: Date;
  endsAt: Date;
  status: SponsorCampaignStatus;
  createdAt: Date;
  updatedAt: Date;
}

interface DuelRow {
  id: string;
  question: string;
  category: string;
  opens_at: Date;
  voting_closes_at: Date;
  verdict_at: Date;
  created_at: Date;
  creator_a_id: string;
  creator_a_name: string;
  creator_a_camp_name: string;
  creator_a_camp_color_id: string;
  media_a_id: string;
  avatar_a_media_id: string | null;
  creator_b_id: string;
  creator_b_name: string;
  creator_b_camp_name: string;
  creator_b_camp_color_id: string;
  media_b_id: string;
  avatar_b_media_id: string | null;
  voter_count: number;
  feed_rank?: number;
  feed_score?: number;
  vote_candidate_id: string | null;
  votes_a: number;
  votes_b: number;
  pronostic_candidate_id: string | null;
  sponsor_brand_name: string | null;
}

export interface VoteReceiptRecord {
  id: string;
  receiptNumber: string;
  createdAt: Date;
  candidateId: string;
}

export interface PronosticRecord {
  candidateId: string;
  createdAt: Date;
}

export interface OfficialDuelSnapshot {
  id: string;
  verdictAt: Date;
  creatorAId: string;
  creatorBId: string;
  votes: Array<{ userId: string; candidateId: string }>;
  predictions: Array<{ userId: string; candidateId: string }>;
}

export interface DuelVerdictCursor {
  verdictAt: Date;
  id: string;
}

@Injectable()
export class DuelsRepository {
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

  async launchedBy(id: string): Promise<{ name: string; isArene: boolean }> {
    const result = await this.pool.query<{ name: string; is_arene: boolean }>(
      `select case when exists (
                select 1 from user_roles ur where ur.user_id = d.created_by and ur.role in ('regie', 'admin')
              ) then 'Arène' else u.pseudo end as name,
              exists (
                select 1 from user_roles ur where ur.user_id = d.created_by and ur.role in ('regie', 'admin')
              ) as is_arene
       from duels d join users u on u.id = d.created_by where d.id = $1`,
      [id],
    );
    if (!result.rows[0]) return { name: "Arène", isArene: true };
    return { name: result.rows[0].name, isArene: result.rows[0].is_arene }; 
  }

  async create(input: NewDuelRecord): Promise<void> {
    const client = await this.pool.connect();
    try {
      await client.query("begin");
      await client.query(
        `insert into duels
           (id, question, category, opens_at, voting_closes_at, verdict_at, created_by)
         values ($1, $2, $3, $4, $5, $6, $7)`,
        [input.id, input.question, input.category, input.opensAt, input.closesAt, input.verdictAt, input.createdBy],
      );
      await client.query(
        `insert into duel_candidates (duel_id, creator_id, media_id, side, camp_name, camp_color_id)
         values ($1, $2, $3, 'A', $4, $5), ($1, $6, $7, 'B', $8, $9)`,
        [
          input.id,
          input.creatorAId,
          input.mediaAId,
          input.creatorACampName,
          input.creatorACampColorId,
          input.creatorBId,
          input.mediaBId,
          input.creatorBCampName,
          input.creatorBCampColorId,
        ],
      );
      await client.query("commit");
    } catch (error) {
      await client.query("rollback");
      throw error;
    } finally {
      client.release();
    }
  }

  async find(id: string, viewerId: string | null, excludedCreatorIds: string[] = []): Promise<DuelRecord | null> {
    const result = await this.pool.query<DuelRow>(
      `${DUEL_SELECT}
       where d.id = $2 and d.status = 'published'
         and not exists (
           select 1 from duel_candidates dc where dc.duel_id = d.id and dc.creator_id = any($3::uuid[])
         )`,
      [viewerId, id, excludedCreatorIds],
    );
    return result.rows[0] ? toDuelRecord(result.rows[0]) : null;
  }

  async findForVerdict(
    id: string,
    viewerId: string,
    excludedCreatorIds: string[],
    now: Date,
  ): Promise<DuelRecord | null> {
    const result = await this.pool.query<DuelRow>(
      `${DUEL_SELECT}
       where d.id = $2 and d.status in ('published', 'completed')
         and d.opens_at <= $4::timestamptz
         and not exists (
           select 1 from duel_candidates dc where dc.duel_id = d.id and dc.creator_id = any($3::uuid[])
         )`,
      [viewerId, id, excludedCreatorIds, now],
    );
    return result.rows[0] ? toDuelRecord(result.rows[0]) : null;
  }

  async verdictsForDay(
    activityDay: string,
    cursor: DuelVerdictCursor | null,
    limit: number,
    viewerId: string,
    excludedCreatorIds: string[],
    now: Date,
  ): Promise<DuelRecord[]> {
    const result = await this.pool.query<DuelRow>(
      `${DUEL_SELECT}
       where d.status in ('published', 'completed')
         and d.opens_at <= $7::timestamptz
         and (d.verdict_at at time zone 'Africa/Porto-Novo')::date = $2::date
         and not exists (
           select 1 from duel_candidates dc where dc.duel_id = d.id and dc.creator_id = any($6::uuid[])
         )
         and ($3::timestamptz is null or (d.verdict_at, d.id) > ($3::timestamptz, $4::uuid))
       order by d.verdict_at, d.id
       limit $5`,
      [viewerId, activityDay, cursor?.verdictAt ?? null, cursor?.id ?? null, limit, excludedCreatorIds, now],
    );
    return result.rows.map(toDuelRecord);
  }

  async regieList(now: Date): Promise<Array<Record<string, unknown>>> {
    const result = await this.pool.query<{
      id: string; question: string; category: string; opens_at: Date; voting_closes_at: Date; verdict_at: Date;
      voter_count: number; status: string; creator_a_id: string; creator_a_name: string;
      creator_a_camp_name: string; creator_a_camp_color_id: string; creator_b_id: string;
      creator_b_name: string; creator_b_camp_name: string; creator_b_camp_color_id: string;
    }>(
      `select d.id, d.question, d.category, d.opens_at, d.voting_closes_at, d.verdict_at,
              (select count(*)::int from duel_votes v where v.duel_id = d.id) as voter_count,
              case when d.verdict_at <= $1 then 'completed'
                   when d.voting_closes_at <= $1 then 'closed'
                   when d.opens_at <= $1 then 'open'
                   else 'scheduled' end as status,
              dc_a.creator_id as creator_a_id, ua.pseudo as creator_a_name,
              dc_a.camp_name as creator_a_camp_name, dc_a.camp_color_id as creator_a_camp_color_id,
              dc_b.creator_id as creator_b_id, ub.pseudo as creator_b_name,
              dc_b.camp_name as creator_b_camp_name, dc_b.camp_color_id as creator_b_camp_color_id
       from duels d
       join duel_candidates dc_a on dc_a.duel_id = d.id and dc_a.side = 'A'
       join duel_candidates dc_b on dc_b.duel_id = d.id and dc_b.side = 'B'
       join users ua on ua.id = dc_a.creator_id
       join users ub on ub.id = dc_b.creator_id
       where d.status in ('published', 'completed')
         and d.opens_at >= (($1::timestamptz at time zone 'Africa/Porto-Novo')::date::timestamp at time zone 'Africa/Porto-Novo')
         and d.opens_at < (((($1::timestamptz at time zone 'Africa/Porto-Novo')::date + interval '8 days'))::timestamp at time zone 'Africa/Porto-Novo')
       order by d.opens_at, d.id`,
      [now],
    );
    return result.rows.map((row) => ({
      id: row.id, question: row.question, category: row.category, opensAt: row.opens_at,
      votingClosesAt: row.voting_closes_at, verdictAt: row.verdict_at, voterCount: row.voter_count, state: row.status,
      creatorA: { id: row.creator_a_id, name: row.creator_a_name, campName: row.creator_a_camp_name, campColorId: row.creator_a_camp_color_id },
      creatorB: { id: row.creator_b_id, name: row.creator_b_name, campName: row.creator_b_camp_name, campColorId: row.creator_b_camp_color_id },
    }));
  }

  async page(
    cursor: DuelCursor | null,
    limit: number,
    now: Date,
    viewerId: string | null,
    excludedCreatorIds: string[] = [],
  ): Promise<DuelRecord[]> {
    const result = await this.pool.query<DuelRow>(
      `${DUEL_SELECT}
       where d.status = 'published'
         and d.opens_at <= $2
         and d.verdict_at > $2
         and not exists (
           select 1 from duel_candidates dc where dc.duel_id = d.id and dc.creator_id = any($6::uuid[])
         )
         and ($3::timestamptz is null or (d.created_at, d.id) < ($3::timestamptz, $4::uuid))
       order by d.created_at desc, d.id desc
       limit $5`,
      [viewerId, now, cursor?.createdAt ?? null, cursor?.id ?? null, limit, excludedCreatorIds],
    );
    return result.rows.map(toDuelRecord);
  }

  async organicFeedPage(
    cursor: DuelCursor | null,
    limit: number,
    now: Date,
    viewerId: string | null,
    excludedCreatorIds: string[] = [],
    followedCreatorIds: string[] | null = null,
    forYou = false,
    snapshotAt?: Date,
  ): Promise<DuelRecord[]> {
    const select = forYou
      ? DUEL_SELECT.replace(
          "select d.id,",
          `select case
                    when $8::boolean
                      and ($9::timestamptz at time zone 'Africa/Porto-Novo')::time < time '20:55'
                      and d.voting_closes_at > $9::timestamptz
                      and not exists (
                        select 1 from duel_votes v
                        where v.duel_id = d.id and v.voter_id = $1
                          and v.created_at <= $9::timestamptz
                      ) then 0
                    when exists (
                      select 1 from duel_candidates fc
                      where fc.duel_id = d.id and fc.creator_id = any($7::uuid[])
                    ) then 1
                    else 2
                  end as feed_rank,
                  (select count(*)::int from duel_votes v where v.duel_id = d.id) as feed_score,
                  d.id,`,
        )
      : DUEL_SELECT;
    const result = await this.pool.query<DuelRow>(
      `${select}
       where d.status = 'published'
         and d.opens_at <= $2
         and d.verdict_at > $2
         and not exists (
           select 1 from duel_candidates dc where dc.duel_id = d.id and dc.creator_id = any($6::uuid[])
         )
         and not exists (
           select 1 from sponsor_campaigns c
           where c.duel_id = d.id and c.status = 'active' and c.starts_at <= $2 and c.ends_at > $2
         )
         and ($7::uuid[] is null or exists (
           select 1 from duel_candidates fc
           where fc.duel_id = d.id and fc.creator_id = any($7::uuid[])
         ))
         and (
           ($8::boolean and (
             case
               when ($9::timestamptz at time zone 'Africa/Porto-Novo')::time < time '20:55'
                 and d.voting_closes_at > $9::timestamptz
                 and not exists (
                   select 1 from duel_votes v
                   where v.duel_id = d.id and v.voter_id = $1 and v.created_at <= $9::timestamptz
                 ) then 0
               when exists (
                 select 1 from duel_candidates fc
                 where fc.duel_id = d.id and fc.creator_id = any($7::uuid[])
               ) then 1
               else 2
             end > coalesce($10::integer, -1)
             or (
               case
                 when ($9::timestamptz at time zone 'Africa/Porto-Novo')::time < time '20:55'
                   and d.voting_closes_at > $9::timestamptz
                   and not exists (
                     select 1 from duel_votes v
                     where v.duel_id = d.id and v.voter_id = $1 and v.created_at <= $9::timestamptz
                   ) then 0
                 when exists (
                   select 1 from duel_candidates fc
                   where fc.duel_id = d.id and fc.creator_id = any($7::uuid[])
                 ) then 1
                 else 2
               end = coalesce($10::integer, -1)
               and (select count(*)::int from duel_votes v where v.duel_id = d.id)
                 < coalesce($11::integer, 2147483647)
             )
             or (
               case
                 when ($9::timestamptz at time zone 'Africa/Porto-Novo')::time < time '20:55'
                   and d.voting_closes_at > $9::timestamptz
                   and not exists (
                     select 1 from duel_votes v
                     where v.duel_id = d.id and v.voter_id = $1 and v.created_at <= $9::timestamptz
                   ) then 0
                 when exists (
                   select 1 from duel_candidates fc
                   where fc.duel_id = d.id and fc.creator_id = any($7::uuid[])
                 ) then 1
                 else 2
               end = coalesce($10::integer, -1)
               and (select count(*)::int from duel_votes v where v.duel_id = d.id)
                 = coalesce($11::integer, 2147483647)
               and ($3::timestamptz is null or (d.created_at, d.id) < ($3::timestamptz, $4::uuid))
             )
           )) or (
             not $8::boolean and
             ($3::timestamptz is null or (d.created_at, d.id) < ($3::timestamptz, $4::uuid))
           )
         )
       order by ${forYou ? "feed_rank asc, feed_score desc," : ""}
                d.created_at desc, d.id desc
       limit $5`,
      [
        viewerId,
        now,
        cursor?.createdAt ?? null,
        cursor?.id ?? null,
        limit,
        excludedCreatorIds,
        followedCreatorIds,
        forYou,
        snapshotAt ?? null,
        cursor?.feedRank ?? null,
        cursor?.feedScore ?? null,
      ],
    );
    return result.rows.map(toDuelRecord);
  }

  async countUnvotedFeedDuels(
    viewerId: string,
    now: Date,
    excludedCreatorIds: string[] = [],
  ): Promise<number> {
    const result = await this.pool.query<{ count: number }>(
      `select count(*)::int as count
       from duels d
       where d.status = 'published'
         and d.opens_at <= $2 and d.voting_closes_at > $2
         and not exists (
           select 1 from duel_votes v where v.duel_id = d.id and v.voter_id = $1
         )
         and not exists (
           select 1 from duel_candidates dc where dc.duel_id = d.id and dc.creator_id = any($3::uuid[])
         )`,
      [viewerId, now, excludedCreatorIds],
    );
    return result.rows[0]?.count ?? 0;
  }

  async countVerdictsForDay(
    activityDay: string,
    now: Date,
    excludedCreatorIds: string[] = [],
  ): Promise<number> {
    const result = await this.pool.query<{ count: number }>(
      `select count(*)::int as count
       from duels d
       where d.status in ('published', 'completed')
         and d.opens_at <= $2 and d.verdict_at <= $2
         and (d.verdict_at at time zone 'Africa/Porto-Novo')::date = $1::date
         and not exists (
           select 1 from duel_candidates dc where dc.duel_id = d.id and dc.creator_id = any($3::uuid[])
         )`,
      [activityDay, now, excludedCreatorIds],
    );
    return result.rows[0]?.count ?? 0;
  }

  async sponsoredFeedPage(
    cursor: DuelCursor | null,
    limit: number,
    now: Date,
    viewerId: string | null,
    excludedCreatorIds: string[] = [],
  ): Promise<DuelRecord[]> {
    const result = await this.pool.query<DuelRow>(
      `${DUEL_SELECT}
       where d.status = 'published'
         and d.opens_at <= $2
         and d.verdict_at > $2
         and not exists (
           select 1 from duel_candidates dc where dc.duel_id = d.id and dc.creator_id = any($6::uuid[])
         )
         and exists (
           select 1 from sponsor_campaigns c
           where c.duel_id = d.id and c.status = 'active' and c.starts_at <= $2 and c.ends_at > $2
         )
         and ($3::timestamptz is null or (d.created_at, d.id) < ($3::timestamptz, $4::uuid))
       order by d.created_at desc, d.id desc
       limit $5`,
      [viewerId, now, cursor?.createdAt ?? null, cursor?.id ?? null, limit, excludedCreatorIds],
    );
    return result.rows.map(toDuelRecord);
  }

  async recordVote(input: {
    duelId: string;
    voterId: string;
    deviceId: string;
    candidateId: string;
    idempotencyKey: string;
  }): Promise<VoteReceiptRecord> {
    return this.transaction((client) => this.recordVoteInTransaction(client, input));
  }

  async recordVoteInTransaction(
    tx: DatabaseTransaction,
    input: {
      duelId: string;
      voterId: string;
      deviceId: string;
      candidateId: string;
      idempotencyKey: string;
    },
  ): Promise<VoteReceiptRecord> {
    const current = await tx.query<{ voting_open: boolean }>(
        `select opens_at <= now() and voting_closes_at > now() as voting_open
         from duels where id = $1 and status = 'published' for update`,
        [input.duelId],
    );
    if (!current.rows[0]?.voting_open) throw new ConflictException("La période de vote n’est pas ouverte.");

    const inserted = await tx.query<VoteRow>(
        `insert into duel_votes (duel_id, voter_id, device_id, candidate_id, idempotency_key)
         values ($1, $2, $3, $4, $5)
         on conflict do nothing
         returning id, receipt_number, created_at, candidate_id`,
        [input.duelId, input.voterId, input.deviceId, input.candidateId, input.idempotencyKey],
    );
    let row = inserted.rows[0];
    if (!row) {
      const existing = await tx.query<VoteRow>(
          `select id, duel_id, receipt_number, created_at, candidate_id
           from duel_votes
           where (duel_id = $1 and voter_id = $2)
              or (voter_id = $2 and idempotency_key = $3)
           limit 1`,
          [input.duelId, input.voterId, input.idempotencyKey],
      );
      row = existing.rows[0];
      if (!row || row.duel_id !== input.duelId || row.candidate_id !== input.candidateId) {
        throw new ConflictException("Une voix a déjà été enregistrée pour ce duel ou cet appareil.");
      }
    }
    return {
      id: row.id,
      receiptNumber: row.receipt_number,
      createdAt: row.created_at,
      candidateId: row.candidate_id,
    };
  }

  async recordPronostic(input: { duelId: string; userId: string; candidateId: string; now: Date }): Promise<PronosticRecord> {
    return this.transaction((tx) => this.recordPronosticInTransaction(tx, input));
  }

  async recordPronosticInTransaction(
    tx: DatabaseTransaction,
    input: { duelId: string; userId: string; candidateId: string; now: Date },
  ): Promise<PronosticRecord> {
    const duel = await tx.query<{ available: boolean }>(
      `select status = 'published' and verdict_at > $2 and voting_closes_at > $2 as available
       from duels where id = $1 for update`,
      [input.duelId, input.now],
    );
    if (!duel.rows[0]?.available) {
      throw new ConflictException("La période de pronostic est terminée ou ce duel est indisponible.");
    }

    const existing = await tx.query<{ candidate_id: string; created_at: Date }>(
      `select candidate_id, created_at from duel_pronostics
       where duel_id = $1 and user_id = $2`,
      [input.duelId, input.userId],
    );
    if (existing.rows[0]?.candidate_id === input.candidateId) {
      return { candidateId: input.candidateId, createdAt: existing.rows[0].created_at };
    }
    if (existing.rows[0]) throw new ConflictException("Ton pronostic est déjà enregistré et ne peut pas être modifié.");

    const vote = await tx.query("select 1 from duel_votes where duel_id = $1 and voter_id = $2 limit 1", [input.duelId, input.userId]);
    if (vote.rows[0]) {
      throw new ConflictException("Le pronostic se ferme dès que tu as voté sur ce duel.");
    }

    const result = await tx.query<{ candidate_id: string; created_at: Date }>(
      `insert into duel_pronostics (duel_id, user_id, candidate_id)
       values ($1, $2, $3)
       on conflict (duel_id, user_id) do nothing
       returning candidate_id, created_at`,
      [input.duelId, input.userId, input.candidateId],
    );
    const inserted = result.rows[0];
    if (inserted) return { candidateId: inserted.candidate_id, createdAt: inserted.created_at };

    const raced = await tx.query<{ candidate_id: string; created_at: Date }>(
      `select candidate_id, created_at from duel_pronostics where duel_id = $1 and user_id = $2`,
      [input.duelId, input.userId],
    );
    if (raced.rows[0]?.candidate_id === input.candidateId) {
      return { candidateId: input.candidateId, createdAt: raced.rows[0].created_at };
    }
    throw new ConflictException("Ton pronostic est déjà enregistré et ne peut pas être modifié.");
  }

  async seasonVoterIdsInTransaction(tx: DatabaseTransaction, duelId: string): Promise<string[]> {
    const result = await tx.query<{ voter_id: string }>(
      `select voter_id::text as voter_id from duel_votes
       where duel_id = $1
       order by voter_id`,
      [duelId],
    );
    return result.rows.map((row) => row.voter_id);
  }

  async seasonParticipantsInTransaction(
    tx: DatabaseTransaction,
    duelId: string,
  ): Promise<{ creatorAId: string; creatorBId: string } | null> {
    const result = await tx.query<{ creator_id: string; side: "A" | "B" }>(
      `select creator_id, side from duel_candidates where duel_id = $1 order by side`,
      [duelId],
    );
    const creatorAId = result.rows.find((row) => row.side === "A")?.creator_id;
    const creatorBId = result.rows.find((row) => row.side === "B")?.creator_id;
    return creatorAId && creatorBId ? { creatorAId, creatorBId } : null;
  }

  async listSponsorCampaigns(): Promise<SponsorCampaignRecord[]> {
    const result = await this.pool.query<SponsorCampaignRow>(
      `select id, brand_name, duel_id, starts_at, ends_at, status, created_at, updated_at
       from sponsor_campaigns order by created_at desc, id desc`,
    );
    return result.rows.map(toSponsorCampaignRecord);
  }

  async createSponsorCampaign(input: {
    id: string;
    brandName: string;
    duelId: string;
    startsAt: Date;
    endsAt: Date;
    createdBy: string;
  }): Promise<SponsorCampaignRecord> {
    let result: QueryResult<SponsorCampaignRow>;
    try {
      result = await this.pool.query<SponsorCampaignRow>(
        `insert into sponsor_campaigns (id, brand_name, duel_id, starts_at, ends_at, status, created_by)
         select $1, $2, d.id, $4, $5, 'planned', $6
         from duels d where d.id = $3 and d.status = 'published'
         returning id, brand_name, duel_id, starts_at, ends_at, status, created_at, updated_at`,
        [input.id, input.brandName, input.duelId, input.startsAt, input.endsAt, input.createdBy],
      );
    } catch (error) {
      if (isUniqueViolation(error)) {
        throw new ConflictException("Une campagne existe déjà pour ce duel à cette heure de début.");
      }
      throw error;
    }
    const row = result.rows[0];
    if (!row) throw new ConflictException("Le duel associé à la campagne n’est pas disponible.");
    return toSponsorCampaignRecord(row);
  }

  async updateSponsorCampaign(input: {
    id: string;
    brandName: string;
    startsAt: Date;
    endsAt: Date;
    status: SponsorCampaignStatus;
  }): Promise<SponsorCampaignRecord> {
    const result = await this.pool.query<SponsorCampaignRow>(
      `update sponsor_campaigns
       set brand_name = $2, starts_at = $3, ends_at = $4, status = $5, updated_at = now()
       where id = $1
       returning id, brand_name, duel_id, starts_at, ends_at, status, created_at, updated_at`,
      [input.id, input.brandName, input.startsAt, input.endsAt, input.status],
    );
    const row = result.rows[0];
    if (!row) throw new ConflictException("Cette campagne n’est plus disponible.");
    return toSponsorCampaignRecord(row);
  }

  async sponsorCampaign(id: string): Promise<SponsorCampaignRecord | null> {
    const result = await this.pool.query<SponsorCampaignRow>(
      `select id, brand_name, duel_id, starts_at, ends_at, status, created_at, updated_at
       from sponsor_campaigns where id = $1`,
      [id],
    );
    return result.rows[0] ? toSponsorCampaignRecord(result.rows[0]) : null;
  }

  async dueVerdictDuelIds(now: Date): Promise<string[]> {
    const result = await this.pool.query<{ id: string }>(
      `select d.id
       from duels d
       where d.status = 'published' and d.voting_closes_at <= $1
         and not exists (
           select 1 from verdicts v where v.source_type = 'duel' and v.source_id = d.id::text
         )
       order by d.verdict_at, d.id
       limit 100`,
      [now],
    );
    return result.rows.map((row) => row.id);
  }

  async verdictParticipantsForDay(activityDay: string): Promise<string[]> {
    const result = await this.pool.query<{ user_id: string }>(
      `select distinct participants.user_id
       from (
         select v.voter_id as user_id
         from duel_votes v
         join duels d on d.id = v.duel_id
         where d.status = 'completed'
           and (d.verdict_at at time zone 'Africa/Porto-Novo')::date = $1::date
         union
         select p.user_id
         from duel_pronostics p
         join duels d on d.id = p.duel_id
         where d.status = 'completed'
           and (d.verdict_at at time zone 'Africa/Porto-Novo')::date = $1::date
       ) participants
       order by participants.user_id`,
      [activityDay],
    );
    return result.rows.map((row) => row.user_id);
  }

  async officialSnapshotInTransaction(
    tx: DatabaseTransaction,
    duelId: string,
    now: Date,
  ): Promise<OfficialDuelSnapshot> {
    const duel = await tx.query<{
      id: string;
      verdict_at: Date;
      creator_a_id: string;
      creator_b_id: string;
      voting_closes_at: Date;
      status: string;
    }>(
      `select d.id, d.verdict_at, a.creator_id as creator_a_id, b.creator_id as creator_b_id,
              d.voting_closes_at, d.status
       from duels d
       join duel_candidates a on a.duel_id = d.id and a.side = 'A'
       join duel_candidates b on b.duel_id = d.id and b.side = 'B'
       where d.id = $1
       for update of d`,
      [duelId],
    );
    const row = duel.rows[0];
    if (!row || row.status !== "published" || row.voting_closes_at > now) {
      throw new ConflictException("Le duel n’est pas encore prêt pour son verdict.");
    }
    const votes = await tx.query<{ user_id: string; candidate_id: string }>(
      `select voter_id::text as user_id, candidate_id::text as candidate_id
       from duel_votes where duel_id = $1 order by voter_id`,
      [duelId],
    );
    const predictions = await tx.query<{ user_id: string; candidate_id: string }>(
      `select user_id::text as user_id, candidate_id::text as candidate_id
       from duel_pronostics where duel_id = $1 order by user_id`,
      [duelId],
    );
    return {
      id: row.id,
      verdictAt: row.verdict_at,
      creatorAId: row.creator_a_id,
      creatorBId: row.creator_b_id,
      votes: votes.rows.map((vote) => ({ userId: vote.user_id, candidateId: vote.candidate_id })),
      predictions: predictions.rows.map((prediction) => ({
        userId: prediction.user_id,
        candidateId: prediction.candidate_id,
      })),
    };
  }

  async markDuelCompletedInTransaction(tx: DatabaseTransaction, duelId: string): Promise<void> {
    await tx.query(
      `update duels set status = 'completed' where id = $1 and status = 'published'`,
      [duelId],
    );
  }
}

interface VoteRow {
  id: string;
  duel_id: string;
  receipt_number: string;
  created_at: Date;
  candidate_id: string;
}

interface SponsorCampaignRow {
  id: string;
  brand_name: string;
  duel_id: string;
  starts_at: Date;
  ends_at: Date;
  status: SponsorCampaignStatus;
  created_at: Date;
  updated_at: Date;
}

const DUEL_SELECT = `
  select d.id, d.question, d.category, d.opens_at, d.voting_closes_at, d.verdict_at, d.created_at,
         a.creator_id as creator_a_id, ua.pseudo as creator_a_name,
         coalesce(a.camp_name, 'Camp ' || ua.pseudo) as creator_a_camp_name,
         coalesce(a.camp_color_id, 'lagoon') as creator_a_camp_color_id,
         a.media_id as media_a_id,
         (select p.avatar_media_id from profiles p where p.user_id = a.creator_id) as avatar_a_media_id,
         b.creator_id as creator_b_id, ub.pseudo as creator_b_name,
         coalesce(b.camp_name, 'Camp ' || ub.pseudo) as creator_b_camp_name,
         coalesce(b.camp_color_id, 'electric_blue') as creator_b_camp_color_id,
         b.media_id as media_b_id,
         (select p.avatar_media_id from profiles p where p.user_id = b.creator_id) as avatar_b_media_id,
         (select count(*)::int from duel_votes v where v.duel_id = d.id) as voter_count,
         (select v.candidate_id from duel_votes v where v.duel_id = d.id and v.voter_id = $1) as vote_candidate_id,
         (select count(*)::int from duel_votes v where v.duel_id = d.id and v.candidate_id = a.creator_id) as votes_a,
         (select count(*)::int from duel_votes v where v.duel_id = d.id and v.candidate_id = b.creator_id) as votes_b,
         (select p.candidate_id from duel_pronostics p where p.duel_id = d.id and p.user_id = $1) as pronostic_candidate_id,
         (select c.brand_name from sponsor_campaigns c
          where c.duel_id = d.id and c.status = 'active' and c.starts_at <= now() and c.ends_at > now()
          order by c.starts_at desc limit 1) as sponsor_brand_name
  from duels d
  join duel_candidates a on a.duel_id = d.id and a.side = 'A'
  join users ua on ua.id = a.creator_id
  join duel_candidates b on b.duel_id = d.id and b.side = 'B'
  join users ub on ub.id = b.creator_id`;

function toDuelRecord(row: DuelRow): DuelRecord {
  return {
    id: row.id,
    question: row.question,
    category: row.category,
    opensAt: row.opens_at,
    closesAt: row.voting_closes_at,
    verdictAt: row.verdict_at,
    createdAt: row.created_at,
    candidates: [
      {
        id: row.creator_a_id,
        name: row.creator_a_name,
        side: "A",
        mediaId: row.media_a_id,
        campName: row.creator_a_camp_name,
        campColorId: row.creator_a_camp_color_id,
        avatarMediaId: row.avatar_a_media_id,
      },
      {
        id: row.creator_b_id,
        name: row.creator_b_name,
        side: "B",
        mediaId: row.media_b_id,
        campName: row.creator_b_camp_name,
        campColorId: row.creator_b_camp_color_id,
        avatarMediaId: row.avatar_b_media_id,
      },
    ],
    voterCount: row.voter_count,
    ...(row.feed_rank === undefined ? {} : { feedRank: row.feed_rank }),
    ...(row.feed_score === undefined ? {} : { rankingScore: row.feed_score }),
    voteCandidateId: row.vote_candidate_id,
    votesA: row.votes_a,
    votesB: row.votes_b,
    pronosticCandidateId: row.pronostic_candidate_id,
    sponsorBrandName: row.sponsor_brand_name,
  };
}

function toSponsorCampaignRecord(row: SponsorCampaignRow): SponsorCampaignRecord {
  return {
    id: row.id,
    brandName: row.brand_name,
    duelId: row.duel_id,
    startsAt: row.starts_at,
    endsAt: row.ends_at,
    status: row.status,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
}
