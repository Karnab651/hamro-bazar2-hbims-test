-- HAMRO BAZAR additive migration: Admin-only deletion and KYC image management.
-- Does not drop tables or delete existing rows.
begin;

-- Admin can delete old order/bill and Lucky Draw rows. Customers cannot.
drop policy if exists admin_delete_customer_orders on public.customer_orders;
create policy admin_delete_customer_orders on public.customer_orders
  for delete to authenticated
  using (auth.uid() = 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid);

drop policy if exists admin_delete_lucky_spin_records on public.lucky_spin_records;
create policy admin_delete_lucky_spin_records on public.lucky_spin_records
  for delete to authenticated
  using (auth.uid() = 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid);

grant delete on public.customer_orders, public.lucky_spin_records to authenticated;

-- Permit the configured Admin to upload replacement KYC/profile images into
-- the customer's own folder. Bucket remains PRIVATE; read access remains governed
-- by the existing customer/Admin SELECT policies.
drop policy if exists admin_upload_customer_identity on storage.objects;
create policy admin_upload_customer_identity on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'customer-identity'
    and auth.uid() = 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid
  );

notify pgrst, 'reload schema';
commit;
