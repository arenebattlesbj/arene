import { Inject, Injectable } from "@nestjs/common";
import type { Pool } from "pg";
import { DB_POOL, type DatabaseTransaction } from "../db/database.ts";
import type { ProfileCursor, ProfileFieldsUpdate } from "./profiles.ts";

function escapeLike(value: string): string {
  return value.replace(/\\|%|_/g, (character) => `\\${character}`);
}

export interface ProfileSummary {
  id: string;
  name: string;
  createdAt: Date;
  category: string | null;
  presentation: string | null;
  campName: string | null;
  campColorId: string | null;
  verified: boolean;
  followers: number;
  following: number;
  publicationCount: number;
  duelCount: number;
  avatarMediaId: string | null;
  coverMediaId: string | null;
  avatarUrl: string | null;
  coverUrl: string | null;
  isFollowing: boolean;
  tribe: { name: string; memberCount: number; isMember: boolean } | null;
}

export interface RegieCreator {
  id: string;
  name: string;
  createdAt: Date;
  campName: string | null;
  campColorId: string | null;
}

export interface CreatorTribe {
  creatorId: string;
  name: string;
}

export interface CreatorTribeMembership {
  creatorId: string;
  name: string;
  memberCount: number;
  isMember: boolean;
}

export interface CreatorCommunity {
  creatorId: string;
  creatorName: string;
  name: string;
  memberCount: number;
  isMember: boolean;
  avatarMediaId: string | null;
  campName: string | null;
  campColorId: string | null;
}

export interface CreatorTribeActivity {
  memberCount: number;
  isMember: boolean;
  upcomingDuels: Array<{ id: string; question: string; opensAt: Date }>;
  recentPosts: Array<{ id: string; body: string | null; createdAt: Date }>;
}

export interface TrendingCreatorRecord {
  id: string;
  name: string;
  followers: number;
  avatarMediaId: string | null;
  campName: string | null;
  campColorId: string | null;
}

export interface CampIdentityRecord {
  creatorId: string;
  creatorName: string;
  campName: string | null;
  campColorId: string | null;
}

export interface ProfileConnection {
  id: string;
  name: string;
  verified: boolean;
  avatarUrl: string | null;
  createdAt: Date;
  avatarMediaId: string | null;
  followers: number;
  isFollowing: boolean;
}

export interface ProfileConnectionsPage {
  items: ProfileConnection[];
  nextCursor: ProfileCursor | null;
}

@Injectable()
export class ProfilesRepository {
  private readonly pool: Pool;

  constructor(@Inject(DB_POOL) pool: Pool) {
    this.pool = pool;
  }

  async accountPreferences(userId: string) {
    const preferences = await this.pool.query<{
      private_account: boolean;
      allow_duels: boolean;
      allow_comments: boolean;
      show_season_credits: boolean;
      data_saver: boolean;
    }>(`
      insert into account_preferences (user_id) values ($1)
      on conflict (user_id) do update set user_id = excluded.user_id
      returning private_account, allow_duels, allow_comments, show_season_credits, data_saver
    `,
      [userId],
    );
    const row = preferences.rows[0];
    if (!row) throw new Error("Les préférences du compte n’ont pas été créées.");
    return {
      privateAccount: row.private_account,
      allowDuels: row.allow_duels,
      allowComments: row.allow_comments,
      showSeasonCredits: row.show_season_credits,
      dataSaver: row.data_saver,
    };
  }

