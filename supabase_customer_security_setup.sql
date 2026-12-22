-- HAMRO BAZAR: customer account + private citizenship storage + admin-only review
-- Supabase SQL Editor मा यो फाइल एकपटक पूरा Run गर्नुहोस्।
create table if not exists public.customer_profiles (
 user_id uuid primary key references auth.users(id) on delete cascade,
 full_name text, phone text, date_of_birth date, profile_photo_path text, address text, citizenship_number text,
 citizenship_front_path text, citizenship_back_path text,
 consent_at timestamptz, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
alter table public.customer_profiles enable row level security;
drop policy if exists customer_read_own_profile on public.customer_profiles;
create policy customer_read_own_profile on public.customer_profiles for select to authenticated using (auth.uid() = user_id);
drop policy if exists customer_insert_own_profile on public.customer_profiles;
create policy customer_insert_own_profile on public.customer_profiles for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists customer_update_own_profile on public.customer_profiles;
create policy customer_update_own_profile on public.customer_profiles for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists admin_read_all_customer_profiles on public.customer_profiles;
create policy admin_read_all_customer_profiles on public.customer_profiles for select to authenticated using (auth.uid() = 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid);
drop policy if exists admin_update_customer_profiles on public.customer_profiles;
create policy admin_update_customer_profiles on public.customer_profiles for update to authenticated using (auth.uid() = 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid) with check (auth.uid() = 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid);

insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types) values ('customer-identity','customer-identity',false,5242880,array['image/jpeg','image/png','image/webp']) on conflict (id) do update set public=false,file_size_limit=5242880,allowed_mime_types=array['image/jpeg','image/png','image/webp'];
drop policy if exists customer_identity_upload_own on storage.objects;
create policy customer_identity_upload_own on storage.objects for insert to authenticated with check (bucket_id='customer-identity' and (storage.foldername(name))[1]=auth.uid()::text);
drop policy if exists customer_identity_read_own on storage.objects;
create policy customer_identity_read_own on storage.objects for select to authenticated using (bucket_id='customer-identity' and (storage.foldername(name))[1]=auth.uid()::text);
drop policy if exists customer_identity_update_own on storage.objects;
create policy customer_identity_update_own on storage.objects for update to authenticated using (bucket_id='customer-identity' and (storage.foldername(name))[1]=auth.uid()::text) with check (bucket_id='customer-identity' and (storage.foldername(name))[1]=auth.uid()::text);
drop policy if exists customer_identity_delete_own on storage.objects;
create policy customer_identity_delete_own on storage.objects for delete to authenticated using (bucket_id='customer-identity' and (storage.foldername(name))[1]=auth.uid()::text);
drop policy if exists admin_customer_identity_read on storage.objects;
create policy admin_customer_identity_read on storage.objects for select to authenticated using (bucket_id='customer-identity' and auth.uid()='ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid);
