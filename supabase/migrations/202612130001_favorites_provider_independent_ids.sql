-- Ultimate Stream: remove legacy media-provider naming from watchlist identifiers.
-- Safe for existing installations: preserves all rows and existing item_key values.
do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'app_favorites' and column_name = 'rating_key'
  ) and not exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'app_favorites' and column_name = 'item_id'
  ) then
    alter table public.app_favorites rename column rating_key to item_id;
  end if;
end $$;