  async updateAccountPreferences(
    userId: string,
    input: Partial<{
      privateAccount: boolean;
      allowDuels: boolean;
      allowComments: boolean;
      showSeasonCredits: boolean;
      dataSaver: boolean;
    }>,
  ) {
    await this.pool.query(
      `insert into account_preferences
         (user_id, private_account, allow_duels, allow_comments, show_season_credits, data_saver)
       values ($1, coalesce($2, false), coalesce($3, true), coalesce($4, true), coalesce($5, true), coalesce($6, false))
       on conflict (user_id) do update set
         private_account = coalesce($2, account_preferences.private_account),
         allow_duels = coalesce($3, account_preferences.allow_duels),
         allow_comments = coalesce($4, account_preferences.allow_comments),
         show_season_credits = coalesce($5, account_preferences.show_season_credits),
         data_saver = coalesce($6, account_preferences.data_saver),
         updated_at = now()`,
      [
        userId,
        input.privateAccount ?? null,
        input.allowDuels ?? null,
        input.allowComments ?? null,
        input.showSeasonCredits ?? null,
        input.dataSaver ?? null,
      ],
    );
    return this.accountPreferences(userId);
  }

  async profile(userId: string, viewerId: string): Promise<ProfileSummary | null> {
    const result = await this.pool.query<{
      id: string;
      pseudo: string;
      created_at: Date;
      category: string | null;
      presentation: string | null;
      camp_name: string | null;
      camp_color_id: string | null;
      verified: boolean;
      followers: number;
      following: number;
      publication_count: number;
      duel_count: number;
      is_following: boolean;
      tribe_name: string | null;
      tribe_member_count: number;
      tribe_is_member: boolean;
      avatar_media_id: string | null;
      cover_media_id: string | null;
    }>(
      `select u.id, u.pseudo, u.created_at, p.category, p.presentation,
              p.camp_name, p.camp_color_id, p.avatar_media_id, p.cover_media_id, t.name as tribe_name,
              exists (select 1 from user_roles r where r.user_id = u.id and r.role = 'createur_verifie') as verified,
              (select count(*)::int from follows f where f.followed_id = u.id) as followers,
              (select count(*)::int from follows f where f.follower_id = u.id) as following,
              (select count(*)::int from posts p where p.owner_id = u.id and p.status = 'published' and not p.moderation_hidden) as publication_count,
              (select count(*)::int from duel_candidates dc join duels d on d.id = dc.duel_id where dc.creator_id = u.id and d.status = 'published') as duel_count,
              exists (select 1 from follows f where f.follower_id = $2 and f.followed_id = u.id) as is_following,
              (select count(*)::int from creator_tribe_members m where m.creator_id = u.id) as tribe_member_count,
              exists (select 1 from creator_tribe_members m where m.creator_id = u.id and m.user_id = $2) as tribe_is_member
       from users u
       left join profiles p on p.user_id = u.id
       left join creator_tribes t on t.creator_id = u.id
       where u.id = $1 and u.status = 'active' and u.email_verified_at is not null`,
      [userId, viewerId],
    );
    const row = result.rows[0];
    if (!row) return null;
    return {
      id: row.id,
      name: row.pseudo,
      createdAt: row.created_at,
      category: row.category,
      presentation: row.presentation,
      campName: row.camp_name,
      campColorId: row.camp_color_id,
      verified: row.verified,
      followers: row.followers,
      following: row.following,
      publicationCount: row.publication_count,
      duelCount: row.duel_count,
      avatarMediaId: row.avatar_media_id,
      coverMediaId: row.cover_media_id,
      avatarUrl: null,
      coverUrl: null,
      isFollowing: row.is_following,
      tribe: row.tribe_name
        ? {
            name: row.tribe_name,
            memberCount: row.tribe_member_count,
            isMember: row.tribe_is_member,
          }
        : null,
    };
  }

