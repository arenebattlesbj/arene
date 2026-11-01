create table verdicts (
  id uuid primary key default gen_random_uuid(),
  source_type text not null check (source_type in ('duel', 'battle')),
  source_id text not null,
  status text not null default 'sealed' check (status in ('sealed', 'revealed')),
  reveal_at timestamptz not null,
  nonce bytea not null check (octet_length(nonce) = 12),
  ciphertext bytea not null,
  auth_tag bytea not null check (octet_length(auth_tag) = 16),
  created_at timestamptz not null default now(),
  revealed_at timestamptz,
  unique (source_type, source_id),
  check ((status = 'revealed') = (revealed_at is not null))
);

create index verdicts_due on verdicts (reveal_at, id) where status = 'sealed';

create table verdict_keys (
  verdict_id uuid primary key references verdicts (id),
  encryption_key bytea not null check (octet_length(encryption_key) = 32),
  created_at timestamptz not null default now(),
  revealed_at timestamptz
);

create table duel_official_results (
  duel_id uuid primary key references duels (id),
  verdict_id uuid not null unique references verdicts (id),
  winner_id uuid,
  votes_a integer not null check (votes_a >= 0),
  votes_b integer not null check (votes_b >= 0),
  decided_at timestamptz not null,
  foreign key (duel_id, winner_id) references duel_candidates (duel_id, creator_id)
);

alter table battles
  add column special_event boolean not null default false,
  add column jury_weight integer not null default 5000 check (jury_weight = 5000);

update battles set special_event = cardinality(jurors) > 0;

create table battle_official_results (
  battle_id text primary key references battles (id),
  verdict_id uuid not null unique references verdicts (id),
  winner_side text check (winner_side in ('A', 'B')),
  points_a integer not null check (points_a >= 0),
  points_b integer not null check (points_b >= 0),
  decided_at timestamptz not null,
  check ((points_a = points_b) = (winner_side is null))
);

alter table duels drop constraint duels_status_check;
alter table duels add constraint duels_status_check
  check (status in ('published', 'cancelled', 'completed'));
