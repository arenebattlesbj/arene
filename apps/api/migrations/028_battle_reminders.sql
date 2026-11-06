alter table battles
  add column scheduled_at timestamptz,
  add column scheduled_reminder_sent_at timestamptz;

create index battles_scheduled_reminders
  on battles (scheduled_at)
  where status = 'SCHEDULED' and scheduled_reminder_sent_at is null;

create table battle_reminders (
  battle_id text not null references battles (id) on delete cascade,
  user_id uuid not null references users (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (battle_id, user_id)
);
