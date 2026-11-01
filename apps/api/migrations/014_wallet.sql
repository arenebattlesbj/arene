create table wallet_accounts (
  user_id uuid primary key references users (id) on delete cascade,
  balance integer not null default 0 check (balance >= 0),
  daily_recharged_fcfa integer not null default 0 check (daily_recharged_fcfa >= 0),
  activity_day date not null,
  updated_at timestamptz not null default now()
);

create table wallet_ledger (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users (id),
  operation text not null check (operation in ('recharge', 'gift_purchase', 'gift_send', 'refund')),
  credit_delta integer not null check (credit_delta <> 0),
  amount_fcfa integer not null check (amount_fcfa > 0),
  description text not null,
  gift_id text,
  idempotency_key text not null check (length(idempotency_key) between 8 and 128),
  provider text,
  provider_reference text,
  created_at timestamptz not null default now(),
  unique (user_id, idempotency_key),
  unique (provider, provider_reference),
  check (
    (operation = 'recharge' and credit_delta > 0 and provider is not null and provider_reference is not null)
    or (operation = 'refund' and credit_delta > 0)
    or (operation in ('gift_purchase', 'gift_send') and credit_delta < 0 and gift_id is not null)
  )
);

create index wallet_ledger_user_history on wallet_ledger (user_id, created_at desc, id desc);

create function wallet_ledger_append_only() returns trigger
language plpgsql as $$
begin
  raise exception 'wallet_ledger est en ajout seul : une écriture ne se modifie ni ne se supprime';
end
$$;

create trigger wallet_ledger_append_only
before update or delete on wallet_ledger
for each row execute function wallet_ledger_append_only();

create table wallet_gift_inventory (
  user_id uuid not null references users (id) on delete cascade,
  gift_id text not null,
  quantity integer not null check (quantity >= 0),
  updated_at timestamptz not null default now(),
  primary key (user_id, gift_id)
);

create table wallet_payments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users (id),
  provider text not null check (provider in ('google_play')),
  product_id text not null,
  order_id text,
  provider_reference text not null unique,
  ledger_id uuid not null unique references wallet_ledger (id),
  amount_fcfa integer not null check (amount_fcfa > 0),
  credits integer not null check (credits > 0),
  purchased_at timestamptz not null,
  created_at timestamptz not null default now()
);
