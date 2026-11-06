import { Inject, Injectable } from "@nestjs/common";
import type { Pool, PoolClient } from "pg";
import { DB_POOL, type DatabaseTransaction } from "../db/database.ts";
import type { DailyQuestKind } from "./challenges.ts";

export interface DailyQuestRecord {
  kind: DailyQuestKind;
  progress: number;
  completedAt: Date | null;
}

export interface DailyChallengeStatus {
  streakDays: number;
  streakHistory: boolean[];
  freezeCount: number;
}

export interface WeeklyCampRecord {
  id: string;
  weekStart: string;
  startsAt: Date;
  endsAt: Date;
  nameA: string;
  nameB: string;
}

export interface WeeklyCampSummary extends WeeklyCampRecord {
  membersA: number;
  membersB: number;
  votesA: number;
  votesB: number;
  selectedSide: "A" | "B" | null;
}

export interface CommunityChallengeRecord {
  id: string;
  kind: "flash" | "sunday_photo";
  title: string;
  theme: string;
  startsAt: Date;
  endsAt: Date;
  status: "scheduled" | "open" | "closed" | "cancelled";
}

@Injectable()
export class ChallengesRepository {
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

  async dailyQuestProgress(userId: string, activityDay: string): Promise<DailyQuestRecord[]> {
    const result = await this.pool.query<{
      quest_kind: DailyQuestKind;
      progress: number;
      completed_at: Date | null;
    }>(
      `select quest_kind, progress, completed_at
       from daily_quest_progress
       where user_id = $1 and activity_day = $2::date
       order by quest_kind`,
      [userId, activityDay],
    );
    return result.rows.map((row) => ({
      kind: row.quest_kind,
      progress: row.progress,
      completedAt: row.completed_at,
    }));
  }

  async dailyChallengeStatus(
    userId: string,
    weekStart: string,
  ): Promise<DailyChallengeStatus> {
    const [streakResult, historyResult, freezesResult] = await Promise.all([
      this.pool.query<{ vote_streak_days: number }>(
        "select vote_streak_days from glory_streak_state where user_id = $1",
        [userId],
      ),
      this.pool.query<{ did_vote: boolean }>(
        `select exists (
           select 1 from glory_daily_votes v
           where v.user_id = $1 and v.activity_day = days.day::date
         ) as did_vote
         from generate_series($2::date, $2::date + 6, interval '1 day') days(day)
         order by days.day`,
        [userId, weekStart],
      ),
      this.pool.query<{ freezes: number }>(
        `select greatest(coalesce(sum(delta), 0), 0)::int as freezes
         from glory_freeze_ledger where user_id = $1`,
        [userId],
      ),
    ]);
    return {
      streakDays: streakResult.rows[0]?.vote_streak_days ?? 0,
      streakHistory: historyResult.rows.map(({ did_vote }) => did_vote),
      freezeCount: freezesResult.rows[0]?.freezes ?? 0,
    };
  }

  async streaksAtRisk(activityDay: string): Promise<Array<{ userId: string; streakDays: number }>> {
    const result = await this.pool.query<{ user_id: string; vote_streak_days: number }>(
      `select s.user_id, s.vote_streak_days
       from glory_streak_state s
       where s.vote_streak_days > 0
         and s.last_activity_day = $1::date - 1
         and not exists (
           select 1 from glory_daily_votes v
           where v.user_id = s.user_id and v.activity_day = $1::date
         )
         and not exists (
           select 1 from glory_freeze_ledger f
           where f.user_id = s.user_id
           group by f.user_id
           having sum(f.delta) > 0
         )`,
      [activityDay],
    );
    return result.rows.map((row) => ({
      userId: row.user_id,
      streakDays: row.vote_streak_days,
    }));
  }

