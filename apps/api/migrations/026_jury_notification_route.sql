alter table notifications drop constraint notifications_route_type_check;

alter table notifications
  add constraint notifications_route_type_check
  check (route_type in (
    'duel', 'profile', 'post', 'challenge', 'battle', 'moderation', 'story',
    'ceremony', 'verdict_today', 'creator_challenge', 'jury_invitation'
  ));
