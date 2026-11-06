alter table wallet_accounts
  add column daily_recharge_limit_fcfa integer not null default 5000
    check (daily_recharge_limit_fcfa between 0 and 5000);

alter table wallet_ledger
  drop constraint wallet_ledger_credit_delta_check,
  drop constraint wallet_ledger_amount_fcfa_check,
  drop constraint wallet_ledger_rules_check;

alter table wallet_ledger
  add constraint wallet_ledger_credit_delta_check
    check (credit_delta <> 0 or operation in ('gift_purchase', 'gift_send')),
  add constraint wallet_ledger_amount_fcfa_check
    check (amount_fcfa > 0 or operation in ('gift_purchase', 'gift_send')),
  add constraint wallet_ledger_rules_check
    check (
      (operation = 'recharge' and credit_delta > 0 and provider is not null and provider_reference is not null)
      or (operation = 'refund' and credit_delta > 0)
      or (operation = 'gift_purchase' and credit_delta <= 0 and amount_fcfa = -credit_delta and gift_id is not null)
      or (operation = 'gift_send' and credit_delta = 0 and amount_fcfa = 0 and gift_id is not null)
    );

create table wallet_fedapay_intents (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users (id),
  pack_id text not null,
  amount_fcfa integer not null check (amount_fcfa > 0),
  credits integer not null check (credits > 0),
  activity_day date not null,
  idempotency_key text not null check (length(idempotency_key) between 8 and 128),
  provider_transaction_id text unique,
  payment_url text,
  status text not null check (status in ('creating', 'pending', 'credited', 'failed')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, idempotency_key)
);

create index wallet_fedapay_pending_day
  on wallet_fedapay_intents (user_id, activity_day)
  where status in ('creating', 'pending');

create table creator_income_ledger (
  id uuid primary key default gen_random_uuid(),
  creator_id uuid not null references users (id),
  operation text not null check (
    operation in (
      'battle_cachet',
      'season_prize',
      'withdrawal_requested',
      'withdrawal_rejected',
      'withdrawal_paid'
    )
  ),
  amount_fcfa integer not null check (amount_fcfa > 0),
  balance_delta_fcfa integer not null,
  reference_id uuid,
  idempotency_key text not null check (length(idempotency_key) between 8 and 160),
  description text not null,
  created_at timestamptz not null default now(),
  unique (creator_id, idempotency_key)
);

create index creator_income_history
  on creator_income_ledger (creator_id, created_at desc, id desc);

create function creator_income_ledger_append_only() returns trigger
language plpgsql as $$
begin
  raise exception 'creator_income_ledger est en ajout seul : une écriture ne se modifie ni ne se supprime';
end
$$;

create trigger creator_income_ledger_append_only
before update or delete on creator_income_ledger
for each row execute function creator_income_ledger_append_only();

create table creator_withdrawals (
  id uuid primary key default gen_random_uuid(),
  creator_id uuid not null references users (id),
  amount_fcfa integer not null check (amount_fcfa >= 1000),
  mobile_number text not null check (length(mobile_number) between 8 and 20),
  status text not null check (status in ('requested', 'validated', 'paid', 'rejected')),
  idempotency_key text not null check (length(idempotency_key) between 8 and 128),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (creator_id, idempotency_key)
);

create unique index creator_withdrawal_one_open
  on creator_withdrawals (creator_id)
  where status in ('requested', 'validated');

create index creator_withdrawal_queue
  on creator_withdrawals (created_at desc)
  where status in ('requested', 'validated');
