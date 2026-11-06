import { Inject, Injectable } from "@nestjs/common";
import type { Pool, PoolClient } from "pg";
import { DB_POOL, type DatabaseTransaction } from "../db/database.ts";

export interface StreakState {
  lastActivityDay: string | null;
  voteStreakDays: number;
  predictionStreak: number;
}

export interface JuryCandidate {
  userId: string;
  flair: number;
  snapshotRank: number;
  drawOrder: number;
  state: "waiting" | "invited" | "accepted" | "declined" | "cancelled" | "reserve";
}

export interface JuryDraw {
  id: string;
  battleId: string;
  candidateHash: string;
  seedCommitment: string;
  seedCiphertext: Buffer;
  status: "committed" | "inviting" | "complete" | "cancelled" | "revealed";
  createdAt: Date;
  selectedAt: Date | null;
  revealedAt: Date | null;
}

export interface VerdictDaySummary {
  correctPredictions: number;
  totalPredictions: number;
  flairEarned: number;
}

export interface VerdictPersonalDetails {
  predictionCorrect: boolean | null;
  flairEarned: number;
  badges: Array<{ code: string; family: string; name: string }>;
}

interface DrawRow {
  id: string;
  battle_id: string;
  candidate_hash: string;
  seed_commitment: string;
  seed_ciphertext: Buffer;
  status: JuryDraw["status"];
  created_at: Date;
  selected_at: Date | null;
  revealed_at: Date | null;
}

function mapDraw(row: DrawRow): JuryDraw {
  return {
    id: row.id,
    battleId: row.battle_id,
    candidateHash: row.candidate_hash,
    seedCommitment: row.seed_commitment,
    seedCiphertext: row.seed_ciphertext,
    status: row.status,
    createdAt: row.created_at,
    selectedAt: row.selected_at,
    revealedAt: row.revealed_at,
  };
}

@Injectable()
export class GloryRepository {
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

  async verdictDaySummary(userId: string, activityDay: string): Promise<VerdictDaySummary> {
    const result = await this.pool.query<{
      correct_predictions: number;
      total_predictions: number;
      flair_earned: number;
    }>(
      `with day_duels as (
         select id from duels
         where (verdict_at at time zone 'Africa/Porto-Novo')::date = $2::date
       ), predictions as (
         select p.duel_id, p.candidate_id, r.winner_id,
                (r.winner_id is not null and p.candidate_id = r.winner_id) as is_correct
         from duel_pronostics p
         join day_duels d on d.id = p.duel_id
         join duel_official_results r on r.duel_id = p.duel_id
         where p.user_id = $1
       )
       select count(*) filter (where is_correct)::int as correct_predictions,
              count(*)::int as total_predictions,
              coalesce((
                select sum(f.delta)
                from flair_ledger f
                join (select distinct duel_id from predictions where is_correct) correct
                  on f.source_id = correct.duel_id::text
                where f.user_id = $1 and f.source_type = 'duel' and f.delta > 0
              ), 0)::int as flair_earned
       from predictions`,
      [userId, activityDay],
    );
    const row = result.rows[0];
    return {
      correctPredictions: row?.correct_predictions ?? 0,
      totalPredictions: row?.total_predictions ?? 0,
      flairEarned: row?.flair_earned ?? 0,
    };
  }

  async verdictPersonalDetails(userId: string, duelId: string): Promise<VerdictPersonalDetails> {
    const [predictionResult, flairResult, badgesResult] = await Promise.all([
      this.pool.query<{ correct: boolean }>(
        `select (r.winner_id is not null and p.candidate_id = r.winner_id) as correct
         from duel_pronostics p
         join duel_official_results r on r.duel_id = p.duel_id
         where p.user_id = $1 and p.duel_id = $2`,
        [userId, duelId],
      ),
      this.pool.query<{ flair_earned: number }>(
        `select coalesce(sum(delta) filter (where delta > 0), 0)::int as flair_earned
         from flair_ledger
         where user_id = $1 and source_type = 'duel' and source_id = $2`,
        [userId, duelId],
      ),
      this.pool.query<{ code: string; family: string; name: string }>(
        `select c.code, c.family, c.name
         from glory_awards a
         join glory_catalog c on c.code = a.award_code
         where a.user_id = $1 and a.source_type = 'duel'
           and a.source_id = $2 and c.award_kind = 'badge'
         order by c.family, c.code`,
        [userId, duelId],
      ),
    ]);
    return {
      predictionCorrect: predictionResult.rows[0]?.correct ?? null,
      flairEarned: flairResult.rows[0]?.flair_earned ?? 0,
      badges: badgesResult.rows,
    };
  }

