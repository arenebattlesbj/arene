create table posts (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references users (id) on delete cascade,
  idempotency_key text not null,
  body text,
  visibility text not null check (visibility in ('public', 'followers')),
  status text not null default 'pending_moderation'
    check (status in ('pending_moderation', 'published', 'rejected', 'withdrawn')),
  moderation_reason text,
  moderator_id text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  published_at timestamptz,
  unique (owner_id, idempotency_key),
  check (body is null or length(trim(body)) between 1 and 500),
  check (status <> 'published' or published_at is not null)
);

create index posts_public_feed on posts (created_at desc, id desc)
  where status = 'published' and visibility = 'public';
create index posts_owner_feed on posts (owner_id, created_at desc, id desc)
  where status = 'published';
create index posts_moderation_queue on posts (created_at, id)
  where status = 'pending_moderation';

create table post_media (
  post_id uuid not null references posts (id) on delete cascade,
  media_id uuid not null references media_assets (id) on delete cascade,
  position smallint not null check (position between 0 and 9),
  primary key (post_id, media_id),
  unique (post_id, position)
);

create table post_likes (
  post_id uuid not null references posts (id) on delete cascade,
  user_id uuid not null references users (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (post_id, user_id)
);

create table post_saves (
  post_id uuid not null references posts (id) on delete cascade,
  user_id uuid not null references users (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (post_id, user_id)
);

create index post_saves_user_created on post_saves (user_id, created_at desc, post_id desc);

create table post_comments (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references posts (id) on delete cascade,
  user_id uuid not null references users (id) on delete cascade,
  idempotency_key text not null,
  body text not null check (length(trim(body)) between 1 and 500),
  status text not null default 'pending_moderation'
    check (status in ('pending_moderation', 'published', 'rejected', 'withdrawn')),
  moderation_reason text,
  moderator_id text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  published_at timestamptz,
  unique (user_id, idempotency_key),
  check (status <> 'published' or published_at is not null)
);

create index post_comments_feed on post_comments (post_id, created_at, id)
  where status = 'published';
create index post_comments_moderation_queue on post_comments (created_at, id)
  where status = 'pending_moderation';

create table stories (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references users (id) on delete cascade,
  idempotency_key text not null,
  visibility text not null check (visibility in ('public', 'followers')),
  status text not null default 'pending_moderation'
    check (status in ('pending_moderation', 'published', 'rejected', 'withdrawn')),
  moderation_reason text,
  moderator_id text,
  created_at timestamptz not null default now(),
  expires_at timestamptz not null,
  published_at timestamptz,
  unique (owner_id, idempotency_key),
  check (expires_at >= created_at - interval '1 day'),
  check (status <> 'published' or published_at is not null)
);

create index stories_owner_active on stories (owner_id, created_at desc, id desc)
  where status = 'published';
create index stories_active_feed on stories (expires_at, created_at, id)
  where status = 'published';
create index stories_moderation_queue on stories (created_at, id)
  where status = 'pending_moderation';

create table story_media (
  story_id uuid not null references stories (id) on delete cascade,
  media_id uuid not null references media_assets (id) on delete cascade,
  position smallint not null check (position between 0 and 9),
  primary key (story_id, media_id),
  unique (story_id, position)
);

create table story_views (
  story_id uuid not null references stories (id) on delete cascade,
  viewer_id uuid not null references users (id) on delete cascade,
  viewed_at timestamptz not null default now(),
  primary key (story_id, viewer_id)
);

create table story_reactions (
  story_id uuid not null references stories (id) on delete cascade,
  viewer_id uuid not null references users (id) on delete cascade,
  reaction text not null check (reaction in ('👏', '❤️', '😂', '🔥')),
  created_at timestamptz not null default now(),
  primary key (story_id, viewer_id)
);