  async regieCreators(q: string | undefined, limit: number, cursor: { createdAt: Date; id: string } | null): Promise<RegieCreator[]> {
    const result = await this.pool.query<{ id: string; pseudo: string; created_at: Date; camp_name: string | null; camp_color_id: string | null }>(
      `select u.id, u.pseudo, u.created_at, p.camp_name, p.camp_color_id
       from users u
       left join profiles p on p.user_id = u.id
       where u.status = 'active' and u.email_verified_at is not null
         and exists (select 1 from user_roles r where r.user_id = u.id and r.role = 'createur_verifie')
         and ($1::text is null or u.pseudo ilike '%' || $1 || '%')
         and ($3::timestamptz is null or (date_trunc('milliseconds', u.created_at), u.id) < ($3::timestamptz, $4::uuid))
       order by date_trunc('milliseconds', u.created_at) desc, u.id desc
       limit $2`,
      [q ? escapeLike(q.trim()) : null, limit, cursor?.createdAt ?? null, cursor?.id ?? null],
    );
    return result.rows.map((row) => ({ id: row.id, name: row.pseudo, createdAt: row.created_at, campName: row.camp_name, campColorId: row.camp_color_id }));
  }

  async ensureCreatorTribe(userId: string): Promise<CreatorTribe | null> {
    await this.pool.query(
      `insert into creator_tribes (creator_id, name)
       select u.id, 'Tribu ' || u.pseudo
       from users u
       where u.id = $1 and u.status = 'active' and u.email_verified_at is not null
         and exists (select 1 from user_roles r where r.user_id = u.id and r.role = 'createur_verifie')
       on conflict (creator_id) do nothing`,
      [userId],
    );
    const result = await this.pool.query<{ creator_id: string; name: string }>(
      "select creator_id, name from creator_tribes where creator_id = $1",
      [userId],
    );
    const row = result.rows[0];
    return row ? { creatorId: row.creator_id, name: row.name } : null;
  }

  async creatorTribes(userIds: readonly string[]): Promise<CreatorTribe[]> {
    if (userIds.length === 0) return [];
    const result = await this.pool.query<{ creator_id: string; name: string }>(
      `select t.creator_id, t.name
       from creator_tribes t
       join users u on u.id = t.creator_id and u.status = 'active' and u.email_verified_at is not null
       where t.creator_id = any($1::uuid[])
       order by t.creator_id`,
      [userIds],
    );
    return result.rows.map((row) => ({ creatorId: row.creator_id, name: row.name }));
  }

  async creatorTribeMembership(
    creatorId: string,
    userId: string,
  ): Promise<CreatorTribeMembership | null> {
    const result = await this.pool.query<{
      creator_id: string;
      name: string;
      member_count: number;
      is_member: boolean;
    }>(
      `select t.creator_id, t.name,
              (select count(*)::int from creator_tribe_members m where m.creator_id = t.creator_id) as member_count,
              exists (select 1 from creator_tribe_members m where m.creator_id = t.creator_id and m.user_id = $2) as is_member
       from creator_tribes t
       join users u on u.id = t.creator_id and u.status = 'active' and u.email_verified_at is not null
       where t.creator_id = $1`,
      [creatorId, userId],
    );
    const row = result.rows[0];
    return row
      ? {
          creatorId: row.creator_id,
          name: row.name,
          memberCount: row.member_count,
          isMember: row.is_member,
        }
      : null;
  }

  async communities(viewerId: string, excludedUserIds: string[]): Promise<{
    joined: CreatorCommunity[];
    discover: CreatorCommunity[];
  }> {
    await this.pool.query(
      `insert into creator_tribes (creator_id, name)
       select u.id, 'Tribu ' || u.pseudo
       from users u
       where u.status = 'active' and u.email_verified_at is not null
         and exists (select 1 from user_roles r where r.user_id = u.id and r.role = 'createur_verifie')
       on conflict (creator_id) do nothing`,
    );
    const [joined, discover] = await Promise.all([
      this.pool.query<CommunityRow>(
        `${COMMUNITY_SELECT}
         join creator_tribe_members m on m.creator_id = t.creator_id and m.user_id = $1
         where not (u.id = any($2::uuid[]))
         order by m.joined_at desc, u.id
         limit 50`,
        [viewerId, excludedUserIds],
      ),
      this.pool.query<CommunityRow>(
        `${COMMUNITY_SELECT}
         where u.id <> $1 and not (u.id = any($2::uuid[]))
           and not exists (
             select 1 from creator_tribe_members m
             where m.creator_id = t.creator_id and m.user_id = $1
           )
         order by member_count desc, t.creator_id
         limit 50`,
        [viewerId, excludedUserIds],
      ),
    ]);
    return {
      joined: joined.rows.map(toCommunity),
      discover: discover.rows.map(toCommunity),
    };
  }

