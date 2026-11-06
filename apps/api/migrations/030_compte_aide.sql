create table account_preferences (
  user_id uuid primary key references users (id) on delete cascade,
  private_account boolean not null default false,
  allow_duels boolean not null default true,
  allow_comments boolean not null default true,
  show_season_credits boolean not null default true,
  data_saver boolean not null default false,
  updated_at timestamptz not null default now()
);

create table support_conversations (
  id uuid primary key,
  user_id uuid not null references users (id) on delete cascade,
  subject text not null check (char_length(subject) between 1 and 120),
  status text not null default 'open' check (status in ('open', 'answered', 'closed')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table support_messages (
  id uuid primary key,
  conversation_id uuid not null references support_conversations (id) on delete cascade,
  author_id uuid not null references users (id) on delete cascade,
  body text not null check (char_length(body) between 1 and 4000),
  attachment_media_id uuid references media_assets (id) on delete set null,
  staff_reply boolean not null default false,
  created_at timestamptz not null default now()
);

create index support_conversations_updated on support_conversations (updated_at desc, id);
create index support_messages_conversation on support_messages (conversation_id, created_at, id);