  async getProfile(userId: string) {
    const [
      flairResult,
      decisiveVotesResult,
      streakResult,
      freezeResult,
      awardsResult,
      titleResult,
      invitationResult,
    ] =
      await Promise.all([
        this.pool.query<{ flair: number }>(
          "select coalesce(sum(delta), 0)::int as flair from flair_ledger where user_id = $1",
          [userId],
        ),
        this.pool.query<{ decisive_votes: number }>(
          `select count(*)::int as decisive_votes
           from notifications
           where recipient_id = $1 and category = 'decisive_vote'`,
          [userId],
        ),
        this.pool.query<{
          last_activity_day: string | null;
          vote_streak_days: number;
          prediction_streak: number;
        }>(
          `select last_activity_day::text, vote_streak_days, prediction_streak
           from glory_streak_state where user_id = $1`,
          [userId],
        ),
        this.pool.query<{ freezes: number }>(
          "select coalesce(sum(delta), 0)::int as freezes from glory_freeze_ledger where user_id = $1",
          [userId],
        ),
        this.pool.query<{
          code: string;
          award_kind: string;
          family: string;
          name: string;
          condition: string;
          awarded_at: Date;
          season_key: string;
        }>(
          `select c.code, c.award_kind, c.family, c.name, c.condition, a.awarded_at, a.season_key
           from glory_awards a
           join glory_catalog c on c.code = a.award_code
           where a.user_id = $1
           order by a.awarded_at desc, c.code`,
          [userId],
        ),
        this.pool.query<{ title_code: string }>(
          "select title_code from glory_title_selections where user_id = $1",
          [userId],
        ),
        this.pool.query<{ id: string; battle_id: string; invited_at: Date }>(
          `select i.id, d.battle_id, i.invited_at
           from people_jury_invitations i
           join people_jury_draws d on d.id = i.draw_id
           where i.user_id = $1 and i.status = 'pending'
           order by i.invited_at desc`,
          [userId],
        ),
      ]);

    const catalogResult = await this.pool.query<{
      code: string;
      award_kind: string;
      family: string;
      name: string;
      condition: string;
      holders: number;
      eligible: number;
    }>(
      `select c.code, c.award_kind, c.family, c.name, c.condition,
              count(distinct a.user_id)::int as holders,
              count(distinct s.subject_id)::int as eligible
       from glory_catalog c
       left join glory_awards a on a.award_code = c.code
       left join glory_subjects s on s.family = c.family
       where c.award_kind = 'badge'
       group by c.code
       order by c.family, c.code`,
    );

    const streak = streakResult.rows[0];
    return {
      flair: flairResult.rows[0]?.flair ?? 0,
      decisiveVotes: decisiveVotesResult.rows[0]?.decisive_votes ?? 0,
      streak: {
        lastActivityDay: streak?.last_activity_day ?? null,
        voteStreakDays: streak?.vote_streak_days ?? 0,
        predictionStreak: streak?.prediction_streak ?? 0,
      },
      freezes: Math.max(freezeResult.rows[0]?.freezes ?? 0, 0),
      awards: awardsResult.rows.map((row) => ({
        code: row.code,
        kind: row.award_kind,
        family: row.family,
        name: row.name,
        condition: row.condition,
        awardedAt: row.awarded_at,
        seasonKey: row.season_key,
      })),
      badges: catalogResult.rows.map((row) => ({
        code: row.code,
        family: row.family,
        name: row.name,
        condition: row.condition,
        earned: awardsResult.rows.some((award) => award.code === row.code),
        rarityPercent: row.eligible === 0 ? null : Math.round((row.holders / row.eligible) * 1000) / 10,
      })),
      selectedTitle: titleResult.rows[0]?.title_code ?? null,
      pendingJuryInvitations: invitationResult.rows.map((row) => ({
        invitationId: row.id,
        battleId: row.battle_id,
        invitedAt: row.invited_at,
      })),
    };
  }