  async creatorTribeActivity(creatorId: string, viewerId: string): Promise<CreatorTribeActivity | null> {
    const tribe = await this.creatorTribeMembership(creatorId, viewerId);
    if (!tribe) return null;
    const [duels, posts] = await Promise.all([
      this.pool.query<{ id: string; question: string; opens_at: Date }>(
        `select d.id, d.question, d.opens_at
         from duels d join duel_candidates dc on dc.duel_id = d.id
         where dc.creator_id = $1 and d.status = 'published' and d.opens_at > now()
         order by d.opens_at, d.id limit 3`,
        [creatorId],
      ),
      this.pool.query<{ id: string; body: string | null; created_at: Date }>(
        `select p.id, p.body, p.created_at
         from posts p
         where p.owner_id = $1 and p.status = 'published'
           and not p.moderation_hidden and p.visibility = 'public'
         order by p.published_at desc, p.id desc limit 3`,
        [creatorId],
      ),
    ]);
    return {
      memberCount: tribe.memberCount,
      isMember: tribe.isMember,
      upcomingDuels: duels.rows.map((row) => ({
        id: row.id,
        question: row.question,
        opensAt: row.opens_at,
      })),
      recentPosts: posts.rows.map((row) => ({
        id: row.id,
        body: row.body,
        createdAt: row.created_at,
      })),
    };
  }

  async trendingCreators(
    viewerId: string | null,
    excludedUserIds: string[],
  ): Promise<TrendingCreatorRecord[]> {
    const result = await this.pool.query<{
      id: string;
      pseudo: string;
      followers: number;
      avatar_media_id: string | null;
      camp_name: string | null;
      camp_color_id: string | null;
    }>(
      `select u.id, u.pseudo,
              count(*)::int as followers,
              p.avatar_media_id, p.camp_name, p.camp_color_id
       from follows f
       join users u on u.id = f.followed_id
         and u.status = 'active' and u.email_verified_at is not null
       left join profiles p on p.user_id = u.id
       where f.created_at >= now() - interval '7 days'
         and ($1::uuid is null or u.id <> $1)
         and not (u.id = any($2::uuid[]))
       group by u.id, u.pseudo, p.avatar_media_id, p.camp_name, p.camp_color_id
       order by count(*) desc, u.id
       limit 5`,
      [viewerId, excludedUserIds],
    );
    return result.rows.map((row) => ({
      id: row.id,
      name: row.pseudo,
      followers: row.followers,
      avatarMediaId: row.avatar_media_id,
      campName: row.camp_name,
      campColorId: row.camp_color_id,
    }));
  }

  async joinCreatorTribe(userId: string, creatorId: string): Promise<void> {
    await this.pool.query(
      `insert into creator_tribe_members (creator_id, user_id)
       values ($1, $2) on conflict (creator_id, user_id) do nothing`,
      [creatorId, userId],
    );
  }

  async leaveCreatorTribe(userId: string, creatorId: string): Promise<void> {
    await this.pool.query(
      "delete from creator_tribe_members where creator_id = $1 and user_id = $2",
      [creatorId, userId],
    );
  }

