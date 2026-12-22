-- HAMRO BAZAR: पूर्ण Admin KYC व्यवस्थापन (Migration)
-- Supabase Dashboard > SQL Editor मा यो फाइलको सम्पूर्ण SQL एकपटक Run गर्नुहोस्।
-- Admin UID हालको साइटको ADMIN_UID सँग मिल्नुपर्छ।
begin;

alter table public.customer_profiles
  add column if not exists kyc_status text not null default 'pending',
  add column if not exists kyc_rejection_reason text,
  add column if not exists kyc_verified_at timestamptz,
  add column if not exists kyc_verified_by uuid references auth.users(id);

update public.customer_profiles
set kyc_status='pending'
where kyc_status is null or kyc_status not in ('pending','verified','rejected');

alter table public.customer_profiles
  drop constraint if exists customer_profiles_kyc_status_check;
alter table public.customer_profiles
  add constraint customer_profiles_kyc_status_check
  check (kyc_status in ('pending','verified','rejected'));

alter table public.customer_profiles enable row level security;

drop policy if exists customer_read_own_profile on public.customer_profiles;
create policy customer_read_own_profile on public.customer_profiles
for select to authenticated using (auth.uid() = user_id);

drop policy if exists customer_insert_own_profile on public.customer_profiles;
create policy customer_insert_own_profile on public.customer_profiles
for insert to authenticated with check (
  auth.uid() = user_id
  and coalesce(kyc_status,'pending') = 'pending'
  and kyc_rejection_reason is null
  and kyc_verified_at is null
  and kyc_verified_by is null
);

drop policy if exists customer_update_own_profile on public.customer_profiles;
create policy customer_update_own_profile on public.customer_profiles
for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists admin_read_all_customer_profiles on public.customer_profiles;
create policy admin_read_all_customer_profiles on public.customer_profiles
for select to authenticated using (auth.uid() = 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid);

drop policy if exists admin_update_customer_profiles on public.customer_profiles;
create policy admin_update_customer_profiles on public.customer_profiles
for update to authenticated
using (auth.uid() = 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid)
with check (auth.uid() = 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid);

-- ग्राहकले आफ्नै KYC विवरण सम्पादन गर्न सक्छन्, तर Admin verification fields परिवर्तन गर्न पाउँदैनन्।
create or replace function public.guard_customer_kyc_admin_fields()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is distinct from 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid then
    if tg_op = 'INSERT' then
      new.kyc_status := 'pending';
      new.kyc_rejection_reason := null;
      new.kyc_verified_at := null;
      new.kyc_verified_by := null;
    else
      if new.kyc_status is distinct from old.kyc_status
        or new.kyc_rejection_reason is distinct from old.kyc_rejection_reason
        or new.kyc_verified_at is distinct from old.kyc_verified_at
        or new.kyc_verified_by is distinct from old.kyc_verified_by then
        raise exception 'KYC verification fields can only be changed by Admin';
      end if;
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists customer_profiles_guard_kyc_admin_fields on public.customer_profiles;
create trigger customer_profiles_guard_kyc_admin_fields
before insert or update on public.customer_profiles
for each row execute function public.guard_customer_kyc_admin_fields();

-- KYC फोटो निजी bucket मा नै रहन्छ; ग्राहकले आफ्नै folder मात्र पढ्न/अपलोड गर्न सक्छन्।
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('customer-identity','customer-identity',false,5242880,array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public=false,file_size_limit=5242880,
allowed_mime_types=array['image/jpeg','image/png','image/webp'];

drop policy if exists customer_identity_upload_own on storage.objects;
create policy customer_identity_upload_own on storage.objects
for insert to authenticated with check (
 bucket_id='customer-identity' and (storage.foldername(name))[1]=auth.uid()::text
);
drop policy if exists customer_identity_read_own on storage.objects;
create policy customer_identity_read_own on storage.objects
for select to authenticated using (
 bucket_id='customer-identity' and (
   (storage.foldername(name))[1]=auth.uid()::text
   or auth.uid()='ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid
 )
);
drop policy if exists admin_customer_identity_read on storage.objects;
-- माथिको customer_identity_read_own policy मा Admin पहुँच समेटिएको छ।
drop policy if exists customer_identity_update_own on storage.objects;
create policy customer_identity_update_own on storage.objects
for update to authenticated using (
 bucket_id='customer-identity' and (storage.foldername(name))[1]=auth.uid()::text
) with check (
 bucket_id='customer-identity' and (storage.foldername(name))[1]=auth.uid()::text
);
drop policy if exists customer_identity_delete_own on storage.objects;
create policy customer_identity_delete_own on storage.objects
for delete to authenticated using (
 bucket_id='customer-identity' and (storage.foldername(name))[1]=auth.uid()::text
);

notify pgrst, 'reload schema';
commit;
