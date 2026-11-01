create table profiles (
  user_id uuid primary key references users (id) on delete cascade,
  category text check (category is null or length(trim(category)) between 1 and 80),
  presentation text check (presentation is null or length(trim(presentation)) between 1 and 500),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table follows (
  follower_id uuid not null references users (id) on delete cascade,
  followed_id uuid not null references users (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (follower_id, followed_id),
  constraint follows_not_self check (follower_id <> followed_id)
);

create index follows_followed_created on follows (followed_id, created_at desc, follower_id desc);
create index follows_follower_created on follows (follower_id, created_at desc, followed_id desc);
