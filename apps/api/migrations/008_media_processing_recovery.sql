alter table media_assets
  add column processing_lease_until timestamptz,
  add column processing_lease_token uuid,
  add column source_delete_after timestamptz;

update media_assets
set processing_lease_until = now()
where status = 'processing';

create index media_assets_processing_lease
  on media_assets (processing_lease_until)
  where status = 'processing';

create index media_assets_source_cleanup
  on media_assets (source_delete_after)
  where status = 'ready' and source_key is not null;