  async getTitleCatalog(userId: string) {
    const result = await this.pool.query<{
      code: string;
      name: string;
      family: string;
      selected: boolean;
    }>(
      `select c.code, c.name, c.family, (s.title_code is not null) as selected
       from glory_catalog c
       join glory_awards a on a.award_code = c.code and a.user_id = $1
       left join glory_title_selections s on s.user_id = a.user_id and s.title_code = c.code
       where c.award_kind = 'title'
       group by c.code, c.name, c.family, s.title_code
       order by c.name, c.code`,
      [userId],
    );
    return result.rows.map((row) => ({
      code: row.code,
      name: row.name,
      family: row.family,
      selected: row.selected,
    }));
  }

  async selectTitle(userId: string, titleCode: string): Promise<boolean> {
    return this.transaction(async (client) => this.selectTitleInTransaction(client, userId, titleCode));
  }

  async selectTitleInTransaction(tx: DatabaseTransaction, userId: string, titleCode: string): Promise<boolean> {
    const result = await tx.query(
      `insert into glory_title_selections (user_id, title_code)
       select $1, c.code
       from glory_catalog c
       join glory_awards a on a.award_code = c.code and a.user_id = $1
       where c.code = $2 and c.award_kind = 'title'
       on conflict (user_id) do update
         set title_code = excluded.title_code, updated_at = now()
       returning user_id`,
      [userId, titleCode],
    );
    return result.rowCount === 1;
  }

  async registerVoteInTransaction(
    tx: DatabaseTransaction,
    userId: string,
    sourceId: string,
    activityDay: string,
  ): Promise<boolean> {
    const result = await tx.query(
      `insert into glory_daily_votes (user_id, activity_day, source_id)
       values ($1, $2::date, $3)
       on conflict (user_id, activity_day) do nothing
       returning user_id`,
      [userId, activityDay, sourceId],
    );
    if (result.rowCount !== 1) return false;
    await this.ensureAndLockStreak(tx, userId);
    await this.registerSubject(tx, "voter", userId);
    return true;
  }

  async ensureAndLockStreak(tx: DatabaseTransaction, userId: string): Promise<StreakState> {
    await tx.query("insert into glory_streak_state (user_id) values ($1) on conflict do nothing", [userId]);
    const result = await tx.query<{
      last_activity_day: string | null;
      vote_streak_days: number;
      prediction_streak: number;
    }>(
      `select last_activity_day::text, vote_streak_days, prediction_streak
       from glory_streak_state where user_id = $1 for update`,
      [userId],
    );
    const row = result.rows[0];
    return {
      lastActivityDay: row?.last_activity_day ?? null,
      voteStreakDays: row?.vote_streak_days ?? 0,
      predictionStreak: row?.prediction_streak ?? 0,
    };
  }

  async availableFreezes(tx: DatabaseTransaction, userId: string): Promise<number> {
    const result = await tx.query<{ balance: number }>(
      "select coalesce(sum(delta), 0)::int as balance from glory_freeze_ledger where user_id = $1",
      [userId],
    );
    return Math.max(result.rows[0]?.balance ?? 0, 0);
  }

  async consumeFreeze(tx: DatabaseTransaction, userId: string, day: string): Promise<boolean> {
    const result = await tx.query(
      `insert into glory_freeze_ledger (user_id, source_type, source_id, delta)
       values ($1, 'streak_use', $2, -1)
       on conflict (user_id, source_type, source_id) do nothing
       returning id`,
      [userId, day],
    );
    return result.rowCount === 1;
  }

  async grantFreezeInTransaction(
    tx: DatabaseTransaction,
    userId: string,
    sourceId: string,
  ): Promise<boolean> {
    await this.ensureAndLockStreak(tx, userId);
    if (await this.availableFreezes(tx, userId) >= 2) return false;
    const result = await tx.query(
      `insert into glory_freeze_ledger (user_id, source_type, source_id, delta)
       values ($1, 'quest', $2, 1)
       on conflict (user_id, source_type, source_id) do nothing
       returning id`,
      [userId, sourceId],
    );
    return result.rowCount === 1;
  }

