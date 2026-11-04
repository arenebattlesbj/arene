do $$
declare constraint_name text;
begin
  for constraint_name in
    select conname from pg_constraint
    where conrelid = 'notifications'::regclass
      and pg_get_constraintdef(oid) ilike '%route_type%' loop
    execute format('alter table notifications drop constraint %I', constraint_name);
  end loop;
end $$;

alter table notifications
  add constraint notifications_route_type_check
  check (route_type in ('duel', 'profile', 'post', 'challenge', 'battle', 'moderation', 'story', 'ceremony'));