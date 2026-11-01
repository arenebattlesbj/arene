alter table battles
  add column energy_a bigint not null default 0 check (energy_a >= 0),
  add column energy_b bigint not null default 0 check (energy_b >= 0);

create table battle_energy_supporters (
  battle_id text not null references battles (id) on delete cascade,
  side text not null check (side in ('A', 'B')),
  user_id text not null,
  primary key (battle_id, side, user_id)
);

create index battle_energy_supporters_user on battle_energy_supporters (user_id, battle_id);

create table creator_tribes (
  creator_id uuid primary key references users (id) on delete cascade,
  name text not null check (length(trim(name)) between 1 and 100),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table weekly_camps (
  id uuid primary key default gen_random_uuid(),
  week_start date not null unique,
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  name_a text not null check (length(trim(name_a)) between 1 and 80),
  name_b text not null check (length(trim(name_b)) between 1 and 80),
  created_by uuid not null references users (id),
  created_at timestamptz not null default now(),
  check (starts_at < ends_at),
  check (name_a <> name_b)
);

create table weekly_camp_members (
  week_start date not null references weekly_camps (week_start) on delete cascade,
  user_id uuid not null references users (id) on delete cascade,
  side text not null check (side in ('A', 'B')),
  joined_at timestamptz not null default now(),
  primary key (week_start, user_id)
);

create table daily_quest_progress (
  user_id uuid not null references users (id) on delete cascade,
  activity_day date not null,
  quest_kind text not null check (quest_kind in ('vote', 'prediction', 'share_open')),
  progress integer not null check (progress >= 0),
  completed_at timestamptz,
  updated_at timestamptz not null default now(),
  primary key (user_id, activity_day, quest_kind)
);

create table daily_quest_actions (
  user_id uuid not null references users (id) on delete cascade,
  activity_day date not null,
  quest_kind text not null check (quest_kind in ('vote', 'prediction', 'share_open')),
  source_type text not null check (source_type in ('duel_vote', 'duel_prediction', 'share_open')),
  source_id text not null,
  created_at timestamptz not null default now(),
  primary key (user_id, activity_day, quest_kind, source_type, source_id)
);

create table challenge_share_links (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users (id) on delete cascade,
  activity_day date not null,
  token_hash text not null unique,
  opened_by uuid references users (id),
  opened_at timestamptz,
  created_at timestamptz not null default now(),
  check ((opened_by is null) = (opened_at is null)),
  check (opened_by is null or opened_by <> user_id)
);

create index challenge_share_links_user_day on challenge_share_links (user_id, activity_day, created_at desc);

create table community_challenges (
  id uuid primary key default gen_random_uuid(),
  kind text not null check (kind in ('flash', 'sunday_photo')),
  title text not null check (length(trim(title)) between 1 and 120),
  theme text not null check (length(trim(theme)) between 1 and 200),
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  status text not null default 'scheduled' check (status in ('scheduled', 'open', 'closed', 'cancelled')),
  created_by uuid not null references users (id),
  created_at timestamptz not null default now(),
  check (starts_at < ends_at)
);

create index community_challenges_active on community_challenges (starts_at, ends_at)
  where status in ('scheduled', 'open');

create table challenge_submissions (
  id uuid primary key default gen_random_uuid(),
  challenge_id uuid not null references community_challenges (id) on delete cascade,
  user_id uuid not null references users (id) on delete cascade,
  post_id uuid not null unique references posts (id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (challenge_id, user_id)
);

create table challenge_votes (
  challenge_id uuid not null references community_challenges (id) on delete cascade,
  submission_id uuid not null references challenge_submissions (id) on delete cascade,
  user_id uuid not null references users (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (challenge_id, user_id)
);

create index challenge_votes_submission on challenge_votes (submission_id);

create table seasons (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(trim(name)) between 1 and 120),
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  status text not null default 'scheduled' check (status in ('scheduled', 'active', 'completed', 'cancelled')),
  participant_count integer not null check (participant_count >= 2),
  created_by uuid not null references users (id),
  created_at timestamptz not null default now(),
  check (starts_at < ends_at)
);

create index seasons_public on seasons (starts_at desc, id desc)
  where status in ('scheduled', 'active', 'completed');

create table season_participants (
  season_id uuid not null references seasons (id) on delete cascade,
  creator_id uuid not null references users (id),
  seed integer not null check (seed >= 0),
  primary key (season_id, creator_id),
  unique (season_id, seed)
);

create table season_matches (
  id uuid primary key default gen_random_uuid(),
  season_id uuid not null references seasons (id) on delete cascade,
  round integer not null check (round >= 1),
  position integer not null check (position >= 0),
  creator_a_id uuid references users (id),
  creator_b_id uuid references users (id),
  winner_id uuid references users (id),
  scheduled_at timestamptz,
  status text not null default 'scheduled' check (status in ('scheduled', 'ready', 'live', 'completed', 'cancelled')),
  battle_id text unique references battles (id),
  duel_id uuid unique references duels (id),
  created_at timestamptz not null default now(),
  unique (season_id, round, position),
  check (creator_a_id is null or creator_b_id is null or creator_a_id <> creator_b_id),
  check (winner_id is null or winner_id = creator_a_id or winner_id = creator_b_id),
  check (battle_id is null or duel_id is null)
);

create index season_matches_schedule on season_matches (scheduled_at, season_id, round, position);

create table season_match_results (
  match_id uuid primary key references season_matches (id) on delete cascade,
  source_type text not null check (source_type in ('battle', 'duel', 'abandonment')),
  source_id text not null,
  winner_id uuid not null references users (id),
  abandoned_creator_id uuid references users (id),
  applied_at timestamptz not null default now(),
  unique (source_type, source_id),
  check (abandoned_creator_id is null or abandoned_creator_id <> winner_id)
);

create table season_voter_credits (
  season_id uuid not null references seasons (id) on delete cascade,
  user_id uuid not null references users (id),
  display_name text not null,
  credited_at timestamptz not null default now(),
  primary key (season_id, user_id)
);