  async updateStreak(
    tx: DatabaseTransaction,
    userId: string,
    day: string,
    voteStreakDays: number,
    predictionStreak: number,
  ): Promise<void> {
    await tx.query(
      `update glory_streak_state
       set last_activity_day = $2::date, vote_streak_days = $3,
           prediction_streak = $4, updated_at = now()
       where user_id = $1`,
      [userId, day, voteStreakDays, predictionStreak],
    );
  }

  async registerPredictionEventInTransaction(
    tx: DatabaseTransaction,
    input: {
      userId: string;
      sourceType: "duel" | "battle";
      sourceId: string;
      correct: boolean;
      occurredAt: Date;
    },
  ): Promise<boolean> {
    const result = await tx.query(
      `insert into glory_prediction_events (source_type, source_id, user_id, correct, occurred_at)
       values ($1, $2, $3, $4, $5)
       on conflict do nothing returning user_id`,
      [input.sourceType, input.sourceId, input.userId, input.correct, input.occurredAt],
    );
    return result.rowCount === 1;
  }

  async updatePredictionStreak(tx: DatabaseTransaction, userId: string, streak: number): Promise<void> {
    await tx.query(
      "update glory_streak_state set prediction_streak = $2, updated_at = now() where user_id = $1",
      [userId, streak],
    );
  }

  async addFlairInTransaction(
    tx: DatabaseTransaction,
    userId: string,
    sourceType: "duel" | "battle" | "quest" | "compensation",
    sourceId: string,
    delta: number,
  ): Promise<boolean> {
    const result = await tx.query(
      `insert into flair_ledger (user_id, source_type, source_id, delta)
       values ($1, $2, $3, $4)
       on conflict (user_id, source_type, source_id) do nothing returning id`,
      [userId, sourceType, sourceId, delta],
    );
    return result.rowCount === 1;
  }

  async beginVerdictApplication(
    tx: DatabaseTransaction,
    sourceType: "duel" | "battle",
    sourceId: string,
  ): Promise<boolean> {
    const result = await tx.query(
      `insert into glory_verdict_applications (source_type, source_id)
       values ($1, $2) on conflict do nothing returning source_id`,
      [sourceType, sourceId],
    );
    return result.rowCount === 1;
  }

  async registerCreatorResult(
    tx: DatabaseTransaction,
    input: {
      sourceType: "duel" | "battle";
      sourceId: string;
      userId: string;
      outcome: "won" | "lost";
      comeback: boolean;
      occurredAt: Date;
    },
  ): Promise<boolean> {
    const result = await tx.query(
      `insert into glory_creator_results
         (source_type, source_id, user_id, outcome, comeback, occurred_at)
       values ($1, $2, $3, $4, $5, $6)
       on conflict do nothing returning user_id`,
      [input.sourceType, input.sourceId, input.userId, input.outcome, input.comeback, input.occurredAt],
    );
    if (result.rowCount !== 1) return false;
    await this.registerSubject(tx, "creator", input.userId);
    if (input.outcome === "won") {
      await this.awardInTransaction(tx, input.userId, "creator-first-victory", "permanent", input.sourceType, input.sourceId);
      if (input.sourceType === "battle") {
        await this.awardInTransaction(tx, input.userId, "battle-winner", "permanent", input.sourceType, input.sourceId);
      }
      if (input.comeback) {
        await this.awardInTransaction(tx, input.userId, "creator-comeback", "permanent", input.sourceType, input.sourceId);
      }
      const streak = await tx.query<{ wins: number }>(
        `select count(*)::int as wins from (
           select outcome from glory_creator_results where user_id = $1
           order by occurred_at desc limit 5
         ) recent where outcome = 'won'`,
        [input.userId],
      );
      if ((streak.rows[0]?.wins ?? 0) === 5) {
        await this.awardInTransaction(tx, input.userId, "creator-unbeaten", "permanent", input.sourceType, input.sourceId);
      }
    }
    return true;
  }

  async applyDecisiveVoteInTransaction(
    tx: DatabaseTransaction,
    userId: string,
    sourceType: "duel" | "battle",
    sourceId: string,
  ): Promise<void> {
    await this.registerSubject(tx, "voter", userId);
    await this.awardInTransaction(tx, userId, "voter-decisive-voice", "permanent", sourceType, sourceId);
  }