  async campIdentities(userIds: readonly string[]): Promise<CampIdentityRecord[]> {
    if (userIds.length === 0) return [];
    const result = await this.pool.query<{
      id: string;
      pseudo: string;
      camp_name: string | null;
      camp_color_id: string | null;
    }>(
      `select u.id, u.pseudo, p.camp_name,
              case p.camp_color_id
                when 'jade' then 'turquoise'
                when 'coral' then 'rose'
                else p.camp_color_id
              end as camp_color_id
       from users u
       left join profiles p on p.user_id = u.id
       where u.id = any($1::uuid[]) and u.status = 'active' and u.email_verified_at is not null
         and exists (select 1 from user_roles r where r.user_id = u.id and r.role = 'createur_verifie')
       order by u.id`,
      [userIds],
    );
    return result.rows.map((row) => ({
      creatorId: row.id,
      creatorName: row.pseudo,
      campName: row.camp_name,
      campColorId: row.camp_color_id,
    }));
  }

  async displayNamesInTransaction(
    tx: DatabaseTransaction,
    userIds: readonly string[],
  ): Promise<Array<{ userId: string; displayName: string }>> {
    if (userIds.length === 0) return [];
    const result = await tx.query<{ id: string; pseudo: string }>(
      `select id, pseudo from users
       where id = any($1::uuid[]) and status = 'active'`,
      [userIds],
    );
    return result.rows.map((row) => ({ userId: row.id, displayName: row.pseudo }));
  }

  async updateProfile(userId: string, update: ProfileFieldsUpdate): Promise<void> {
    await this.pool.query(
      `insert into profiles (user_id, category, presentation, camp_name, camp_color_id, avatar_media_id, cover_media_id)
       values ($1, $2, $3, $6, $7, $10, $11)
       on conflict (user_id) do update set
         category = case when $4 then $2 else profiles.category end,
         presentation = case when $5 then $3 else profiles.presentation end,
         camp_name = case when $8 then $6 else profiles.camp_name end,
         camp_color_id = case when $9 then $7 else profiles.camp_color_id end,
         avatar_media_id = case when $12 then $10 else profiles.avatar_media_id end,
         cover_media_id = case when $13 then $11 else profiles.cover_media_id end,
         updated_at = now()`,
      [
        userId,
        update.category ?? null,
        update.presentation ?? null,
        update.category !== undefined,
        update.presentation !== undefined,
        update.campName ?? null,
        update.campColorId ?? null,
        update.campName !== undefined,
        update.campColorId !== undefined,
        update.avatarMediaId ?? null,
        update.coverMediaId ?? null,
        update.avatarMediaId !== undefined,
        update.coverMediaId !== undefined,
      ],
    );
  }

  async userExists(userId: string): Promise<boolean> {
    const result = await this.pool.query("select 1 from users where id = $1 and status = 'active' and email_verified_at is not null", [
      userId,
    ]);
    return result.rowCount !== 0;
  }

  async isFollowing(followerId: string, followedId: string): Promise<boolean> {
    const result = await this.pool.query(
      "select 1 from follows where follower_id = $1 and followed_id = $2",
      [followerId, followedId],
    );
    return result.rowCount !== 0;
  }

  async followingIds(userId: string): Promise<string[]> {
    const result = await this.pool.query<{ followed_id: string }>(
      "select followed_id from follows where follower_id = $1 order by followed_id",
      [userId],
    );
    return result.rows.map((row) => row.followed_id);
  }

  async followerIds(userId: string): Promise<string[]> {
    const result = await this.pool.query<{ follower_id: string }>(
      `select f.follower_id from follows f
       join users u on u.id = f.follower_id and u.status = 'active' and u.email_verified_at is not null
       where f.followed_id = $1 order by f.follower_id`,
      [userId],
    );
    return result.rows.map((row) => row.follower_id);
  }

  async follow(followerId: string, followedId: string): Promise<boolean> {
    const result = await this.pool.query(
      "insert into follows (follower_id, followed_id) values ($1, $2) on conflict (follower_id, followed_id) do nothing",
      [followerId, followedId],
    );
    return result.rowCount !== 0;
  }

