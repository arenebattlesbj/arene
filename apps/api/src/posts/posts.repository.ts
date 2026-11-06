import { ConflictException, Inject, Injectable, NotFoundException } from "@nestjs/common";
import type { Pool } from "pg";
import { DB_POOL, type DatabaseTransaction } from "../db/database.ts";
import type { ContentCursor, PostKind, PostVisibility } from "./posts.ts";
import type { ReportTargetType } from "../moderation/moderation.ts";

export interface PostRecord {
  id: string;
  ownerId: string;
  ownerName: string;
  ownerAvatarUrl: string | null;
  ownerAvatarMediaId: string | null;
  ownerFollowed: boolean;
  ownerVerified: boolean;
  isMine: boolean;
  body: string | null;
  kind: PostKind;
  visibility: PostVisibility;
  status: string;
  createdAt: Date;
  mediaIds: string[];
  likeCount: number;
  commentCount: number;
  feedRank?: number;
  rankingScore?: number;
  liked: boolean;
  saved: boolean;
}

export interface CommentRecord {
  id: string;
  postId: string;
  userId: string;
  authorName: string;
  isMine: boolean;
  avatarUrl: string | null;
  avatarMediaId: string | null;
  replyCount: number;
  likeCount: number;
  likedByMe: boolean;
  likedByPostAuthor: boolean;
  pinned: boolean;
  body: string;
  status: string;
  createdAt: Date;
  parentId: string | null;
}

export interface StoryRecord {
  id: string;
  ownerId: string;
  ownerName: string;
  ownerAvatarUrl: string | null;
  ownerAvatarMediaId: string | null;
  isMine: boolean;
  visibility: PostVisibility;
  status: string;
  createdAt: Date;
  expiresAt: Date;
  mediaIds: string[];
  viewed: boolean;
}

@Injectable()
export class PostsRepository {
  private readonly pool: Pool;

  constructor(@Inject(DB_POOL) pool: Pool) {
    this.pool = pool;
  }

  async createPost(input: {
    ownerId: string;
    key: string;
    body: string | null;
    kind: PostKind;
    visibility: PostVisibility;
    mediaIds: string[];
    status: "published" | "pending_moderation";
  }): Promise<PostRecord> {
    const client = await this.pool.connect();
    try {
      await client.query("begin");
      const inserted = await client.query<{ id: string }>(
        `insert into posts (owner_id, idempotency_key, body, visibility, kind, status, published_at)
         values ($1, $2, $3, $4, $5, $6, case when $6 = 'published' then now() else null end)
         on conflict (owner_id, idempotency_key) do nothing
         returning id`,
        [input.ownerId, input.key, input.body, input.visibility, input.kind, input.status],
      );
      let id = inserted.rows[0]?.id;
      if (!id) {
        const existing = await client.query<{ id: string; body: string | null; visibility: PostVisibility; kind: PostKind }>(
          "select id, body, visibility, kind from posts where owner_id = $1 and idempotency_key = $2 for update",
          [input.ownerId, input.key],
        );
        const row = existing.rows[0];
        if (!row || row.body !== input.body || row.visibility !== input.visibility || row.kind !== input.kind) {
          throw new ConflictException("Cette clé a déjà servi avec un contenu différent.");
        }
        id = row.id;
        const linked = await client.query<{ media_id: string }>(
          "select media_id from post_media where post_id = $1 order by position",
          [id],
        );
        if (linked.rows.map((row) => row.media_id).join(",") !== input.mediaIds.join(",")) {
          throw new ConflictException("Cette clé a déjà servi avec d’autres médias.");
        }
      } else {
        for (const [position, mediaId] of input.mediaIds.entries()) {
          await client.query(
            "insert into post_media (post_id, media_id, position) values ($1, $2, $3)",
            [id, mediaId, position],
          );
        }
      }
      await client.query("commit");
      const post = await this.post(id, input.ownerId);
      if (!post) throw new NotFoundException("Cette publication est introuvable.");
      return post;
    } catch (error) {
      await client.query("rollback");
      throw error;
    } finally {
      client.release();
    }
  }

