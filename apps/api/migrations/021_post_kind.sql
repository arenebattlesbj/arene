alter table posts
  add column kind text not null default 'normal'
  check (kind in ('normal', 'avatar_update', 'cover_update'));
