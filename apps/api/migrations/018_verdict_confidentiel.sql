alter table verdicts
  add column effects_nonce bytea,
  add column effects_ciphertext bytea,
  add column effects_auth_tag bytea,
  add column effects_encryption_key bytea,
  add constraint verdict_effects_bundle_check check (
    (effects_nonce is null and effects_ciphertext is null and effects_auth_tag is null and effects_encryption_key is null)
    or
    (effects_nonce is not null and effects_ciphertext is not null and effects_auth_tag is not null and effects_encryption_key is not null)
  );

do $$
declare
  constraint_name text;
begin
  for constraint_name in
    select conname
    from pg_constraint
    where conrelid = 'notifications'::regclass
      and contype = 'c'
      and pg_get_constraintdef(oid) ilike '%route_type%'
  loop
    execute format('alter table notifications drop constraint %I', constraint_name);
  end loop;
end
$$;

alter table notifications
  add constraint notifications_route_type_check
  check (route_type in ('duel', 'profile', 'post', 'challenge', 'battle', 'moderation', 'ceremony'));