  async feed(
    viewerId: string | null,
    followingIds: string[],
    ownerId: string | null,
    excludedOwnerIds: string[],
    cursor: ContentCursor | null,
    limit: number,
    followedOnly = false,
    trending = false,
    forYou = false,
    snapshotAt?: Date,
  ): Promise<PostRecord[]> {
    const result = await this.pool.query<PostRow>(
      `with unseen as (
         select p2.id,
                row_number() over (order by p2.created_at desc, p2.id desc) as novelty_rank
         from posts p2
         where $9::boolean and $1::uuid is not null
           and p2.status = 'published' and not p2.moderation_hidden
           and (p2.visibility = 'public' or (p2.visibility = 'followers' and p2.owner_id = any($4::uuid[])))
           and ($5::uuid is null or p2.owner_id = $5)
           and p2.owner_id != $1
           and not (p2.owner_id = any($6::uuid[]))
           and (not $7::boolean or p2.owner_id = any($4::uuid[]))
           and not exists (
             select 1 from feed_post_views v
             where v.user_id = $1 and v.post_id = p2.id and v.viewed_at <= $10::timestamptz
           )
       )
       ${POST_SELECT.replace(
         "select p.id,",
         `select case when $9::boolean then
                   case
                     when unseen.novelty_rank <= 3 then 0
                     when unseen.novelty_rank is not null or p.owner_id = any($4::uuid[]) then 1
                     else 2
                   end
                 end as feed_rank,
                 case when $9::boolean then
                   (select count(*)::int from post_likes l where l.post_id = p.id) +
                     2 * (select count(*)::int from post_comments c
                          where c.post_id = p.id and c.status = 'published' and not c.moderation_hidden)
                 end as feed_score,
                 p.id,`,
       )}
       left join unseen on unseen.id = p.id
       where p.status = 'published' and not p.moderation_hidden
         and (p.visibility = 'public' or (p.visibility = 'followers' and p.owner_id = any($4::uuid[])))
         and ($5::uuid is null or p.owner_id = $5)
         and not (p.owner_id = any($6::uuid[]))
         and (not $7::boolean or p.owner_id = any($4::uuid[]))
         and (not $8::boolean or p.created_at >= now() - interval '48 hours')
         and (
           ($9::boolean and (
             case
               when unseen.novelty_rank <= 3 then 0
               when unseen.novelty_rank is not null or p.owner_id = any($4::uuid[]) then 1
               else 2
             end > coalesce($12::integer, -1)
             or (
               case
                 when unseen.novelty_rank <= 3 then 0
                 when unseen.novelty_rank is not null or p.owner_id = any($4::uuid[]) then 1
                 else 2
               end = coalesce($12::integer, -1)
               and (
                 (select count(*)::int from post_likes l where l.post_id = p.id) +
                 2 * (select count(*)::int from post_comments c
                      where c.post_id = p.id and c.status = 'published' and not c.moderation_hidden)
               ) < coalesce($13::integer, 2147483647)
             )
             or (
               case
                 when unseen.novelty_rank <= 3 then 0
                 when unseen.novelty_rank is not null or p.owner_id = any($4::uuid[]) then 1
                 else 2
               end = coalesce($12::integer, -1)
               and (
                 (select count(*)::int from post_likes l where l.post_id = p.id) +
                 2 * (select count(*)::int from post_comments c
                      where c.post_id = p.id and c.status = 'published' and not c.moderation_hidden)
               ) = coalesce($13::integer, 2147483647)
               and ($2::timestamptz is null or (p.created_at, p.id) < ($2::timestamptz, $3::uuid))
             )
           )) or (
             not $9::boolean and
             ($2::timestamptz is null or (p.created_at, p.id) < ($2::timestamptz, $3::uuid))
           )
         )
       group by p.id, unseen.novelty_rank
       order by ${forYou ? "feed_rank asc, feed_score desc," : ""}
                ${!forYou && trending ? `(select count(*)::int from post_likes l where l.post_id = p.id) +
                  2 * (select count(*)::int from post_comments c
                       where c.post_id = p.id and c.status = 'published' and not c.moderation_hidden) desc,` : ""}
                p.created_at desc, p.id desc
       limit $11`,
      [
        viewerId,
        cursor?.createdAt ?? null,
        cursor?.id ?? null,
        followingIds,
        ownerId,
        excludedOwnerIds,
        followedOnly,
        trending,
        forYou,
        snapshotAt ?? null,
        limit + 1,
        cursor?.feedRank ?? null,
        cursor?.feedScore ?? null,
      ],
    );
    return result.rows.map(toPost);
  }

  async trendingHashtags(
    followingIds: string[],
    excludedOwnerIds: string[],
  ): Promise<Array<{ tag: string; uses: number }>> {
    const result = await this.pool.query<{ tag: string; uses: number }>(
      `select lower(hashtag_match.captures[1]) as tag, count(*)::int as uses
       from posts p
       cross join lateral regexp_matches(coalesce(p.body, ''), '#([[:alnum:]_]{2,30})', 'g') as hashtag_match(captures)
       where p.status = 'published' and not p.moderation_hidden
         and p.created_at >= now() - interval '48 hours'
         and (p.visibility = 'public' or p.owner_id = any($1::uuid[]))
         and not (p.owner_id = any($2::uuid[]))
       group by lower(hashtag_match.captures[1])
       order by count(*) desc, lower(hashtag_match.captures[1]) asc
       limit 8`,
      [followingIds, excludedOwnerIds],
    );
    return result.rows;
  }

  async countNewPosts(
    viewerId: string,
    followingIds: string[],
    excludedOwnerIds: string[],
    after: Date,
  ): Promise<number> {
    const result = await this.pool.query<{ count: number }>(
      `select least(count(*), 99)::int as count
       from posts p
       where p.status = 'published'
         and not p.moderation_hidden
         and p.owner_id != $1
         and p.created_at > $2
         and (p.visibility = 'public' or
              (p.visibility = 'followers' and p.owner_id = any($3::uuid[])))
         and not (p.owner_id = any($4::uuid[]))`,
      [viewerId, after, followingIds, excludedOwnerIds],
    );
    return result.rows[0]?.count ?? 0;
  }

