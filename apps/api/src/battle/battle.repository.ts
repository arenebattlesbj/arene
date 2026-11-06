import type { OfficialEvent, Side } from "@arene/contracts";
import { ConflictException, ForbiddenException, Inject, Injectable, NotFoundException } from "@nestjs/common";
import type { Pool, PoolClient } from "pg";
import { DB_POOL, type DatabaseTransaction } from "../db/database.ts";
import type { Voter } from "./battle.ts";

export interface NewBattle {
  id: string;
  creators: Record<Side, string>;
  jurors: string[];
  specialEvent: boolean;
  finalTierMinSupporters: number;
  status: string;
  scheduledAt: Date | null;
}

export interface SeasonActivityMetric {
  creatorId: string;
  activeSupporters: number;
  energy: string;
}

export interface OfficialBattleSnapshot {
  id: string;
  creatorAId: string;
  creatorBId: string;
  winnerSide: Side;
  pointsA: number;
  pointsB: number;
  decidedAt: Date;
  specialEvent: boolean;
}

export interface BattleVerdictContext {
  creatorAId: string;
  creatorBId: string;
  specialEvent: boolean;
}

export interface BattleVideoContext {
  creatorAId: string;
  creatorBId: string;
  status: string;
}

export interface BattleRegieSummary {
  id: string;
  creatorAId: string;
  creatorBId: string;
  status: string;
  lastSeq: number;
  createdAt: Date;
  scheduledAt: Date | null;
}

export interface PublicLiveBattle {
  id: string;
  status: "LIVE";
  startedAt: Date | null;
  creatorAId: string;
  creatorBId: string;
  specialEvent: boolean;
  creatorAName: string;
  creatorAAvatarUrl?: string | null;
  creatorACampName: string;
  creatorACampColorId: string;
  creatorBName: string;
  creatorBAvatarUrl?: string | null;
  creatorBCampName: string;
  creatorBCampColorId: string;
}

export interface PublicUpcomingBattle extends Omit<PublicLiveBattle, "status" | "startedAt"> {
  status: "SCHEDULED";
  scheduledAt: Date;
  reminded: boolean;
}

/** Accès PostgreSQL des batailles. Le moteur décide ; ce dépôt garde la trace, avec les contraintes en base. */
@Injectable()
export class BattleRepository {
  private readonly pool: Pool;

  constructor(@Inject(DB_POOL) pool: Pool) {
    this.pool = pool;
  }

  async recordSpectatorWatch(
    battleId: string,
    round: number,
    voter: Voter,
    side: Side,
    watchedAt: Date,
  ): Promise<void> {
    await this.pool.query(
      `insert into battle_round_spectators
         (battle_id, round, user_id, account_verified, account_created_at, watched_a_at, watched_b_at)
       values ($1, $2, $3, $4, $5, case when $6 = 'A' then $7::timestamptz else null end,
         case when $6 = 'B' then $7::timestamptz else null end)
       on conflict (battle_id, round, user_id) do update set
         account_verified = excluded.account_verified,
         account_created_at = excluded.account_created_at,
         watched_a_at = coalesce(battle_round_spectators.watched_a_at, excluded.watched_a_at),
         watched_b_at = coalesce(battle_round_spectators.watched_b_at, excluded.watched_b_at)`,
      [battleId, round, voter.userId, voter.accountVerified, voter.accountCreatedAt, side, watchedAt],
    );
  }

  async eligiblePeopleJurySpectators(battleId: string): Promise<string[]> {
    const result = await this.pool.query<{ user_id: string }>(
      `select distinct s.user_id
       from battle_round_spectators s
       join battles b on b.id = s.battle_id
       join users u on u.id::text = s.user_id and u.status = 'active' and u.email_verified_at is not null
       where s.battle_id = $1
         and s.watched_a_at is not null
         and s.watched_b_at is not null
         and s.account_verified
         and s.account_created_at <= now() - interval '3 days'
         and s.user_id not in (b.creator_a, b.creator_b)
       order by s.user_id`,
      [battleId],
    );
    return result.rows.map((row) => row.user_id);
  }

