create table feed_post_views (
  user_id uuid not null references users (id) on delete cascade,
  post_id uuid not null references posts (id) on delete cascade,
  viewed_at timestamptz not null default now(),
  primary key (user_id, post_id)
);

create index feed_post_views_user_viewed on feed_post_views (user_id, viewed_at desc);
