import { Inject, Injectable } from "@nestjs/common";
import type { Pool } from "pg";
import { DB_POOL } from "../db/database.ts";
import type { SearchCursor, SearchRecord, SearchType } from "./search.ts";

@Injectable()
export class SearchRepository {
  private readonly pool: Pool;

  constructor(@Inject(DB_POOL) pool: Pool) {
    this.pool = pool;
  }

  async search(
    query: string,
    type: SearchType,
    viewerId: string | null,
    followingIds: string[],
    blockedIds: string[],
    cursor: SearchCursor | null,
    limit: number,
  ): Promise<SearchRecord[]> {
    const result = await this.pool.query<SearchRecord>(
      `with matches as (
         select u.id, 'creators'::text as type, u.pseudo as title, null::text as body,
                u.created_at as created_at, u.id as owner_id,
                (select p.avatar_media_id from profiles p where p.user_id = u.id) as avatar_media_id,
                '{}'::uuid[] as media_ids,
                exists(select 1 from user_roles r where r.user_id = u.id and r.role = 'createur_verifie') as verified,
                (select p.category from profiles p where p.user_id = u.id) as category,
                (select count(*)::int from follows f where f.followed_id = u.id) as follower_count,
                0::int as member_count,
                u.id = any($3::uuid[]) as is_following,
                false as is_member
         from users u
         where ($2::text in ('all', 'creators'))
           and u.status = 'active' and u.email_verified_at is not null
           and position($1 in translate(lower(u.pseudo),
             'àáâäãåçèéêëìíîïñòóôöõùúûüýÿ',
             'aaaaaaceeeeiiiinooooouuuuyy')) > 0
           and not (u.id = any($5::uuid[]))
           and not exists (
             select 1 from blocks b
             where (b.blocker_id = $4::uuid and b.blocked_id = u.id)
                or (b.blocker_id = u.id and b.blocked_id = $4::uuid)
           )
         union all
         select p.id, 'posts'::text, u.pseudo, p.body, p.created_at, p.owner_id,
                pr.avatar_media_id,
                coalesce(array_agg(pm.media_id order by pm.position)
                  filter (where pm.media_id is not null), '{}') as media_ids,
                false as verified, null::text as category, 0::int as follower_count,
                0::int as member_count, false as is_following, false as is_member
         from posts p
         join users u on u.id = p.owner_id and u.status = 'active' and u.email_verified_at is not null
         left join profiles pr on pr.user_id = p.owner_id
         left join post_media pm on pm.post_id = p.id
         where ($2::text in ('all', 'posts'))
           and p.status = 'published' and not p.moderation_hidden
           and (p.visibility = 'public' or (p.visibility = 'followers' and p.owner_id = any($3::uuid[])))
           and position($1 in translate(lower(coalesce(p.body, '')),
             'àáâäãåçèéêëìíîïñòóôöõùúûüýÿ',
             'aaaaaaceeeeiiiinooooouuuuyy')) > 0
           and not (p.owner_id = any($5::uuid[]))
           and not exists (
             select 1 from blocks b
             where (b.blocker_id = $4::uuid and b.blocked_id = p.owner_id)
                or (b.blocker_id = p.owner_id and b.blocked_id = $4::uuid)
           )
         group by p.id, u.pseudo, pr.avatar_media_id
         union all
         select t.creator_id, 'communities'::text, t.name, null::text, t.created_at,
                t.creator_id, pr.avatar_media_id, '{}'::uuid[],
                false as verified, null::text as category, 0::int as follower_count,
                (select count(*)::int from creator_tribe_members m where m.creator_id = t.creator_id) as member_count,
                false as is_following,
                exists(select 1 from creator_tribe_members m where m.creator_id = t.creator_id and m.user_id = $4::uuid) as is_member
         from creator_tribes t
         join users u on u.id = t.creator_id and u.status = 'active' and u.email_verified_at is not null
         left join profiles pr on pr.user_id = t.creator_id
         where ($2::text in ('all', 'communities'))
           and position($1 in translate(lower(t.name),
             'àáâäãåçèéêëìíîïñòóôöõùúûüýÿ',
             'aaaaaaceeeeiiiinooooouuuuyy')) > 0
           and not (t.creator_id = any($5::uuid[]))
           and not exists (
             select 1 from blocks b
             where (b.blocker_id = $4::uuid and b.blocked_id = t.creator_id)
                or (b.blocker_id = t.creator_id and b.blocked_id = $4::uuid)
           )
       )
       select id, type, title, body, created_at as "createdAt", owner_id as "ownerId",
              avatar_media_id as "avatarMediaId", media_ids as "mediaIds",
              verified, category, follower_count as "followerCount",
              member_count as "memberCount", is_following as "isFollowing",
              is_member as "isMember"
       from matches
       where ($6::timestamptz is null or created_at < $6
          or (created_at = $6 and (id < $7::uuid or (id = $7::uuid and type > $8))))
       order by created_at desc, id desc, type asc
       limit $9`,
      [
        query,
        type,
        followingIds,
        viewerId,
        blockedIds,
        cursor?.createdAt ?? null,
        cursor?.id ?? null,
        cursor?.type ?? "",
        limit + 1,
      ],
    );
    return result.rows.map((row) => ({
      ...row,
      createdAt: new Date(row.createdAt),
      mediaIds: row.mediaIds ?? [],
    }));
  }
}
