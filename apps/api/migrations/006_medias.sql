create table media_assets (
  id uuid primary key,
  owner_id uuid not null references users (id) on delete cascade,
  idempotency_key text not null,
  media_type text not null check (media_type in ('image', 'video')),
  declared_content_type text not null,
  declared_size_bytes bigint not null check (declared_size_bytes > 0),
  source_key text,
  variant_keys jsonb not null default '{}'::jsonb,
  status text not null check (
    status in ('uploading', 'queued', 'processing', 'pending_moderation', 'ready', 'rejected', 'failed', 'expired')
  ),
  width integer,
  height integer,
  duration_seconds numeric(8, 3),
  rejection_reason text,
  moderator_id text,
  delete_after timestamptz not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (owner_id, idempotency_key),
  check (jsonb_typeof(variant_keys) = 'object'),
  check (width is null or width > 0),
  check (height is null or height > 0),
  check (duration_seconds is null or duration_seconds > 0),
  check (status <> 'ready' or variant_keys <> '{}'::jsonb)
);

create index media_assets_owner_created on media_assets (owner_id, created_at desc, id desc);
create index media_assets_expiration on media_assets (delete_after) where status in ('uploading', 'rejected', 'failed');
create index media_assets_moderation on media_assets (created_at, id) where status = 'pending_moderation';