  async recordQuestActionInTransaction(
    tx: DatabaseTransaction,
    input: {
      userId: string;
      activityDay: string;
      kind: DailyQuestKind;
      sourceType: "duel_vote" | "duel_prediction" | "share_open";
      sourceId: string;
      goal: number;
    },
  ): Promise<{ recorded: boolean; progress: Record<DailyQuestKind, number>; completedNow: boolean }> {
    const inserted = await tx.query(
      `insert into daily_quest_actions (user_id, activity_day, quest_kind, source_type, source_id)
       values ($1, $2::date, $3, $4, $5)
       on conflict do nothing returning source_id`,
      [input.userId, input.activityDay, input.kind, input.sourceType, input.sourceId],
    );
    const kinds: DailyQuestKind[] = ["prediction", "share_open", "vote"];
    for (const kind of kinds) {
      await tx.query(
        `insert into daily_quest_progress (user_id, activity_day, quest_kind, progress)
         values ($1, $2::date, $3, 0)
         on conflict do nothing`,
        [input.userId, input.activityDay, kind],
      );
    }
    const states = await tx.query<{ quest_kind: DailyQuestKind; progress: number }>(
      `select quest_kind, progress
       from daily_quest_progress
       where user_id = $1 and activity_day = $2::date
       order by quest_kind
       for update`,
      [input.userId, input.activityDay],
    );
    const progress: Record<DailyQuestKind, number> = {
      vote: 0,
      prediction: 0,
      share_open: 0,
    };
    for (const row of states.rows) progress[row.quest_kind] = row.progress;
    if (inserted.rowCount !== 1 || progress[input.kind] >= input.goal) {
      return { recorded: false, progress, completedNow: false };
    }
    progress[input.kind] += 1;
    const completedNow = progress[input.kind] === input.goal;
    await tx.query(
      `update daily_quest_progress
       set progress = $3, completed_at = case when $4 then now() else completed_at end, updated_at = now()
       where user_id = $1 and activity_day = $2::date and quest_kind = $5`,
      [input.userId, input.activityDay, progress[input.kind], completedNow, input.kind],
    );
    return { recorded: true, progress, completedNow };
  }

  async createShareLink(userId: string, activityDay: string, tokenHash: string): Promise<string> {
    const result = await this.pool.query<{ id: string }>(
      `insert into challenge_share_links (user_id, activity_day, token_hash)
       values ($1, $2::date, $3) returning id`,
      [userId, activityDay, tokenHash],
    );
    return result.rows[0]!.id;
  }

  async openShareLink(
    tx: DatabaseTransaction,
    tokenHash: string,
    openedBy: string,
  ): Promise<{ id: string; userId: string } | null> {
    const result = await tx.query<{ id: string; user_id: string }>(
      `update challenge_share_links
       set opened_by = $2, opened_at = now()
       where token_hash = $1 and opened_by is null and user_id <> $2
       returning id, user_id`,
      [tokenHash, openedBy],
    );
    const row = result.rows[0];
    return row ? { id: row.id, userId: row.user_id } : null;
  }

  async createWeeklyCamp(input: {
    weekStart: string;
    startsAt: Date;
    endsAt: Date;
    nameA: string;
    nameB: string;
    createdBy: string;
  }): Promise<WeeklyCampRecord> {
    const result = await this.pool.query<{
      id: string;
      week_start: string;
      starts_at: Date;
      ends_at: Date;
      name_a: string;
      name_b: string;
    }>(
      `insert into weekly_camps (week_start, starts_at, ends_at, name_a, name_b, created_by)
       values ($1::date, $2, $3, $4, $5, $6)
       returning id, week_start::text, starts_at, ends_at, name_a, name_b`,
      [input.weekStart, input.startsAt, input.endsAt, input.nameA, input.nameB, input.createdBy],
    );
    return mapWeeklyCamp(result.rows[0]!);
  }

  async weeklyCamp(weekStart: string): Promise<WeeklyCampRecord | null> {
    const result = await this.pool.query<{
      id: string;
      week_start: string;
      starts_at: Date;
      ends_at: Date;
      name_a: string;
      name_b: string;
    }>(
      `select id, week_start::text, starts_at, ends_at, name_a, name_b
       from weekly_camps where week_start = $1::date`,
      [weekStart],
    );
    return result.rows[0] ? mapWeeklyCamp(result.rows[0]) : null;
  }