  async awardInTransaction(
    tx: DatabaseTransaction,
    userId: string,
    awardCode: string,
    seasonKey: string,
    sourceType: string,
    sourceId: string,
  ): Promise<boolean> {
    const catalog = await tx.query<{ family: "creator" | "voter" | "tribe" }>(
      "select family from glory_catalog where code = $1",
      [awardCode],
    );
    if (catalog.rows[0] && catalog.rows[0].family !== "tribe") {
      await this.registerSubject(tx, catalog.rows[0].family, userId);
    }
    const result = await tx.query(
      `insert into glory_awards (user_id, award_code, season_key, source_type, source_id)
       values ($1, $2, $3, $4, $5)
       on conflict (user_id, award_code, season_key) do nothing returning id`,
      [userId, awardCode, seasonKey, sourceType, sourceId],
    );
    return result.rowCount === 1;
  }

  async registerSubject(tx: DatabaseTransaction, family: "creator" | "voter" | "tribe", subjectId: string): Promise<void> {
    await tx.query(
      `insert into glory_subjects (family, subject_id) values ($1, $2)
       on conflict (family, subject_id) do nothing`,
      [family, subjectId],
    );
  }

  async getTopFlairBalances(userIds: string[]): Promise<Map<string, number>> {
    if (userIds.length === 0) return new Map();
    const result = await this.pool.query<{ user_id: string; flair: number }>(
      `select user_id, greatest(sum(delta), 0)::int as flair
       from flair_ledger where user_id = any($1::uuid[])
       group by user_id`,
      [userIds],
    );
    return new Map(result.rows.map((row) => [row.user_id, row.flair]));
  }

  async createJurySnapshotInTransaction(
    tx: DatabaseTransaction,
    input: {
      id: string;
      battleId: string;
      candidateHash: string;
      seedCommitment: string;
      seedCiphertext: Buffer;
      status: JuryDraw["status"];
      candidates: Array<{ userId: string; flair: number; snapshotRank: number }>;
    },
  ): Promise<JuryDraw> {
    await tx.query("select pg_advisory_xact_lock(hashtextextended($1, 0))", [`jury:${input.battleId}`]);
    const existing = await tx.query<DrawRow>(
      `select id, battle_id, candidate_hash, seed_commitment, seed_ciphertext, status,
              created_at, selected_at, revealed_at
       from people_jury_draws where battle_id = $1 for update`,
      [input.battleId],
    );
    if (existing.rows[0]) return mapDraw(existing.rows[0]);

    const created = await tx.query<DrawRow>(
      `insert into people_jury_draws
         (id, battle_id, candidate_hash, seed_commitment, seed_ciphertext, status)
       values ($1, $2, $3, $4, $5, $6)
       returning id, battle_id, candidate_hash, seed_commitment, seed_ciphertext, status,
                 created_at, selected_at, revealed_at`,
      [input.id, input.battleId, input.candidateHash, input.seedCommitment, input.seedCiphertext, input.status],
    );
    for (const candidate of input.candidates) {
      await tx.query(
        `insert into people_jury_candidates
           (draw_id, user_id, flair, snapshot_rank, draw_order, state)
         values ($1, $2, $3, $4, $4, 'reserve')`,
        [input.id, candidate.userId, candidate.flair, candidate.snapshotRank],
      );
    }
    return mapDraw(created.rows[0]!);
  }

  async getJuryDraw(battleId: string): Promise<JuryDraw | null> {
    const result = await this.pool.query<DrawRow>(
      `select id, battle_id, candidate_hash, seed_commitment, seed_ciphertext, status,
              created_at, selected_at, revealed_at
       from people_jury_draws where battle_id = $1`,
      [battleId],
    );
    return result.rows[0] ? mapDraw(result.rows[0]) : null;
  }

  async pendingJuryInvitationsForDraw(
    drawId: string,
  ): Promise<Array<{ id: string; userId: string; battleId: string }>> {
    const result = await this.pool.query<{
      id: string;
      user_id: string;
      battle_id: string;
    }>(
      `select i.id, i.user_id, d.battle_id
       from people_jury_invitations i
       join people_jury_draws d on d.id = i.draw_id
       where i.draw_id = $1 and i.status = 'pending'
       order by i.invitation_order`,
      [drawId],
    );
    return result.rows.map((row) => ({
      id: row.id,
      userId: row.user_id,
      battleId: row.battle_id,
    }));
  }

