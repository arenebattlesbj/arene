create table battle_round_spectators (
  battle_id text not null references battles (id) on delete cascade,
  round integer not null check (round > 0),
  user_id text not null,
  account_verified boolean not null,
  account_created_at timestamptz not null,
  watched_a_at timestamptz,
  watched_b_at timestamptz,
  primary key (battle_id, round, user_id),
  check (watched_a_at is not null or watched_b_at is not null)
);

create index battle_round_spectators_jury
  on battle_round_spectators (battle_id, account_created_at, user_id)
  where account_verified and watched_a_at is not null and watched_b_at is not null;
