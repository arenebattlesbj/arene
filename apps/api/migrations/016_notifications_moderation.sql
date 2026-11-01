alter table users add column suspended_until timestamptz;

alter table posts add column moderation_hidden boolean not null default false;
alter table stories add column moderation_hidden boolean not null default false;
alter table post_comments add column moderation_hidden boolean not null default false;

create table notification_preferences (
  user_id uuid not null references users (id) on delete cascade,
  category text not null check (category in (
    'duel_verdict', 'decisive_vote', 'badge', 'challenge', 'follow', 'comment', 'live', 'moderation'
  )),
  push_enabled boolean not null default true,
  updated_at timestamptz not null default now(),
  primary key (user_id, category)
);

create table notifications (
  id uuid primary key default gen_random_uuid(),
  recipient_id uuid not null references users (id) on delete cascade,
  source_user_id uuid references users (id) on delete set null,
  event_key text not null check (length(event_key) between 1 and 200),
  category text not null check (category in (
    'duel_verdict', 'decisive_vote', 'badge', 'challenge', 'follow', 'comment', 'live', 'moderation'
  )),
  title text not null check (length(title) between 1 and 120),
  body text not null check (length(body) between 1 and 240),
  route_type text not null check (route_type in ('duel', 'profile', 'post', 'challenge', 'battle', 'moderation')),
  route_id text not null check (length(route_id) between 1 and 128),
  created_at timestamptz not null default now(),
  read_at timestamptz,
  unique (recipient_id, event_key)
);
create index notifications_inbox on notifications (recipient_id, created_at desc, id desc);

create table push_tokens (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users (id) on delete cascade,
  device_id text not null check (length(device_id) between 1 and 128),
  token_hash text not null unique check (length(token_hash) = 64),
  token_ciphertext text not null,
  active boolean not null default true,
  updated_at timestamptz not null default now(),
  unique (user_id, device_id)
);
create index push_tokens_active_user on push_tokens (user_id) where active;

create table push_deliveries (
  id uuid primary key default gen_random_uuid(),
  notification_id uuid not null references notifications (id) on delete cascade,
  token_id uuid not null references push_tokens (id) on delete cascade,
  status text not null default 'pending' check (status in ('pending', 'sending', 'sent', 'failed')),
  attempts integer not null default 0 check (attempts between 0 and 5),
  next_attempt_at timestamptz not null default now(),
  lease_until timestamptz,
  last_error_code text,
  created_at timestamptz not null default now(),
  sent_at timestamptz,
  unique (notification_id, token_id)
);
create index push_deliveries_due on push_deliveries (next_attempt_at, created_at)
  where status in ('pending', 'sending');

create table reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references users (id),
  target_type text not null check (target_type in ('account', 'post', 'story', 'comment')),
  target_id text not null check (length(target_id) between 1 and 128),
  category text not null check (category in (
    'harassment', 'hate_discrimination', 'violence_danger', 'sexual_content',
    'spam_scam', 'impersonation', 'intellectual_property', 'other'
  )),
  comment text check (comment is null or length(comment) <= 500),
  status text not null default 'open' check (status in ('open', 'resolved', 'dismissed')),
  created_at timestamptz not null default now(),
  resolved_at timestamptz,
  resolved_by uuid references users (id),
  resolution_action text,
  unique (reporter_id, target_type, target_id, category)
);
create index reports_queue on reports (created_at, id) where status = 'open';
create index reports_target on reports (target_type, target_id);

create table blocks (
  blocker_id uuid not null references users (id) on delete cascade,
  blocked_id uuid not null references users (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (blocker_id, blocked_id),
  check (blocker_id <> blocked_id)
);
create index blocks_reverse on blocks (blocked_id, blocker_id);

create table moderation_actions (
  id uuid primary key default gen_random_uuid(),
  report_id uuid references reports (id),
  moderator_id uuid not null references users (id),
  target_type text not null check (target_type in ('account', 'post', 'story', 'comment')),
  target_id text not null check (length(target_id) between 1 and 128),
  action text not null check (action in ('dismiss', 'hide', 'restore', 'suspend_7_days')),
  reason text not null check (length(reason) between 1 and 500),
  correlation_id uuid not null,
  created_at timestamptz not null default now(),
  unique (report_id)
);
create index moderation_actions_target on moderation_actions (target_type, target_id, created_at desc);

create function moderation_actions_append_only() returns trigger
language plpgsql as $$
begin
  raise exception 'moderation_actions est en ajout seul';
end
$$;
create trigger moderation_actions_append_only
before update or delete on moderation_actions
for each row execute function moderation_actions_append_only();
