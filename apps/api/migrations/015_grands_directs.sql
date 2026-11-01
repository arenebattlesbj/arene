alter table wallet_ledger
  drop constraint wallet_ledger_check,
  drop constraint wallet_ledger_credit_delta_check,
  drop constraint wallet_ledger_amount_fcfa_check;

alter table wallet_ledger
  add constraint wallet_ledger_credit_delta_check
    check (credit_delta <> 0 or operation = 'gift_send'),
  add constraint wallet_ledger_amount_fcfa_check
    check (amount_fcfa > 0 or (operation = 'gift_send' and amount_fcfa = 0)),
  add constraint wallet_ledger_rules_check check (
    (operation = 'recharge' and credit_delta > 0 and provider is not null and provider_reference is not null)
    or (operation = 'refund' and credit_delta > 0)
    or (operation = 'gift_purchase' and credit_delta < 0 and gift_id is not null)
    or (operation = 'gift_send' and credit_delta <= 0 and amount_fcfa >= 0 and gift_id is not null)
  );

create table battle_gift_sends (
  id uuid primary key default gen_random_uuid(),
  battle_id text not null references battles (id),
  user_id uuid not null references users (id),
  idempotency_key text not null check (length(idempotency_key) between 8 and 128),
  side text not null check (side in ('A', 'B')),
  gift_id text not null,
  energy_gain integer not null check (energy_gain > 0),
  event_seq integer not null check (event_seq > 0),
  ledger_id uuid not null unique references wallet_ledger (id),
  created_at timestamptz not null default now(),
  unique (user_id, idempotency_key),
  unique (battle_id, event_seq)
);

create function battle_gift_sends_append_only() returns trigger
language plpgsql as $$
begin
  raise exception 'battle_gift_sends est en ajout seul : un envoi ne se modifie ni ne se supprime';
end
$$;

create trigger battle_gift_sends_append_only
before update or delete on battle_gift_sends
for each row execute function battle_gift_sends_append_only();