  async recordFeedViews(
    viewerId: string,
    postIds: string[],
    followingIds: string[],
    excludedOwnerIds: string[],
  ): Promise<void> {
    if (postIds.length === 0) return;
    await this.pool.query(
      `insert into feed_post_views (user_id, post_id)
       select $1, p.id
       from posts p
       where p.id = any($2::uuid[])
         and p.status = 'published' and not p.moderation_hidden
         and (p.visibility = 'public' or (p.visibility = 'followers' and p.owner_id = any($3::uuid[])))
         and not (p.owner_id = any($4::uuid[]))
         on conflict (user_id, post_id) do nothing`,
      [viewerId, postIds, followingIds, excludedOwnerIds],
    );
  }

  async post(id: string, viewerId: string): Promise<PostRecord | null> {
    const result = await this.pool.query<PostRow>(
      `${POST_SELECT} where p.id = $2 and not p.moderation_hidden group by p.id`,
      [viewerId, id],
    );
    return result.rows[0] ? toPost(result.rows[0]) : null;
  }

  async moderationPosts(cursor: ContentCursor | null, limit: number): Promise<PostRecord[]> {
    const result = await this.pool.query<PostRow>(
      `${POST_SELECT}
       where p.status = 'pending_moderation'
         and ($2::timestamptz is null or (p.created_at, p.id) > ($2::timestamptz, $3::uuid))
       group by p.id
       order by p.created_at, p.id limit $4`,
      ["00000000-0000-0000-0000-000000000000", cursor?.createdAt ?? null, cursor?.id ?? null, limit + 1],
    );
    return result.rows.map(toPost);
  }

  async moderatePost(id: string, approved: boolean, reason: string | null, moderatorId: string): Promise<void> {
    const result = await this.pool.query(
      `update posts set status = $2, moderation_reason = $3, moderator_id = $4,
              published_at = case when $2 = 'published' then now() else null end, updated_at = now()
       where id = $1 and status = 'pending_moderation'`,
      [id, approved ? "published" : "rejected", reason, moderatorId],
    );
    if (result.rowCount === 0) throw new ConflictException("Cette publication n’attend pas une décision.");
  }

  async withdrawPost(ownerId: string, id: string): Promise<void> {
    const result = await this.pool.query(
      `update posts set status = 'withdrawn', updated_at = now()
       where id = $1 and owner_id = $2 and status in ('pending_moderation', 'published', 'withdrawn')`,
      [id, ownerId],
    );
    if (result.rowCount === 0) throw new NotFoundException("Cette publication est introuvable.");
  }

  async like(postId: string, userId: string): Promise<void> {
    await this.pool.query(
      `insert into post_likes (post_id, user_id)
       select p.id, $2 from posts p where p.id = $1 and p.status = 'published'
       on conflict (post_id, user_id) do nothing`,
      [postId, userId],
    );
  }

  async unlike(postId: string, userId: string): Promise<void> {
    await this.pool.query("delete from post_likes where post_id = $1 and user_id = $2", [postId, userId]);
  }

  async save(postId: string, userId: string): Promise<void> {
    const result = await this.pool.query(
      `insert into post_saves (post_id, user_id)
       select p.id, $2 from posts p where p.id = $1 and p.status = 'published'
       on conflict (post_id, user_id) do nothing`,
      [postId, userId],
    );
    if (result.rowCount === 0 && !(await this.postExists(postId))) {
      throw new NotFoundException("Cette publication est introuvable.");
    }
  }

  async unsave(postId: string, userId: string): Promise<void> {
    await this.pool.query("delete from post_saves where post_id = $1 and user_id = $2", [postId, userId]);
  }

  async saved(
    viewerId: string,
    followingIds: string[],
    excludedOwnerIds: string[],
    cursor: ContentCursor | null,
    limit: number,
  ): Promise<PostRecord[]> {
    const result = await this.pool.query<PostRow>(
      `${POST_SELECT}
       join post_saves s on s.post_id = p.id and s.user_id = $1
       where p.status = 'published' and not p.moderation_hidden
         and (p.visibility = 'public' or p.owner_id = $1 or p.owner_id = any($4::uuid[]))
         and ($2::timestamptz is null or (s.created_at, p.id) < ($2::timestamptz, $3::uuid))
         and not (p.owner_id = any($5::uuid[]))
       group by p.id, s.created_at
       order by s.created_at desc, p.id desc limit $6`,
      [viewerId, cursor?.createdAt ?? null, cursor?.id ?? null, followingIds, excludedOwnerIds, limit + 1],
    );
    return result.rows.map(toPost);
  }