  async weeklyCampSummary(weekStart: string, userId: string): Promise<WeeklyCampSummary | null> {
    const result = await this.pool.query<{
      id: string;
      week_start: string;
      starts_at: Date;
      ends_at: Date;
      name_a: string;
      name_b: string;
      members_a: number;
      members_b: number;
      votes_a: number;
      votes_b: number;
      selected_side: "A" | "B" | null;
    }>(
      `select c.id, c.week_start::text, c.starts_at, c.ends_at, c.name_a, c.name_b,
              count(distinct m.user_id) filter (where m.side = 'A')::int as members_a,
              count(distinct m.user_id) filter (where m.side = 'B')::int as members_b,
              count(v.id) filter (where m.side = 'A')::int as votes_a,
              count(v.id) filter (where m.side = 'B')::int as votes_b,
              (select member.side from weekly_camp_members member
               where member.week_start = c.week_start and member.user_id = $2) as selected_side
       from weekly_camps c
       left join weekly_camp_members m on m.week_start = c.week_start
       left join duel_votes v
         on v.voter_id = m.user_id
        and v.created_at >= greatest(m.joined_at, c.starts_at)
        and v.created_at < c.ends_at
       where c.week_start = $1::date
       group by c.id`,
      [weekStart, userId],
    );
    const row = result.rows[0];
    return row
      ? {
          ...mapWeeklyCamp(row),
          membersA: row.members_a,
          membersB: row.members_b,
          votesA: row.votes_a,
          votesB: row.votes_b,
          selectedSide: row.selected_side,
        }
      : null;
  }

  async joinWeeklyCamp(
    weekStart: string,
    userId: string,
    side: "A" | "B",
  ): Promise<"joined" | "same" | "different"> {
    return this.transaction(async (tx) => {
      const current = await tx.query<{ side: "A" | "B" }>(
        `select side from weekly_camp_members
         where week_start = $1::date and user_id = $2
         for update`,
        [weekStart, userId],
      );
      if (current.rows[0]) return current.rows[0].side === side ? "same" : "different";
      const inserted = await tx.query(
        `insert into weekly_camp_members (week_start, user_id, side)
         values ($1::date, $2, $3)
         on conflict (week_start, user_id) do nothing returning user_id`,
        [weekStart, userId, side],
      );
      if (inserted.rowCount === 1) return "joined";
      const raced = await tx.query<{ side: "A" | "B" }>(
        `select side from weekly_camp_members
         where week_start = $1::date and user_id = $2`,
        [weekStart, userId],
      );
      return raced.rows[0]?.side === side ? "same" : "different";
    });
  }

  async createCommunityChallenge(input: {
    kind: "flash" | "sunday_photo";
    title: string;
    theme: string;
    startsAt: Date;
    endsAt: Date;
    createdBy: string;
  }): Promise<CommunityChallengeRecord> {
    const result = await this.pool.query<{
      id: string;
      kind: CommunityChallengeRecord["kind"];
      title: string;
      theme: string;
      starts_at: Date;
      ends_at: Date;
      status: CommunityChallengeRecord["status"];
    }>(
      `insert into community_challenges (kind, title, theme, starts_at, ends_at, status, created_by)
       values ($1, $2, $3, $4, $5, 'scheduled', $6)
       returning id, kind, title, theme, starts_at, ends_at, status`,
      [input.kind, input.title, input.theme, input.startsAt, input.endsAt, input.createdBy],
    );
    return mapCommunityChallenge(result.rows[0]!);
  }

  async communityChallenges(now: Date): Promise<CommunityChallengeRecord[]> {
    const result = await this.pool.query<{
      id: string;
      kind: CommunityChallengeRecord["kind"];
      title: string;
      theme: string;
      starts_at: Date;
      ends_at: Date;
      status: CommunityChallengeRecord["status"];
    }>(
      `select id, kind, title, theme, starts_at, ends_at, 'open'::text as status
       from community_challenges
       where status <> 'cancelled'
         and starts_at <= $1
         and ends_at > $1 - interval '7 days'
       order by ends_at, id`,
      [now],
    );
    return result.rows.map(mapCommunityChallenge);
  }

  async communityChallenge(id: string, now: Date): Promise<CommunityChallengeRecord | null> {
    const result = await this.pool.query<{
      id: string;
      kind: CommunityChallengeRecord["kind"];
      title: string;
      theme: string;
      starts_at: Date;
      ends_at: Date;
      status: CommunityChallengeRecord["status"];
    }>(
      `select id, kind, title, theme, starts_at, ends_at,
              case
                when status in ('closed', 'cancelled') then status
                when starts_at > $2 then 'scheduled'
                when ends_at <= $2 then 'closed'
                else 'open'
              end as status
       from community_challenges where id = $1`,
      [id, now],
    );
    return result.rows[0] ? mapCommunityChallenge(result.rows[0]) : null;
  }

