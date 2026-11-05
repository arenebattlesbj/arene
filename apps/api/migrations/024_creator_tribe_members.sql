create table creator_tribe_members (
  creator_id uuid not null references creator_tribes (creator_id) on delete cascade,
  user_id uuid not null references users (id) on delete cascade,
  joined_at timestamptz not null default now(),
  primary key (creator_id, user_id)
);

create index creator_tribe_members_user on creator_tribe_members (user_id, joined_at desc);