  async createComment(input: {
    postId: string;
    userId: string;
    key: string;
    body: string;
    status: "published" | "pending_moderation";
    parentId: string | null;
  }): Promise<CommentRecord> {
    const result = await this.pool.query<{ id: string }>(
      `insert into post_comments (post_id, user_id, idempotency_key, body, status, parent_id, published_at)
       select p.id, $2, $3, $4, $5, $6,
              case when $5 = 'published' then now() else null end
       from posts p
       where p.id = $1 and p.status = 'published' and not p.moderation_hidden
       on conflict (user_id, idempotency_key) do nothing
       returning id`,
      [input.postId, input.userId, input.key, input.body, input.status, input.parentId],
    );
    let id = result.rows[0]?.id;
    if (!id) {
      const existing = await this.pool.query<{ id: string; post_id: string; body: string }>(
        "select id, post_id, body from post_comments where user_id = $1 and idempotency_key = $2",
        [input.userId, input.key],
      );
      const row = existing.rows[0];
      if (!row || row.post_id !== input.postId || row.body !== input.body) {
        throw new ConflictException("Cette clé a déjà servi avec un commentaire différent.");
      }
      id = row.id;
    }
    const comment = await this.commentForViewer(id, input.userId);
    if (!comment) throw new NotFoundException("Ce commentaire est introuvable.");
    return comment;
  }

  async comments(
    postId: string,
    viewerId: string,
    excludedUserIds: string[],
    cursor: ContentCursor | null,
    limit: number,
  ): Promise<CommentRecord[]> {
    const result = await this.pool.query<CommentRow>(
      `select c.id, c.post_id, c.user_id, u.pseudo as author_name, c.user_id = $2 as is_mine,
              null::text as avatar_url,
              (select pr.avatar_media_id from profiles pr where pr.user_id = c.user_id) as avatar_media_id,
              (select count(*)::int from post_comments r where coalesce(r.parent_id, r.id) = c.id and r.parent_id is not null and r.status = 'published' and not r.moderation_hidden) as reply_count,
              (select count(*)::int from post_comment_likes cl where cl.comment_id = c.id) as like_count,
              exists(select 1 from post_comment_likes ml where ml.comment_id = c.id and ml.user_id = $2) as liked_by_me,
              exists(select 1 from post_comment_likes al join posts p on p.id = c.post_id where al.comment_id = c.id and p.owner_id = al.user_id) as liked_by_post_author,
              c.pinned_at is not null as pinned,
              c.body, c.status, c.created_at, c.parent_id
       from post_comments c join users u on u.id = c.user_id
       where c.post_id = $1 and c.parent_id is null
         and (c.status = 'published' or (c.status = 'pending_moderation' and c.user_id = $2))
         and not c.moderation_hidden
         and not (c.user_id = any($3::uuid[]))
         and ($4::timestamptz is null or (c.created_at, c.id) > ($4::timestamptz, $5::uuid))
       order by c.pinned_at desc nulls last, c.created_at, c.id limit $6`,
      [postId, viewerId, excludedUserIds, cursor?.createdAt ?? null, cursor?.id ?? null, limit + 1],
    );
    return result.rows.map(toComment);
  }

  async moderationComments(cursor: ContentCursor | null, limit: number): Promise<CommentRecord[]> {
    const result = await this.pool.query<CommentRow>(
      `select c.id, c.post_id, c.user_id, u.pseudo as author_name, false as is_mine,
              null::text as avatar_url, null::uuid as avatar_media_id,
              0::int as reply_count, 0::int as like_count,
              false as liked_by_me, false as liked_by_post_author, false as pinned,
              c.body, c.status, c.created_at, c.parent_id
       from post_comments c join users u on u.id = c.user_id
       where c.status = 'pending_moderation'
         and ($1::timestamptz is null or (c.created_at, c.id) > ($1::timestamptz, $2::uuid))
       order by c.created_at, c.id limit $3`,
      [cursor?.createdAt ?? null, cursor?.id ?? null, limit + 1],
    );
    return result.rows.map(toComment);
  }

  async moderateComment(id: string, approved: boolean, reason: string | null, moderatorId: string): Promise<void> {
    const result = await this.pool.query(
      `update post_comments set status = $2, moderation_reason = $3, moderator_id = $4,
              published_at = case when $2 = 'published' then now() else null end, updated_at = now()
       where id = $1 and status = 'pending_moderation'`,
      [id, approved ? "published" : "rejected", reason, moderatorId],
    );
    if (result.rowCount === 0) throw new ConflictException("Ce commentaire n’attend pas une décision.");
  }

