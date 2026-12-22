-- HAMRO BAZAR 2: Admin KYC record delete support
-- Supabase Dashboard > SQL Editor मा यो migration एकपटक Run गर्नुहोस्।
-- यसले KYC हटाउँछ; ग्राहकको Auth/Login खाता, अर्डर र बिक्री रेकर्ड हटाउँदैन।

begin;

alter table public.customer_profiles
  drop constraint if exists customer_profiles_kyc_status_check;

alter table public.customer_profiles
  add constraint customer_profiles_kyc_status_check
  check (kyc_status in ('pending','verified','rejected','deleted'));

-- Admin ले customer-identity private bucket बाट KYC फोटो हटाउन पाउने।
drop policy if exists admin_delete_customer_identity on storage.objects;
create policy admin_delete_customer_identity
for delete to authenticated
using (
  bucket_id = 'customer-identity'
  and auth.uid() = 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid
);

notify pgrst, 'reload schema';
commit;
