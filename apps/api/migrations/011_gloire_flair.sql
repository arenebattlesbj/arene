create table glory_catalog (
  code text primary key,
  award_kind text not null check (award_kind in ('badge', 'trophy', 'title')),
  family text not null check (family in ('creator', 'voter', 'tribe')),
  name text not null,
  condition text not null
);

insert into glory_catalog (code, award_kind, family, name, condition) values
  ('creator-first-victory', 'badge', 'creator', 'Première victoire', 'Remporte ton premier duel.'),
  ('creator-comeback', 'badge', 'creator', 'Remontée', 'Remporte un duel après avoir été mené.'),
  ('creator-unbeaten', 'badge', 'creator', 'Invaincu', 'Gagne cinq duels consécutifs.'),
  ('voter-decisive-voice', 'badge', 'voter', 'Voix décisive', 'Ta voix est décisive dans un duel.'),
  ('voter-streak', 'badge', 'voter', 'Série', 'Vote pendant sept jours de suite.'),
  ('voter-oracle', 'badge', 'voter', 'Oracle', 'Réussis dix pronostics consécutifs.'),
  ('tribe-loudest-cry', 'badge', 'tribe', 'Plus grand cri', 'Fais partie de la tribu au plus grand cri.'),
  ('tribe-champion', 'badge', 'tribe', 'Tribu championne', 'Fais partie de la tribu championne de saison.'),
  ('tribe-loyal', 'badge', 'tribe', 'Fidèle', 'Soutiens ta tribu pendant une saison entière.'),
  ('battle-winner', 'trophy', 'creator', 'Vainqueur de bataille', 'Remporte une grande bataille.'),
  ('supporters-cup', 'trophy', 'creator', 'Coupe des supporters', 'Fais gagner ta tribu à l’énergie.'),
  ('season-champion', 'trophy', 'creator', 'Champion de saison', 'Remporte la finale de la saison.'),
  ('battle-oracle', 'title', 'voter', 'Oracle des batailles', 'Titre gagné, sélectionnable dans ton profil.'),
  ('voice-of-the-people', 'title', 'voter', 'Voix du peuple', 'Titre gagné, sélectionnable dans ton profil.'),
  ('season-champion-title', 'title', 'creator', 'Champion de saison', 'Titre gagné, sélectionnable dans ton profil.');

create table flair_ledger (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users (id),
  source_type text not null check (source_type in ('duel', 'battle', 'quest', 'compensation')),
  source_id text not null,
  delta integer not null check (delta <> 0),
  created_at timestamptz not null default now(),
  unique (user_id, source_type, source_id)
);

create index flair_ledger_user_created on flair_ledger (user_id, created_at desc, id desc);

create function prevent_glory_ledger_mutation() returns trigger
language plpgsql
as $$
begin
  raise exception 'Le journal de gloire est en ajout seul.';
end;
$$;

create trigger flair_ledger_append_only
before update or delete on flair_ledger
for each row execute function prevent_glory_ledger_mutation();

create table glory_subjects (
  family text not null check (family in ('creator', 'voter', 'tribe')),
  subject_id uuid not null references users (id),
  first_seen_at timestamptz not null default now(),
  primary key (family, subject_id)
);

create table glory_awards (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users (id),
  award_code text not null references glory_catalog (code),
  season_key text not null default 'permanent',
  source_type text not null,
  source_id text not null,
  awarded_at timestamptz not null default now(),
  unique (user_id, award_code, season_key)
);

create index glory_awards_user on glory_awards (user_id, awarded_at desc);

create table glory_title_selections (
  user_id uuid primary key references users (id),
  title_code text not null references glory_catalog (code),
  updated_at timestamptz not null default now()
);

create table glory_verdict_applications (
  source_type text not null check (source_type in ('duel', 'battle')),
  source_id text not null,
  applied_at timestamptz not null default now(),
  primary key (source_type, source_id)
);

create table glory_creator_results (
  source_type text not null check (source_type in ('duel', 'battle')),
  source_id text not null,
  user_id uuid not null references users (id),
  outcome text not null check (outcome in ('won', 'lost')),
  comeback boolean not null default false,
  occurred_at timestamptz not null,
  primary key (source_type, source_id, user_id)
);

create index glory_creator_results_recent on glory_creator_results (user_id, occurred_at desc);

create table glory_prediction_events (
  source_type text not null check (source_type in ('duel', 'battle')),
  source_id text not null,
  user_id uuid not null references users (id),
  correct boolean not null,
  occurred_at timestamptz not null,
  primary key (source_type, source_id, user_id)
);

create table glory_daily_votes (
  user_id uuid not null references users (id),
  activity_day date not null,
  source_id text not null,
  created_at timestamptz not null default now(),
  primary key (user_id, activity_day)
);

create table glory_streak_state (
  user_id uuid primary key references users (id),
  last_activity_day date,
  vote_streak_days integer not null default 0 check (vote_streak_days >= 0),
  prediction_streak integer not null default 0 check (prediction_streak >= 0),
  updated_at timestamptz not null default now()
);

create table glory_freeze_ledger (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users (id),
  source_type text not null check (source_type in ('quest', 'streak_use', 'compensation')),
  source_id text not null,
  delta smallint not null check (delta in (-1, 1)),
  created_at timestamptz not null default now(),
  unique (user_id, source_type, source_id)
);

create index glory_freeze_ledger_user on glory_freeze_ledger (user_id, created_at desc);

create trigger glory_freeze_ledger_append_only
before update or delete on glory_freeze_ledger
for each row execute function prevent_glory_ledger_mutation();

create table people_jury_draws (
  id uuid primary key,
  battle_id text not null unique references battles (id),
  candidate_hash text not null,
  seed_commitment text not null,
  seed_ciphertext bytea not null,
  status text not null check (status in ('committed', 'inviting', 'complete', 'cancelled', 'revealed')),
  created_at timestamptz not null default now(),
  selected_at timestamptz,
  revealed_at timestamptz
);

create table people_jury_candidates (
  draw_id uuid not null references people_jury_draws (id) on delete cascade,
  user_id uuid not null references users (id),
  flair integer not null check (flair >= 0),
  snapshot_rank integer not null check (snapshot_rank > 0),
  draw_order integer not null check (draw_order > 0),
  state text not null check (state in ('waiting', 'invited', 'accepted', 'declined', 'cancelled', 'reserve')),
  primary key (draw_id, user_id),
  unique (draw_id, snapshot_rank)
);

create table people_jury_invitations (
  id uuid primary key,
  draw_id uuid not null references people_jury_draws (id) on delete cascade,
  user_id uuid not null references users (id),
  invitation_order integer not null check (invitation_order > 0),
  status text not null check (status in ('pending', 'accepted', 'declined', 'cancelled')),
  invited_at timestamptz not null default now(),
  responded_at timestamptz,
  unique (draw_id, user_id),
  unique (draw_id, invitation_order)
);

create index people_jury_invitations_user on people_jury_invitations (user_id, status, invited_at desc);