  async createBattle(battle: NewBattle): Promise<void> {
    await this.pool.query(
      `insert into battles
         (id, creator_a, creator_b, jurors, final_tier_min_supporters, status, special_event, scheduled_at)
       values ($1, $2, $3, $4, $5, $6, $7, $8)`,
      [
        battle.id,
        battle.creators.A,
        battle.creators.B,
        battle.jurors,
        battle.finalTierMinSupporters,
        battle.status,
        battle.specialEvent,
        battle.scheduledAt,
      ],
    );
  }

  async findVideoContext(battleId: string): Promise<BattleVideoContext | null> {
    const result = await this.pool.query<BattleVideoContext>(
      `select creator_a as "creatorAId", creator_b as "creatorBId", status
       from battles where id = $1`,
      [battleId],
    );
    return result.rows[0] ?? null;
  }

  async listForRegie(): Promise<BattleRegieSummary[]> {
    const result = await this.pool.query<BattleRegieSummary>(
      `select b.id, b.creator_a as "creatorAId", b.creator_b as "creatorBId",
              b.status, coalesce(max(e.seq), 0)::int as "lastSeq", b.created_at as "createdAt",
              b.scheduled_at as "scheduledAt"
       from battles b
       left join battle_events e on e.battle_id = b.id
       group by b.id
       order by b.created_at desc, b.id`,
    );
    return result.rows;
  }

  async addReminder(battleId: string, userId: string): Promise<boolean> {
    const result = await this.pool.query(
      `insert into battle_reminders (battle_id, user_id)
       select id, $2 from battles
       where id = $1 and status = 'SCHEDULED'
         and scheduled_at > now()
       on conflict (battle_id, user_id) do nothing`,
      [battleId, userId],
    );
    if (result.rowCount) return true;
    const battle = await this.pool.query<{ exists: boolean }>(
      `select exists(
         select 1 from battles where id = $1 and status = 'SCHEDULED'
           and scheduled_at > now()
       ) as exists`,
      [battleId],
    );
    if (!battle.rows[0]?.exists) {
      throw new ConflictException("Ce direct n’est pas programmé ou a déjà commencé.");
    }
    return false;
  }

  async dueScheduledBattles(now: Date): Promise<Array<{
    id: string;
    creatorAId: string;
    creatorBId: string;
  }>> {
    const result = await this.pool.query<{
      id: string;
      creatorAId: string;
      creatorBId: string;
    }>(
      `select id, creator_a as "creatorAId", creator_b as "creatorBId"
       from battles
       where status = 'SCHEDULED' and scheduled_at > $1
         and scheduled_at <= $1 + interval '15 minutes'
         and scheduled_reminder_sent_at is null
       order by scheduled_at, id
       limit 50`,
      [now],
    );
    return result.rows;
  }

  async reminderRecipientIds(battleId: string, creatorIds: readonly string[]): Promise<string[]> {
    const result = await this.pool.query<{ user_id: string }>(
      `select distinct recipients.user_id
       from (
         select f.follower_id as user_id
         from follows f
         where f.followed_id::text = any($2::text[])
         union
         select m.user_id
         from creator_tribe_members m
         where m.creator_id::text = any($2::text[])
         union
         select r.user_id
         from battle_reminders r
         where r.battle_id = $1
       ) recipients
       join users u on u.id = recipients.user_id and u.status = 'active'
       where u.email_verified_at is not null
       order by recipients.user_id`,
      [battleId, creatorIds],
    );
    return result.rows.map((row) => row.user_id);
  }

  async markScheduledReminderSent(battleId: string, sentAt: Date): Promise<void> {
    await this.pool.query(
      `update battles set scheduled_reminder_sent_at = $2
       where id = $1 and scheduled_reminder_sent_at is null`,
      [battleId, sentAt],
    );
  }

