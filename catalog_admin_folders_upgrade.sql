-- HAMRO BAZAR 2: SAFE ADDITIVE CATALOG FIELDS
-- Adds nullable fields only. No rows are deleted, truncated, recreated, or rewritten.
-- Does not modify any Row Level Security policy.
begin;
alter table public.products add column if not exists company text;
alter table public.products add column if not exists series text;
create index if not exists products_category_company_series_idx on public.products(category, company, series);
notify pgrst, 'reload schema';
commit;
