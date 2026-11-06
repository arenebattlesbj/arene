update profiles
set camp_color_id = case camp_color_id
  when 'jade' then 'turquoise'
  when 'coral' then 'rose'
  else camp_color_id
end
where camp_color_id in ('jade', 'coral');

create table creator_applications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users (id) on delete cascade,
  creator_name text not null check (length(trim(creator_name)) between 1 and 40),
  category text not null check (length(trim(category)) between 1 and 80),
  media_id uuid not null references media_assets (id),
  idempotency_key text not null check (length(idempotency_key) between 16 and 128),
  status text not null default 'pending' check (status in ('pending', 'accepted', 'rejected')),
  decision_reason text,
  decision_idempotency_key text,
  decided_by uuid references users (id),
  created_at timestamptz not null default now(),
  decided_at timestamptz,
  unique (user_id, idempotency_key),
  check (
    (status = 'pending' and decided_by is null and decided_at is null)
    or (status <> 'pending' and decided_by is not null and decided_at is not null
      and decision_idempotency_key is not null)
  )
);
create unique index creator_applications_one_pending
  on creator_applications (user_id) where status = 'pending';
create index creator_applications_queue
  on creator_applications (created_at, id) where status = 'pending';

create table creator_challenges (
  id uuid primary key default gen_random_uuid(),
  challenger_id uuid not null references users (id),
  challenged_id uuid not null references users (id),
  question text not null check (length(trim(question)) between 1 and 200),
  media_id uuid not null references media_assets (id),
  response_media_id uuid references media_assets (id),
  idempotency_key text not null check (length(idempotency_key) between 16 and 128),
  status text not null default 'pending'
    check (status in ('pending', 'accepted', 'rejected', 'expired', 'scheduled')),
  expires_at timestamptz not null default now() + interval '48 hours',
  scheduled_duel_id uuid references duels (id),
  created_at timestamptz not null default now(),
  responded_at timestamptz,
  scheduled_at timestamptz,
  constraint creator_challenges_not_self check (challenger_id <> challenged_id),
  unique (challenger_id, idempotency_key),
  check (
    (status = 'scheduled' and scheduled_duel_id is not null and scheduled_at is not null)
    or (status <> 'scheduled' and scheduled_duel_id is null and scheduled_at is null)
  )
);
create index creator_challenges_inbox
  on creator_challenges (challenged_id, created_at desc, id desc);
create index creator_challenges_outbox
  on creator_challenges (challenger_id, created_at desc, id desc);
create index creator_challenges_expiry
  on creator_challenges (expires_at) where status = 'pending';

alter table reports drop constraint reports_target_type_check;
alter table reports
  add constraint reports_target_type_check
  check (target_type in ('account', 'post', 'story', 'comment', 'duel', 'challenge'));

alter table moderation_actions drop constraint moderation_actions_target_type_check;
alter table moderation_actions
  add constraint moderation_actions_target_type_check
  check (target_type in ('account', 'post', 'story', 'comment', 'duel', 'challenge'));

alter table notifications drop constraint notifications_route_type_check;
alter table notifications
  add constraint notifications_route_type_check
  check (route_type in (
    'duel', 'profile', 'post', 'challenge', 'battle', 'moderation', 'story',
    'ceremony', 'verdict_today', 'creator_challenge'
  ));
