create table duels (
  id uuid primary key default gen_random_uuid(),
  question text not null check (length(trim(question)) between 1 and 200),
  category text not null check (length(trim(category)) between 1 and 80),
  opens_at timestamptz not null,
  voting_closes_at timestamptz not null,
  verdict_at timestamptz not null,
  status text not null default 'published' check (status in ('published', 'cancelled')),
  created_by uuid not null references users (id),
  created_at timestamptz not null default now(),
  check (opens_at < voting_closes_at),
  check (voting_closes_at <= verdict_at - interval '5 minutes')
);

create index duels_public_feed on duels (created_at desc, id desc)
  where status = 'published';
create index duels_voting_window on duels (opens_at, voting_closes_at)
  where status = 'published';

create table duel_candidates (
  duel_id uuid not null references duels (id) on delete cascade,
  creator_id uuid not null references users (id),
  media_id uuid not null references media_assets (id),
  side text not null check (side in ('A', 'B')),
  primary key (duel_id, creator_id),
  unique (duel_id, side),
  unique (duel_id, media_id)
);

create table duel_votes (
  id uuid primary key default gen_random_uuid(),
  duel_id uuid not null references duels (id),
  voter_id uuid not null references users (id),
  device_id text not null check (length(device_id) between 1 and 200),
  candidate_id uuid not null,
  idempotency_key text not null check (length(idempotency_key) between 8 and 128),
  receipt_number bigint generated always as identity unique,
  created_at timestamptz not null default now(),
  unique (duel_id, voter_id),
  unique (duel_id, device_id),
  unique (voter_id, idempotency_key),
  foreign key (duel_id, candidate_id) references duel_candidates (duel_id, creator_id)
);

create table duel_pronostics (
  duel_id uuid not null references duels (id),
  user_id uuid not null references users (id),
  candidate_id uuid not null,
  created_at timestamptz not null default now(),
  primary key (duel_id, user_id),
  foreign key (duel_id, candidate_id) references duel_candidates (duel_id, creator_id)
);

create table sponsor_campaigns (
  id uuid primary key default gen_random_uuid(),
  brand_name text not null check (length(trim(brand_name)) between 1 and 100),
  duel_id uuid not null references duels (id),
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  status text not null default 'planned' check (status in ('planned', 'active', 'paused', 'ended')),
  created_by uuid not null references users (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (starts_at < ends_at),
  unique (duel_id, starts_at)
);

create index sponsor_campaigns_feed on sponsor_campaigns (starts_at desc, id desc)
  where status in ('planned', 'active');