  async listLive(viewerId?: string): Promise<PublicLiveBattle[]> {
    const result = await this.pool.query<PublicLiveBattle>(
      `select b.id, b.status, 
              started.at as "startedAt", b.creator_a as "creatorAId", b.creator_b as "creatorBId",
              coalesce((configured.event->>'specialEvent')::boolean, false) as "specialEvent",
              configured.event->>'creatorAName' as "creatorAName",
              configured.event->>'creatorACampName' as "creatorACampName",
              configured.event->>'creatorACampColorId' as "creatorACampColorId",
              configured.event->>'creatorBName' as "creatorBName",
              configured.event->>'creatorBCampName' as "creatorBCampName",
              configured.event->>'creatorBCampColorId' as "creatorBCampColorId"
       from battles b
       join lateral (
         select event from battle_events
         where battle_id = b.id and type = 'BATTLE_CONFIGURED'
         order by seq desc limit 1
       ) configured on true
       left join lateral (
         select at from battle_events
         where battle_id = b.id and type = 'BATTLE_STATUS_CHANGED'
           and event->>'status' = 'LIVE'
         order by seq desc limit 1
       ) started on true
       where b.status = 'LIVE'
         and ($1::text is null or not exists (
           select 1 from blocks
           where (blocker_id::text = $1 and blocked_id::text in (b.creator_a, b.creator_b))
              or (blocked_id::text = $1 and blocker_id::text in (b.creator_a, b.creator_b))
         ))
       order by coalesce(started.at, b.created_at) desc, b.id
       limit 10`,
      [viewerId ?? null],
    );
    return result.rows;
  }

  async listUpcoming(viewerId?: string): Promise<PublicUpcomingBattle[]> {
    const result = await this.pool.query<PublicUpcomingBattle>(
      `select b.id, b.status, b.scheduled_at as "scheduledAt",
              b.creator_a as "creatorAId", b.creator_b as "creatorBId",
              coalesce((configured.event->>'specialEvent')::boolean, b.special_event) as "specialEvent",
              coalesce(configured.event->>'creatorAName', user_a.pseudo, b.creator_a) as "creatorAName",
              coalesce(configured.event->>'creatorACampName', profile_a.camp_name,
                       'Camp ' || coalesce(user_a.pseudo, b.creator_a)) as "creatorACampName",
              coalesce(configured.event->>'creatorACampColorId', profile_a.camp_color_id, 'lagoon') as "creatorACampColorId",
              coalesce(configured.event->>'creatorBName', user_b.pseudo, b.creator_b) as "creatorBName",
              coalesce(configured.event->>'creatorBCampName', profile_b.camp_name,
                       'Camp ' || coalesce(user_b.pseudo, b.creator_b)) as "creatorBCampName",
              coalesce(configured.event->>'creatorBCampColorId', profile_b.camp_color_id, 'electric_blue') as "creatorBCampColorId",
              exists (
                select 1 from battle_reminders r
                where r.battle_id = b.id and r.user_id::text = $1::text
              ) as reminded
       from battles b
       left join lateral (
         select event from battle_events
         where battle_id = b.id and type = 'BATTLE_CONFIGURED'
         order by seq desc limit 1
       ) configured on true
       left join users user_a on user_a.id::text = b.creator_a
       left join profiles profile_a on profile_a.user_id = user_a.id
       left join users user_b on user_b.id::text = b.creator_b
       left join profiles profile_b on profile_b.user_id = user_b.id
       where b.status = 'SCHEDULED' and b.scheduled_at > now()
         and ($1::text is null or not exists (
           select 1 from blocks
           where (blocker_id::text = $1 and blocked_id::text in (b.creator_a, b.creator_b))
              or (blocked_id::text = $1 and blocker_id::text in (b.creator_a, b.creator_b))
         ))
       order by b.scheduled_at, b.id
       limit 10`,
      [viewerId ?? null],
    );
    return result.rows;
  }