  async drawIdForJuryInvitation(invitationId: string, userId: string): Promise<string | null> {
    const result = await this.pool.query<{ draw_id: string }>(
      `select draw_id from people_jury_invitations
       where id = $1 and user_id = $2`,
      [invitationId, userId],
    );
    return result.rows[0]?.draw_id ?? null;
  }

  async peopleJuryPanel(battleId: string): Promise<{
    draw: JuryDraw;
    creatorAId: string;
    creatorBId: string;
    members: Array<{ userId: string; choiceSide: "A" | "B" | null }>;
  } | null> {
    const draw = await this.getJuryDraw(battleId);
    if (!draw) return null;
    const battle = await this.pool.query<{ creator_a: string; creator_b: string }>(
      "select creator_a, creator_b from battles where id = $1",
      [battleId],
    );
    const candidates = battle.rows[0];
    if (!candidates) return null;
    if (draw.status !== "revealed") {
      return {
        draw,
        creatorAId: candidates.creator_a,
        creatorBId: candidates.creator_b,
        members: [],
      };
    }
    const result = await this.pool.query<{
      user_id: string;
      choice_side: "A" | "B" | null;
    }>(
      `select i.user_id,
              (select v.side from votes v
               where v.battle_id = d.battle_id and v.user_id = i.user_id::text
               order by v.round desc limit 1) as choice_side
       from people_jury_invitations i
       join people_jury_draws d on d.id = i.draw_id
       where d.id = $1 and i.status = 'accepted'
       order by i.invitation_order`,
      [draw.id],
    );
    return {
      draw,
      creatorAId: candidates.creator_a,
      creatorBId: candidates.creator_b,
      members: result.rows.map((row) => ({
        userId: row.user_id,
        choiceSide: row.choice_side,
      })),
    };
  }

  async getJuryCandidates(drawId: string): Promise<JuryCandidate[]> {
    const result = await this.pool.query<{
      user_id: string;
      flair: number;
      snapshot_rank: number;
      draw_order: number;
      state: JuryCandidate["state"];
    }>(
      `select user_id, flair, snapshot_rank, draw_order, state
       from people_jury_candidates where draw_id = $1 order by draw_order, user_id`,
      [drawId],
    );
    return result.rows.map((row) => ({
      userId: row.user_id,
      flair: row.flair,
      snapshotRank: row.snapshot_rank,
      drawOrder: row.draw_order,
      state: row.state,
    }));
  }

  async applyJuryOrderInTransaction(
    tx: DatabaseTransaction,
    drawId: string,
    orderedUserIds: string[],
  ): Promise<void> {
    const draw = await tx.query<{ status: JuryDraw["status"] }>(
      "select status from people_jury_draws where id = $1 for update",
      [drawId],
    );
    if (draw.rows[0]?.status !== "committed") return;
    await tx.query(
      `update people_jury_candidates
       set draw_order = draw_order + 1000000, state = 'reserve'
       where draw_id = $1`,
      [drawId],
    );
    for (let index = 0; index < orderedUserIds.length; index += 1) {
      const userId = orderedUserIds[index]!;
      const order = index + 1;
      await tx.query(
        `update people_jury_candidates set draw_order = $3, state = $4
         where draw_id = $1 and user_id = $2`,
        [drawId, userId, order, order <= 14 ? "waiting" : "reserve"],
      );
    }
    await tx.query(
      `update people_jury_draws
       set status = case when $2::boolean then 'cancelled' else 'inviting' end,
           selected_at = now()
       where id = $1 and status = 'committed'`,
      [drawId, orderedUserIds.length < 7],
    );
    if (orderedUserIds.length >= 7) {
      for (let index = 0; index < 7; index += 1) {
        await this.inviteNextJuryCandidate(tx, drawId);
      }
    }
  }