  async followInTransaction(tx: DatabaseTransaction, followerId: string, followedId: string): Promise<boolean> {
    const result = await tx.query(
      "insert into follows (follower_id, followed_id) values ($1, $2) on conflict (follower_id, followed_id) do nothing",
      [followerId, followedId],
    );
    return result.rowCount !== 0;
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

  async unfollow(followerId: string, followedId: string): Promise<void> {
    await this.pool.query("delete from follows where follower_id = $1 and followed_id = $2", [followerId, followedId]);
  }

  async connections(
    userId: string,
    viewerId: string,
    direction: "followers" | "following",
    excludedUserIds: string[],
    cursor: ProfileCursor | null,
    limit: number,
  ): Promise<ProfileConnectionsPage> {
    const isFollowers = direction === "followers";
    const relationColumn = isFollowers ? "f.followed_id" : "f.follower_id";
    const connectedUserColumn = isFollowers ? "f.follower_id" : "f.followed_id";
    const result = await this.pool.query<{
      id: string;
      pseudo: string;
      created_at: Date;
      verified: boolean;
      avatar_media_id: string | null;
      followers: number;
      is_following: boolean;
    }>(
      `select u.id, u.pseudo, f.created_at, p.avatar_media_id,
              exists (select 1 from user_roles r where r.user_id = u.id and r.role = 'createur_verifie') as verified,
              (select count(*)::int from follows ff where ff.followed_id = u.id) as followers,
              exists (select 1 from follows vf where vf.follower_id = $6 and vf.followed_id = u.id) as is_following
       from follows f
       join users u on u.id = ${connectedUserColumn}
       left join profiles p on p.user_id = u.id
       where ${relationColumn} = $1 and u.status = 'active' and u.email_verified_at is not null
         and not (u.id = any($4::uuid[]))
         and ($2::timestamptz is null or (f.created_at, u.id) < ($2::timestamptz, $3::uuid))
       order by f.created_at desc, u.id desc
       limit $5`,
      [userId, cursor?.createdAt ?? null, cursor?.userId ?? null, excludedUserIds, limit + 1, viewerId],
    );
    const hasMore = result.rows.length > limit;
    const rows = hasMore ? result.rows.slice(0, limit) : result.rows;
    const last = rows.at(-1);
    return {
      items: rows.map((row) => ({
        id: row.id,
        name: row.pseudo,
        verified: row.verified,
        avatarUrl: null,
        avatarMediaId: row.avatar_media_id,
        createdAt: row.created_at,
        followers: row.followers,
        isFollowing: row.is_following,
      })),
      nextCursor: hasMore && last ? { createdAt: last.created_at, userId: last.id } : null,
    };
  }
}

interface CommunityRow {
  creator_id: string;
  creator_name: string;
  name: string;
  member_count: number;
  is_member: boolean;
  avatar_media_id: string | null;
  camp_name: string | null;
  camp_color_id: string | null;
}

const COMMUNITY_SELECT = `select t.creator_id, u.pseudo as creator_name, t.name,
       (select count(*)::int from creator_tribe_members cm where cm.creator_id = t.creator_id) as member_count,
       exists (
         select 1 from creator_tribe_members cm
         where cm.creator_id = t.creator_id and cm.user_id = $1
       ) as is_member,
       p.avatar_media_id, p.camp_name, p.camp_color_id
       from creator_tribes t
       join users u on u.id = t.creator_id
         and u.status = 'active' and u.email_verified_at is not null
       join user_roles r on r.user_id = u.id and r.role = 'createur_verifie'
       left join profiles p on p.user_id = u.id`;

function toCommunity(row: CommunityRow): CreatorCommunity {
  return {
    creatorId: row.creator_id,
    creatorName: row.creator_name,
    name: row.name,
    memberCount: row.member_count,
    isMember: row.is_member,
    avatarMediaId: row.avatar_media_id,
    campName: row.camp_name,
    campColorId: row.camp_color_id,
  };
}