  async assertLiveInTransaction(tx: DatabaseTransaction, battleId: string): Promise<void> {
    const result = await tx.query<{ status: string }>(
      "select status from battles where id = $1 for update",
      [battleId],
    );
    const battle = result.rows[0];
    if (!battle) throw new NotFoundException(`Bataille inconnue : ${battleId}`);
    if (battle.status !== "LIVE") throw new ConflictException("Cette bataille n’est pas active.");
  }

  async donorNameInTransaction(tx: DatabaseTransaction, userId: string): Promise<string> {
    const result = await tx.query<{ pseudo: string }>(
      "select pseudo from users where id = $1 and status = 'active'",
      [userId],
    );
    const user = result.rows[0];
    if (!user) throw new ForbiddenException("Ce compte ne peut pas envoyer de cadeau.");
    return user.pseudo;
  }

  async interruptInFlightBattles(at: Date): Promise<string[]> {
    const client = await this.pool.connect();
    try {
      await client.query("begin");
      const active = await client.query<{ id: string }>(
        "select id from battles where status in ('PREPARATION', 'LIVE') order by id for update",
      );
      const interrupted: string[] = [];
      for (const { id } of active.rows) {
        const seqResult = await client.query<{ seq: number }>(
          "select coalesce(max(seq), 0)::int + 1 as seq from battle_events where battle_id = $1",
          [id],
        );
        const seq = seqResult.rows[0]?.seq;
        if (!seq) throw new ConflictException("La séquence de reprise de la bataille est invalide.");
        const event: OfficialEvent = {
          type: "BATTLE_STATUS_CHANGED",
          battleId: id,
          seq,
          at: at.toISOString(),
          status: "INTERRUPTED",
        };
        await client.query(
          "insert into battle_events (battle_id, seq, type, event, at) values ($1, $2, $3, $4, $5)",
          [id, seq, event.type, JSON.stringify(event), event.at],
        );
        await client.query("update battles set status = 'INTERRUPTED' where id = $1", [id]);
        interrupted.push(id);
      }
      await client.query("commit");
      return interrupted;
    } catch (error) {
      await client.query("rollback");
      throw error;
    } finally {
      client.release();
    }
  }

  /**
   * Enregistre des événements officiels et leurs effets, dans une seule transaction : statut de la
   * bataille, votes et notes effacés quand une manche est rejouée (D-019).
   */
  async appendEvents(
    battleId: string,
    events: readonly OfficialEvent[],
    energyTotals: Readonly<Record<Side, number>>,
    energySupporters: Readonly<Record<Side, readonly string[]>>,
  ): Promise<void> {
    if (events.length === 0) return;
    await this.transaction((client) =>
      this.appendEventsInTransaction(client, battleId, events, energyTotals, energySupporters),
    );
  }

  async appendEventsInTransaction(
    tx: DatabaseTransaction,
    battleId: string,
    events: readonly OfficialEvent[],
    energyTotals: Readonly<Record<Side, number>>,
    energySupporters: Readonly<Record<Side, readonly string[]>>,
  ): Promise<void> {
    for (const event of events) {
      await tx.query("insert into battle_events (battle_id, seq, type, event, at) values ($1, $2, $3, $4, $5)", [
        battleId,
        event.seq,
        event.type,
        JSON.stringify(event),
        event.at,
      ]);
      if (event.type === "BATTLE_STATUS_CHANGED") {
        await tx.query("update battles set status = $2 where id = $1", [battleId, event.status]);
        if (event.status === "ENDED") {
          await this.persistEnergyInTransaction(tx, battleId, energyTotals, energySupporters);
        }
      } else if (event.type === "ROUND_REPLAYED") {
        await tx.query("delete from votes where battle_id = $1 and round = $2", [battleId, event.round]);
        await tx.query("delete from jury_scores where battle_id = $1 and round = $2", [battleId, event.round]);
        await tx.query("delete from battle_round_spectators where battle_id = $1 and round = $2", [battleId, event.round]);
      }
    }
  }