  async addSubmission(
    challengeId: string,
    userId: string,
    postId: string,
  ): Promise<{ id: string; inserted: boolean } | null> {
    const result = await this.pool.query<{ id: string }>(
      `insert into challenge_submissions (challenge_id, user_id, post_id)
       values ($1, $2, $3)
       on conflict (challenge_id, user_id) do nothing returning id`,
      [challengeId, userId, postId],
    );
    const row = result.rows[0];
    if (row) return { id: row.id, inserted: true };
    const existing = await this.pool.query<{ id: string }>(
      `select id from challenge_submissions where challenge_id = $1 and user_id = $2`,
      [challengeId, userId],
    );
    return existing.rows[0] ? { id: existing.rows[0].id, inserted: false } : null;
  }

  async submission(challengeId: string, submissionId: string) {
    const result = await this.pool.query<{ id: string; user_id: string; post_id: string }>(
      `select id, user_id, post_id from challenge_submissions
       where challenge_id = $1 and id = $2`,
      [challengeId, submissionId],
    );
    const row = result.rows[0];
    return row ? { id: row.id, userId: row.user_id, postId: row.post_id } : null;
  }

  async challengeVoteForUser(
    challengeId: string,
    userId: string,
  ): Promise<string | null> {
    const result = await this.pool.query<{ submission_id: string }>(
      `select submission_id
       from challenge_votes
       where challenge_id = $1 and user_id = $2`,
      [challengeId, userId],
    );
    return result.rows[0]?.submission_id ?? null;
  }

  async voteOnSubmission(
    challengeId: string,
    submissionId: string,
    userId: string,
  ): Promise<"recorded" | "same" | "different"> {
    const result = await this.pool.query(
      `insert into challenge_votes (challenge_id, submission_id, user_id)
       values ($1, $2, $3)
       on conflict (challenge_id, user_id) do nothing returning submission_id`,
      [challengeId, submissionId, userId],
    );
    if (result.rowCount === 1) return "recorded";
    const existing = await this.pool.query<{ submission_id: string }>(
      `select submission_id from challenge_votes where challenge_id = $1 and user_id = $2`,
      [challengeId, userId],
    );
    return existing.rows[0]?.submission_id === submissionId ? "same" : "different";
  }

  async challengeEntries(challengeId: string) {
    const result = await this.pool.query<{
      id: string;
      user_id: string;
      post_id: string;
      vote_count: number;
      created_at: Date;
    }>(
      `select s.id, s.user_id, s.post_id, count(v.user_id)::int as vote_count, s.created_at
       from challenge_submissions s
       left join challenge_votes v on v.submission_id = s.id
       where s.challenge_id = $1
       group by s.id
       order by vote_count desc, s.created_at, s.id`,
      [challengeId],
    );
    return result.rows.map((row) => ({
      id: row.id,
      userId: row.user_id,
      postId: row.post_id,
      votes: row.vote_count,
      submittedAt: row.created_at,
    }));
  }

  async challengeParticipants(challengeId: string): Promise<string[]> {
    const result = await this.pool.query<{ user_id: string }>(
      `select distinct user_id
       from challenge_submissions
       where challenge_id = $1
       order by user_id`,
      [challengeId],
    );
    return result.rows.map(({ user_id }) => user_id);
  }
}

function mapWeeklyCamp(row: {
  id: string;
  week_start: string;
  starts_at: Date;
  ends_at: Date;
  name_a: string;
  name_b: string;
}): WeeklyCampRecord {
  return {
    id: row.id,
    weekStart: row.week_start,
    startsAt: row.starts_at,
    endsAt: row.ends_at,
    nameA: row.name_a,
    nameB: row.name_b,
  };
}

function mapCommunityChallenge(row: {
  id: string;
  kind: CommunityChallengeRecord["kind"];
  title: string;
  theme: string;
  starts_at: Date;
  ends_at: Date;
  status: CommunityChallengeRecord["status"];
}): CommunityChallengeRecord {
  return {
    id: row.id,
    kind: row.kind,
    title: row.title,
    theme: row.theme,
    startsAt: row.starts_at,
    endsAt: row.ends_at,
    status: row.status,
  };
}
