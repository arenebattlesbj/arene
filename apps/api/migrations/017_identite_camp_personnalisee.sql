alter table profiles
  add column camp_name text check (
    camp_name is null or length(trim(camp_name)) between 1 and 30
  ),
  add column camp_color_id text check (
    camp_color_id is null or camp_color_id in (
      'lagoon', 'electric_blue', 'jade', 'violet', 'rose', 'coral', 'turquoise', 'citron'
    )
  );

alter table duel_candidates
  add column camp_name text check (
    camp_name is null or length(trim(camp_name)) between 1 and 30
  ),
  add column camp_color_id text check (
    camp_color_id is null or camp_color_id in (
      'lagoon', 'electric_blue', 'jade', 'violet', 'rose', 'coral', 'turquoise', 'citron'
    )
  );

update duel_candidates dc
set camp_name = coalesce(p.camp_name, 'Camp ' || u.pseudo),
    camp_color_id = coalesce(
      p.camp_color_id,
      case dc.side when 'A' then 'lagoon' else 'electric_blue' end
    )
from users u
left join profiles p on p.user_id = u.id
where u.id = dc.creator_id;