  async persistEnergyInTransaction(
    tx: DatabaseTransaction,
    battleId: string,
    energyTotals: Readonly<Record<Side, number>>,
    energySupporters: Readonly<Record<Side, readonly string[]>>,
  ): Promise<void> {
    await tx.query(
      "update battles set energy_a = $2, energy_b = $3 where id = $1",
      [battleId, energyTotals.A, energyTotals.B],
    );
    for (const side of ["A", "B"] as const) {
      for (const userId of energySupporters[side]) {
        await tx.query(
          `insert into battle_energy_supporters (battle_id, side, user_id)
           values ($1, $2, $3)
           on conflict (battle_id, side, user_id) do nothing`,
          [battleId, side, userId],
        );
      }
    }
  }

  /** Lève une erreur PostgreSQL 23505 si le compte ou le téléphone a déjà voté dans cette manche. */
  async insertVote(battleId: string, round: number, voter: Voter, side: Side, castAt: Date): Promise<void> {
    await this.pool.query("insert into votes (battle_id, round, user_id, device_id, side, cast_at) values ($1, $2, $3, $4, $5, $6)", [
      battleId,
      round,
      voter.userId,
      voter.deviceId,
      side,
      castAt.toISOString(),
    ]);
  }

  async saveJuryScore(battleId: string, round: number, jurorId: string, scoreA: number, scoreB: number, at: Date): Promise<void> {
    await this.pool.query(
      `insert into jury_scores (battle_id, round, juror_id, score_a, score_b, updated_at) values ($1, $2, $3, $4, $5, $6)
       on conflict (battle_id, round, juror_id) do update set score_a = excluded.score_a, score_b = excluded.score_b, updated_at = excluded.updated_at`,
      [battleId, round, jurorId, scoreA, scoreB, at.toISOString()],
    );
  }

  async battleExists(battleId: string): Promise<boolean> {
    const result = await this.pool.query("select 1 from battles where id = $1", [battleId]);
    return result.rows.length > 0;
  }

  /** Événements officiels enregistrés après seq, pour la resynchronisation. */
  async eventsAfter(battleId: string, seq: number): Promise<OfficialEvent[]> {
    const result = await this.pool.query<{ event: OfficialEvent }>(
      "select event from battle_events where battle_id = $1 and seq > $2 order by seq",
      [battleId, seq],
    );
    return result.rows.map((row) => row.event);
  }

  async seasonActivityMetrics(battleIds: readonly string[]): Promise<SeasonActivityMetric[]> {
    if (battleIds.length === 0) return [];
    const result = await this.pool.query<SeasonActivityMetric>(
      `with battle_sides as (
         select b.id as battle_id, b.creator_a as creator_id, 'A'::text as side, b.energy_a as energy
         from battles b where b.id = any($1::text[]) and b.status = 'ENDED'
         union all
         select b.id as battle_id, b.creator_b as creator_id, 'B'::text as side, b.energy_b as energy
         from battles b where b.id = any($1::text[]) and b.status = 'ENDED'
       ),
       energy_totals as (
         select creator_id, sum(energy)::text as energy
         from battle_sides group by creator_id
       ),
       supporter_participation as (
         select s.creator_id, e.user_id as supporter_id
         from battle_sides s
         join battle_energy_supporters e
           on e.battle_id = s.battle_id and e.side = s.side
         union
         select s.creator_id, v.user_id::text as supporter_id
         from battle_sides s
         join votes v on v.battle_id = s.battle_id and v.side = s.side
         union
         select s.creator_id, p.user_id as supporter_id
         from battle_sides s
         join battle_round_spectators p on p.battle_id = s.battle_id
         where case when s.side = 'A' then p.watched_a_at else p.watched_b_at end is not null
       ),
       supporter_counts as (
         select creator_id, count(distinct supporter_id)::int as active_supporters
         from supporter_participation group by creator_id
       )
       select e.creator_id as "creatorId",
              coalesce(s.active_supporters, 0)::int as "activeSupporters",
              e.energy
       from energy_totals e
       left join supporter_counts s using (creator_id)
       order by e.creator_id`,
      [battleIds],
    );
    return result.rows;
  }