  async moderateCommentInTransaction(
    tx: DatabaseTransaction,
    id: string,
    approved: boolean,
    reason: string | null,
    moderatorId: string,
  ): Promise<{ postId: string; ownerId: string; userId: string }> {
    const context = await tx.query<{ post_id: string; owner_id: string; user_id: string }>(
      `select c.post_id, p.owner_id, c.user_id
       from post_comments c join posts p on p.id = c.post_id
       where c.id = $1 and c.status = 'pending_moderation'
       for update of c`,
      [id],
    );
    const row = context.rows[0];
    if (!row) throw new ConflictException("Ce commentaire n’attend pas une décision.");
    const result = await tx.query(
      `update post_comments set status = $2, moderation_reason = $3, moderator_id = $4,
              published_at = case when $2 = 'published' then now() else null end, updated_at = now()
       where id = $1 and status = 'pending_moderation'`,
      [id, approved ? "published" : "rejected", reason, moderatorId],
    );
    if (result.rowCount !== 1) throw new ConflictException("Une autre décision de modération vient d’être enregistrée.");
    return { postId: row.post_id, ownerId: row.owner_id, userId: row.user_id };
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

  async withdrawComment(userId: string, id: string): Promise<void> {
    const comment = await this.pool.query<{ user_id: string; owner_id: string; status: string }>(
      `select c.user_id, p.owner_id, c.status
       from post_comments c join posts p on p.id = c.post_id
       where c.id = $1`,
      [id],
    );
    const row = comment.rows[0];
    if (!row || !["pending_moderation", "published"].includes(row.status)) {
      throw new NotFoundException("Ce commentaire est introuvable.");
    }
    if (row.user_id !== userId && row.owner_id !== userId) {
      throw new NotFoundException("Ce commentaire est introuvable.");
    }
    await this.pool.query(
      "update post_comments set status = 'withdrawn', updated_at = now() where id = $1",
      [id],
    );
  }

  async resolveCommentParent(postId: string, parentId: string): Promise<{ originId: string; authorName: string; authorId: string } | null> {
    const result = await this.pool.query<{ origin_id: string; author_name: string; author_id: string }>(
      `select coalesce(c.parent_id, c.id) as origin_id, u.pseudo as author_name, u.id as author_id
       from post_comments c join users u on u.id = c.user_id
       where c.id = $1 and c.post_id = $2 and c.status in ('published', 'pending_moderation')
         and not c.moderation_hidden`,
      [parentId, postId],
    );
    const row = result.rows[0];
    return row ? { originId: row.origin_id, authorName: row.author_name, authorId: row.author_id } : null;
  }

  async commentReplies(postId: string, viewerId: string, parentId: string, excludedUserIds: string[], cursor: ContentCursor | null, limit: number): Promise<CommentRecord[]> {
    const result = await this.pool.query<CommentRow>(
      `select c.id, c.post_id, c.user_id, u.pseudo as author_name, c.user_id = $2 as is_mine,
              null::text as avatar_url,
              (select pr.avatar_media_id from profiles pr where pr.user_id = c.user_id) as avatar_media_id,
              0::int as reply_count, count(cl.user_id)::int as like_count,
              exists(select 1 from post_comment_likes ml where ml.comment_id = c.id and ml.user_id = $2) as liked_by_me,
              exists(select 1 from post_comment_likes al join posts p on p.id = c.post_id
                     where al.comment_id = c.id and p.owner_id = al.user_id) as liked_by_post_author,
              c.pinned_at is not null as pinned, c.body, c.status, c.created_at, c.parent_id
       from post_comments c join users u on u.id = c.user_id
       left join post_comment_likes cl on cl.comment_id = c.id
       where c.post_id = $1 and coalesce(c.parent_id, c.id) = $3
         and c.parent_id is not null and c.status = 'published' and not c.moderation_hidden
         and not (c.user_id = any($4::uuid[]))
         and ($5::timestamptz is null or (c.created_at, c.id) > ($5::timestamptz, $6::uuid))
       group by c.id, u.pseudo
       order by c.created_at, c.id limit $7`,
      [postId, viewerId, parentId, excludedUserIds, cursor?.createdAt ?? null, cursor?.id ?? null, limit + 1],
    );
    return result.rows.map(toComment);
  }

  async likeComment(commentId: string, userId: string, liked: boolean): Promise<{ commentId: string; liked: boolean; likeCount: number }> {
    if (liked) {
      await this.pool.query(
        `insert into post_comment_likes (comment_id, user_id)
         select c.id, $2 from post_comments c where c.id = $1 and c.status = 'published' and not c.moderation_hidden
         on conflict (comment_id, user_id) do nothing`,
        [commentId, userId],
      );
    } else {
      await this.pool.query("delete from post_comment_likes where comment_id = $1 and user_id = $2", [commentId, userId]);
    }
    const result = await this.pool.query<{ count: number; liked: boolean }>(
      `select count(*)::int as count, exists(select 1 from post_comment_likes where comment_id = $1 and user_id = $2) as liked
       from post_comment_likes where comment_id = $1`,
      [commentId, userId],
    );
    const row = result.rows[0];
    return { commentId, liked: row?.liked ?? false, likeCount: row?.count ?? 0 };
  }

  async commentContext(commentId: string): Promise<{ authorId: string; postId: string } | null> {
    const result = await this.pool.query<{ author_id: string; post_id: string }>(
      "select user_id as author_id, post_id from post_comments where id = $1 and status = 'published' and not moderation_hidden",
      [commentId],
    );
    const row = result.rows[0];
    return row ? { authorId: row.author_id, postId: row.post_id } : null;
  }

  async pinComment(userId: string, commentId: string, pinned: boolean): Promise<{ commentId: string; pinned: boolean }> {
    const context = await this.pool.query<{ owner_id: string }>(
      `select p.owner_id from post_comments c join posts p on p.id = c.post_id where c.id = $1`,
      [commentId],
    );
    if (!context.rows[0] || context.rows[0].owner_id !== userId) throw new NotFoundException("Ce commentaire est introuvable.");
    if (pinned) {
      await this.pool.query("update post_comments c set pinned_at = null from posts p where c.post_id = p.id and p.owner_id = $1 and c.pinned_at is not null", [userId]);
      await this.pool.query("update post_comments set pinned_at = now() where id = $1 and status = 'published' and not moderation_hidden", [commentId]);
    } else {
      await this.pool.query("update post_comments set pinned_at = null where id = $1", [commentId]);
    }
    return { commentId, pinned };
  }

  async createStory(input: { ownerId: string; key: string; visibility: PostVisibility; mediaIds: string[] }): Promise<StoryRecord> {
    const client = await this.pool.connect();
    let id: string;
    try {
      await client.query("begin");
      const inserted = await client.query<{ id: string }>(
        `insert into stories (owner_id, idempotency_key, visibility, status, expires_at, published_at)
         values ($1, $2, $3, 'published', now() + interval '24 hours', now())
         on conflict (owner_id, idempotency_key) do nothing returning id`,
        [input.ownerId, input.key, input.visibility],
      );
      id = inserted.rows[0]?.id ?? "";
      if (!id) {
        const existing = await client.query<{ id: string; visibility: PostVisibility }>(
          "select id, visibility from stories where owner_id = $1 and idempotency_key = $2 for update",
          [input.ownerId, input.key],
        );
        const row = existing.rows[0];
        const linked = row
          ? await client.query<{ media_id: string }>("select media_id from story_media where story_id = $1 order by position", [row.id])
          : null;
        if (!row || row.visibility !== input.visibility || linked?.rows.map((entry) => entry.media_id).join(",") !== input.mediaIds.join(",")) {
          throw new ConflictException("Cette clé a déjà servi avec une story différente.");
        }
        id = row.id;
      } else {
        for (const [position, mediaId] of input.mediaIds.entries()) {
          await client.query("insert into story_media (story_id, media_id, position) values ($1, $2, $3)", [id, mediaId, position]);
        }
      }
      await client.query("commit");
    } catch (error) {
      await client.query("rollback");
      throw error;
    } finally {
      client.release();
    }
    const story = await this.story(id, input.ownerId);
    if (!story) throw new NotFoundException("Cette story est introuvable.");
    return story;
  }

  async story(id: string, viewerId: string): Promise<StoryRecord | null> {
    const result = await this.pool.query<StoryRow>(
      `${STORY_SELECT}       where s.id = $2 and s.expires_at > now() and not s.moderation_hidden
      group by s.id`,
      [viewerId, id],
    );
    return result.rows[0] ? toStory(result.rows[0]) : null;
  }

  async stories(
    viewerId: string,
    followingIds: string[],
    excludedOwnerIds: string[],
    cursor: ContentCursor | null,
    limit: number,
    followingOnly = false,
  ): Promise<StoryRecord[]> {
    const result = await this.pool.query<StoryRow>(
      `${STORY_SELECT}
       where s.status = 'published' and s.expires_at > now() and not s.moderation_hidden
         and (s.owner_id = $4 or s.visibility = 'public' or (s.visibility = 'followers' and s.owner_id = any($5::uuid[])))
         and (not $8::boolean or s.owner_id = any($5::uuid[]))
         and not (s.owner_id = any($6::uuid[]))
         and ($2::timestamptz is null or (s.created_at, s.id) > ($2::timestamptz, $3::uuid))
       group by s.id
       order by s.created_at, s.id limit $7`,
      [viewerId, cursor?.createdAt ?? null, cursor?.id ?? null, viewerId, followingIds, excludedOwnerIds, limit + 1, followingOnly],
    );
    return result.rows.map(toStory);
  }

  async moderationStories(cursor: ContentCursor | null, limit: number): Promise<StoryRecord[]> {
    const result = await this.pool.query<StoryRow>(
      `${STORY_SELECT}
       where s.status = 'pending_moderation'
         and ($2::timestamptz is null or (s.created_at, s.id) > ($2::timestamptz, $3::uuid))
       group by s.id
       order by s.created_at, s.id limit $4`,
      ["00000000-0000-0000-0000-000000000000", cursor?.createdAt ?? null, cursor?.id ?? null, limit + 1],
    );
    return result.rows.map(toStory);
  }

  async moderateStory(id: string, approved: boolean, reason: string | null, moderatorId: string): Promise<void> {
    const result = await this.pool.query(
      `update stories set status = $2, moderation_reason = $3, moderator_id = $4,
              published_at = case when $2 = 'published' then now() else null end
       where id = $1 and status = 'pending_moderation'`,
      [id, approved ? "published" : "rejected", reason, moderatorId],
    );
    if (result.rowCount === 0) throw new ConflictException("Cette story n’attend pas une décision.");
  }

  async withdrawStory(ownerId: string, id: string): Promise<void> {
    const result = await this.pool.query(
      `update stories set status = 'withdrawn'
       where id = $1 and owner_id = $2 and status in ('pending_moderation', 'published', 'withdrawn')`,
      [id, ownerId],
    );
    if (result.rowCount === 0) throw new NotFoundException("Cette story est introuvable.");
  }

  async viewStory(id: string, viewerId: string): Promise<void> {
    await this.pool.query(
      `insert into story_views (story_id, viewer_id)
       select s.id, $2 from stories s
       where s.id = $1 and s.status = 'published' and s.expires_at > now() and not s.moderation_hidden
       on conflict (story_id, viewer_id) do nothing`,
      [id, viewerId],
    );
  }

  async reactToStory(id: string, viewerId: string, reaction: string): Promise<void> {
    const result = await this.pool.query(
      `insert into story_reactions (story_id, viewer_id, reaction)
       select s.id, $2, $3 from stories s where s.id = $1 and s.status = 'published' and s.expires_at > now()
       on conflict (story_id, viewer_id) do update set reaction = excluded.reaction`,
      [id, viewerId, reaction],
    );
    if (result.rowCount === 0) throw new NotFoundException("Cette story est introuvable ou expirée.");
  }

  async moderationPost(id: string): Promise<PostRecord | null> {
    const result = await this.pool.query<PostRow>(`${POST_SELECT} where p.id = $2 and p.status = 'pending_moderation' group by p.id`, [
      "00000000-0000-0000-0000-000000000000",
      id,
    ]);
    return result.rows[0] ? toPost(result.rows[0]) : null;
  }

  async moderationStory(id: string): Promise<StoryRecord | null> {
    const result = await this.pool.query<StoryRow>(
      `${STORY_SELECT} where s.id = $2 and s.status = 'pending_moderation' group by s.id`,
      ["00000000-0000-0000-0000-000000000000", id],
    );
    return result.rows[0] ? toStory(result.rows[0]) : null;
  }

  async comment(id: string, viewerId: string): Promise<CommentRecord | null> {
    return this.commentForViewer(id, viewerId);
  }

  private async commentForViewer(id: string, viewerId: string): Promise<CommentRecord | null> {
    const result = await this.pool.query<CommentRow>(
      `select c.id, c.post_id, c.user_id, u.pseudo as author_name, c.user_id = $2 as is_mine,
              null::text as avatar_url,
              (select pr.avatar_media_id from profiles pr where pr.user_id = c.user_id) as avatar_media_id,
              (select count(*)::int from post_comments r where coalesce(r.parent_id, r.id) = c.id and r.parent_id is not null and r.status = 'published' and not r.moderation_hidden) as reply_count,
              (select count(*)::int from post_comment_likes cl where cl.comment_id = c.id) as like_count,
              exists(select 1 from post_comment_likes ml where ml.comment_id = c.id and ml.user_id = $2) as liked_by_me,
              exists(select 1 from post_comment_likes al join posts p on p.id = c.post_id where al.comment_id = c.id and p.owner_id = al.user_id) as liked_by_post_author,
              c.pinned_at is not null as pinned,
              c.body, c.status, c.created_at, c.parent_id
       from post_comments c join users u on u.id = c.user_id where c.id = $1`,
      [id, viewerId],
    );
    return result.rows[0] ? toComment(result.rows[0]) : null;
  }

  async postExists(id: string): Promise<boolean> {
    const result = await this.pool.query(
      "select 1 from posts where id = $1 and status = 'published' and not moderation_hidden",
      [id],
    );
    return result.rowCount !== 0;
  }

  async reportTargetExists(targetType: ReportTargetType, targetId: string): Promise<boolean> {
    const table = targetType === "post" ? "posts" : targetType === "story" ? "stories" : "post_comments";
    const result = await this.pool.query(
      `select 1 from ${table} where id = $1 and status = 'published' and not moderation_hidden`,
      [targetId],
    );
    return result.rowCount !== 0;
  }

  async setModerationVisibility(
    tx: DatabaseTransaction,
    targetType: Exclude<ReportTargetType, "account">,
    targetId: string,
    hidden: boolean,
  ): Promise<void> {
    const table = targetType === "post" ? "posts" : targetType === "story" ? "stories" : "post_comments";
    const expiration = targetType === "story" ? " and expires_at > now()" : "";
    const result = await tx.query(
      `update ${table} set moderation_hidden = $2
       where id = $1 and status = 'published' and moderation_hidden <> $2${expiration}`,
      [targetId, hidden],
    );
    if (result.rowCount !== 1) {
      throw new ConflictException("Le contenu a changé d’état ou n’est plus disponible.");
    }
  }

}

interface PostRow {
  id: string;
  owner_id: string;
  owner_name: string;
  owner_avatar_media_id: string | null;
  owner_followed: boolean;
  owner_verified: boolean;
  is_mine: boolean;
  body: string | null;
  kind: PostKind;
  visibility: PostVisibility;
  status: string;
  created_at: Date;
  media_ids: string[];
  like_count: number;
  comment_count: number;
  feed_rank?: number | null;
  feed_score?: number | null;
  liked: boolean;
  saved: boolean;
}

interface CommentRow {
  id: string;
  post_id: string;
  user_id: string;
  author_name: string;
  is_mine: boolean;
  avatar_url: string | null;
  avatar_media_id: string | null;
  reply_count: number;
  like_count: number;
  liked_by_me: boolean;
  liked_by_post_author: boolean;
  pinned: boolean;
  body: string;
  status: string;
  created_at: Date;
  parent_id: string | null;
}

interface StoryRow {
  id: string;
  owner_id: string;
  owner_name: string;
  owner_avatar_media_id: string | null;
  is_mine: boolean;
  visibility: PostVisibility;
  status: string;
  created_at: Date;
  expires_at: Date;
  media_ids: string[];
  viewed: boolean;
}

const POST_SELECT = `select p.id, p.owner_id, max(u.pseudo) as owner_name,
  (select pr.avatar_media_id from profiles pr where pr.user_id = p.owner_id) as owner_avatar_media_id,
  exists(select 1 from follows f where f.follower_id = $1 and f.followed_id = p.owner_id) as owner_followed,
  exists(select 1 from user_roles r where r.user_id = p.owner_id and r.role = 'createur_verifie') as owner_verified,
  p.owner_id = $1 as is_mine, p.body, p.kind, p.visibility, p.status, p.created_at,
  coalesce(array_agg(pm.media_id order by pm.position) filter (where pm.media_id is not null), '{}') as media_ids,
  (select count(*)::int from post_likes l where l.post_id = p.id) as like_count,
  (select count(*)::int from post_comments c
   where c.post_id = p.id and c.status = 'published' and not c.moderation_hidden) as comment_count,
  exists(select 1 from post_likes l where l.post_id = p.id and l.user_id = $1) as liked,
  exists(select 1 from post_saves s where s.post_id = p.id and s.user_id = $1) as saved
  from posts p
  join users u on u.id = p.owner_id
  left join post_media pm on pm.post_id = p.id`;

const STORY_SELECT = `select s.id, s.owner_id, max(u.pseudo) as owner_name,
  (select pr.avatar_media_id from profiles pr where pr.user_id = s.owner_id) as owner_avatar_media_id,
  s.owner_id = $1 as is_mine, s.visibility, s.status, s.created_at, s.expires_at,
  coalesce(array_agg(sm.media_id order by sm.position) filter (where sm.media_id is not null), '{}') as media_ids,
  exists(select 1 from story_views v where v.story_id = s.id and v.viewer_id = $1) as viewed
  from stories s
  join users u on u.id = s.owner_id
  left join story_media sm on sm.story_id = s.id`;

function toPost(row: PostRow): PostRecord {
  return {
    id: row.id,
    ownerId: row.owner_id,
    ownerName: row.owner_name,
    ownerAvatarUrl: null,
    ownerAvatarMediaId: row.owner_avatar_media_id ?? null,
    ownerFollowed: row.owner_followed,
    ownerVerified: row.owner_verified,
    isMine: row.is_mine,
    body: row.body,
    kind: row.kind,
    visibility: row.visibility,
    status: row.status,
    createdAt: row.created_at,
    mediaIds: row.media_ids,
    likeCount: row.like_count,
    commentCount: row.comment_count,
    ...(row.feed_rank == null ? {} : { feedRank: row.feed_rank }),
    ...(row.feed_score == null ? {} : { rankingScore: row.feed_score }),
    liked: row.liked,
    saved: row.saved,
  };
}

function toComment(row: CommentRow): CommentRecord {
  return {
    id: row.id,
    postId: row.post_id,
    userId: row.user_id,
    authorName: row.author_name,
    isMine: row.is_mine,
    avatarUrl: row.avatar_url ?? null,
    avatarMediaId: row.avatar_media_id ?? null,
    replyCount: row.reply_count ?? 0,
    likeCount: row.like_count ?? 0,
    likedByMe: row.liked_by_me ?? false,
    likedByPostAuthor: row.liked_by_post_author ?? false,
    pinned: row.pinned ?? false,
    body: row.body,
    status: row.status,
    createdAt: row.created_at,
    parentId: row.parent_id ?? null,
  };
}

function toStory(row: StoryRow): StoryRecord {
  return {
    id: row.id,
    ownerId: row.owner_id,
    ownerName: row.owner_name,
    ownerAvatarUrl: null,
    ownerAvatarMediaId: row.owner_avatar_media_id ?? null,
    isMine: row.is_mine,
    visibility: row.visibility,
    status: row.status,
    createdAt: row.created_at,
    expiresAt: row.expires_at,
    mediaIds: row.media_ids,
    viewed: row.viewed,
  };
}
