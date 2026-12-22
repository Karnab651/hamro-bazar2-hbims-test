-- HAMRO BAZAR: shared Lucky Spin prize configuration
-- SAFE / additive migration: creates one new table only; does not update or delete existing tables/rows.
create table if not exists public.lucky_spin_prize_settings (
  id integer primary key check (id = 1),
  prizes jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.lucky_spin_prize_settings enable row level security;

drop policy if exists "Lucky Spin prizes are readable by everyone" on public.lucky_spin_prize_settings;
create policy "Lucky Spin prizes are readable by everyone"
  on public.lucky_spin_prize_settings for select
  to anon, authenticated
  using (true);

drop policy if exists "Only site admin can insert Lucky Spin prizes" on public.lucky_spin_prize_settings;
create policy "Only site admin can insert Lucky Spin prizes"
  on public.lucky_spin_prize_settings for insert
  to authenticated
  with check (auth.uid() = 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid);

drop policy if exists "Only site admin can update Lucky Spin prizes" on public.lucky_spin_prize_settings;
create policy "Only site admin can update Lucky Spin prizes"
  on public.lucky_spin_prize_settings for update
  to authenticated
  using (auth.uid() = 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid)
  with check (auth.uid() = 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid);

grant select on public.lucky_spin_prize_settings to anon, authenticated;
grant insert, update on public.lucky_spin_prize_settings to authenticated;