  async seasonVoterIdsInTransaction(tx: DatabaseTransaction, battleId: string): Promise<string[]> {
    const result = await tx.query<{ user_id: string }>(
      `select distinct v.user_id::uuid::text as user_id
       from votes v
       join battles b on b.id = v.battle_id
       where v.battle_id = $1 and b.status = 'ENDED'
       order by user_id`,
      [battleId],
    );
    return result.rows.map((row) => row.user_id);
  }

  async dueVerdictBattleIds(): Promise<string[]> {
    const result = await this.pool.query<{ id: string }>(
      `select b.id from battles b
       where b.status = 'ENDED'
         and not exists (
           select 1 from verdicts v where v.source_type = 'battle' and v.source_id = b.id
         )
       order by b.created_at, b.id
       limit 100`,
    );
    return result.rows.map((row) => row.id);
  }

  async voteCountsInTransaction(tx: DatabaseTransaction, battleId: string): Promise<{ votesA: number; votesB: number }> {
    const result = await tx.query<{ side: Side; count: string }>(
      `select side, count(*)::text as count from votes where battle_id = $1 group by side`,
      [battleId],
    );
    return {
      votesA: Number(result.rows.find((row) => row.side === "A")?.count ?? 0),
      votesB: Number(result.rows.find((row) => row.side === "B")?.count ?? 0),
    };
  }

  async officialSnapshotInTransaction(
    tx: DatabaseTransaction,
    battleId: string,
  ): Promise<OfficialBattleSnapshot> {
    const result = await tx.query<{
      creator_a: string;
      creator_b: string;
      status: string;
      special_event: boolean;
      event: {
        winner: Side;
        pointsA: number;
        pointsB: number;
        at: string;
      } | null;
    }>(
      `select b.creator_a, b.creator_b, b.status, b.special_event,
              (
                select event from battle_events
                where battle_id = b.id and type = 'BATTLE_ENDED'
                order by seq desc limit 1
              ) as event
       from battles b where b.id = $1 for update`,
      [battleId],
    );
    const row = result.rows[0];
    if (!row || row.status !== "ENDED" || !row.event) {
      throw new ConflictException("La bataille n’a pas encore de résultat officiel.");
    }

    return {
      id: battleId,
      creatorAId: row.creator_a,
      creatorBId: row.creator_b,
      winnerSide: row.event.winner,
      pointsA: row.event.pointsA,
      pointsB: row.event.pointsB,
      decidedAt: new Date(row.event.at),
      specialEvent: row.special_event,
    };
  }

  async verdictContextInTransaction(
    tx: DatabaseTransaction,
    battleId: string,
  ): Promise<BattleVerdictContext> {
    const result = await tx.query<BattleVerdictContext>(
      `select creator_a as "creatorAId", creator_b as "creatorBId", special_event as "specialEvent"
       from battles where id = $1 for update`,
      [battleId],
    );
    const context = result.rows[0];
    if (!context) throw new ConflictException("Cette bataille est introuvable.");
    return context;
  }

  async seasonParticipantsInTransaction(
    tx: DatabaseTransaction,
    battleId: string,
  ): Promise<{ creatorAId: string; creatorBId: string } | null> {
    const result = await tx.query<{ creatorAId: string; creatorBId: string }>(
      `select creator_a as "creatorAId", creator_b as "creatorBId"
       from battles where id = $1`,
      [battleId],
    );
    return result.rows[0] ?? null;
  }

  private async transaction(work: (client: PoolClient) => Promise<void>): Promise<void> {
    const client = await this.pool.connect();
    try {
      await client.query("begin");
      await work(client);
      await client.query("commit");
    } catch (error) {
      await client.query("rollback");
      throw error;
    } finally {
      client.release();
    }
  }
}
