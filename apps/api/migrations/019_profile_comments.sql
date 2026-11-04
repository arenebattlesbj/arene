alter table profiles
  add column avatar_media_id uuid references media_assets (id) on delete set null,
  add column cover_media_id uuid references media_assets (id) on delete set null;

alter table post_comments
  add column parent_id uuid references post_comments (id) on delete cascade,
  add column pinned_at timestamptz;

create table post_comment_likes (
  comment_id uuid not null references post_comments (id) on delete cascade,
  user_id uuid not null references users (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (comment_id, user_id)
);

create index post_comments_parent_created on post_comments (parent_id, created_at, id)
  where status = 'published' and parent_id is not null and not moderation_hidden;
create index post_comments_pinned on post_comments (post_id, pinned_at desc)
  where pinned_at is not null and status = 'published' and not moderation_hidden;
create unique index post_comments_one_pin_per_post on post_comments (post_id)
  where pinned_at is not null and status = 'published' and not moderation_hidden;