  async inviteNextJuryCandidate(tx: DatabaseTransaction, drawId: string): Promise<boolean> {
    const candidate = await tx.query<{ user_id: string; draw_order: number }>(
      `select c.user_id, c.draw_order
       from people_jury_candidates c
       where c.draw_id = $1 and c.state = 'waiting' and c.draw_order <= 14
       order by c.draw_order
       limit 1
       for update`,
      [drawId],
    );
    const row = candidate.rows[0];
    if (!row) {
      const accepted = await tx.query<{ accepted: number }>(
        "select count(*)::int as accepted from people_jury_invitations where draw_id = $1 and status = 'accepted'",
        [drawId],
      );
      if ((accepted.rows[0]?.accepted ?? 0) < 7) {
        await tx.query(
          `update people_jury_draws set status = 'cancelled'
           where id = $1 and status = 'inviting'`,
          [drawId],
        );
      }
      return false;
    }
    await tx.query(
      `insert into people_jury_invitations (id, draw_id, user_id, invitation_order, status)
       values (gen_random_uuid(), $1, $2, $3, 'pending')
       on conflict (draw_id, user_id) do nothing`,
      [drawId, row.user_id, row.draw_order],
    );
    await tx.query(
      `update people_jury_candidates set state = 'invited'
       where draw_id = $1 and user_id = $2 and state = 'waiting'`,
      [drawId, row.user_id],
    );
    return true;
  }

  async respondToJuryInvitation(
    invitationId: string,
    userId: string,
    accept: boolean,
  ): Promise<"accepted" | "declined" | "missing" | "closed"> {
    return this.transaction(async (client) => {
      const invitation = await client.query<{
        draw_id: string;
        status: string;
      }>(
        `select draw_id, status from people_jury_invitations
         where id = $1 and user_id = $2 for update`,
        [invitationId, userId],
      );
      const row = invitation.rows[0];
      if (!row) return "missing";
      if (row.status !== "pending") return "closed";
      await client.query("select id from people_jury_draws where id = $1 for update", [row.draw_id]);
      await client.query(
        `update people_jury_invitations
         set status = $3, responded_at = now()
         where id = $1 and user_id = $2`,
        [invitationId, userId, accept ? "accepted" : "declined"],
      );
      await client.query(
        `update people_jury_candidates set state = $3
         where draw_id = $1 and user_id = $2`,
        [row.draw_id, userId, accept ? "accepted" : "declined"],
      );
      if (accept) {
        const acceptedCount = await client.query<{ count: number }>(
          "select count(*)::int as count from people_jury_invitations where draw_id = $1 and status = 'accepted'",
          [row.draw_id],
        );
        if ((acceptedCount.rows[0]?.count ?? 0) >= 7) {
          await client.query(
            `update people_jury_draws set status = 'complete'
             where id = $1 and status = 'inviting'`,
            [row.draw_id],
          );
          await client.query(
            `update people_jury_invitations set status = 'cancelled', responded_at = now()
             where draw_id = $1 and status = 'pending'`,
            [row.draw_id],
          );
          await client.query(
            `update people_jury_candidates set state = 'cancelled'
             where draw_id = $1 and state in ('waiting', 'invited')`,
            [row.draw_id],
          );
        }
      } else {
        await this.inviteNextJuryCandidate(client, row.draw_id);
      }
      return accept ? "accepted" : "declined";
    });
  }

  async revealJuryDrawInTransaction(tx: DatabaseTransaction, drawId: string): Promise<boolean> {
    const result = await tx.query(
      `update people_jury_draws set status = 'revealed', revealed_at = now()
       where id = $1 and status in ('complete', 'cancelled')
       returning id`,
      [drawId],
    );
    return result.rowCount === 1;
  }

  async revealJuryForBattleInTransaction(
    tx: DatabaseTransaction,
    battleId: string,
  ): Promise<boolean> {
    const draw = await tx.query<{ id: string }>(
      `select id from people_jury_draws where battle_id = $1 for update`,
      [battleId],
    );
    const drawId = draw.rows[0]?.id;
    return drawId ? this.revealJuryDrawInTransaction(tx, drawId) : false;
  }

  async acceptedPeopleJuryIdsInTransaction(
    tx: DatabaseTransaction,
    battleId: string,
  ): Promise<string[]> {
    const result = await tx.query<{ user_id: string }>(
      `select invitation.user_id
       from people_jury_invitations invitation
       join people_jury_draws draw on draw.id = invitation.draw_id
       where draw.battle_id = $1 and invitation.status = 'accepted'
       order by invitation.invitation_order
       for update of invitation`,
      [battleId],
    );
    return result.rows.map((row) => row.user_id);
  }
}
