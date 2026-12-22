-- HAMRO BAZAR | HB-IMS Admin Security + Archive + Payment Approval
-- ADDITIVE ONLY: touches HB-IMS tables only. Does not modify legacy Hamro Bazar tables.
-- Admin UID confirmed by owner: ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be
begin;

alter table public.hb_installment_customers
  add column if not exists is_archived boolean not null default false,
  add column if not exists archived_at timestamptz,
  add column if not exists archived_by uuid references auth.users(id),
  add column if not exists archive_reason text;

alter table public.hb_installment_payments
  add column if not exists reviewed_by uuid references auth.users(id),
  add column if not exists reviewed_at timestamptz,
  add column if not exists review_reason text;

create index if not exists hb_installment_customers_archive_idx
  on public.hb_installment_customers(is_archived, created_at desc);
create index if not exists hb_installment_payments_review_idx
  on public.hb_installment_payments(payment_status, created_at desc);

-- Archive/restore is Admin-only. Customers with any unfinished contract cannot be archived.
create or replace function public.hb_ims_set_customer_archive(
  p_customer_id uuid, p_archive boolean, p_reason text
) returns jsonb
language plpgsql security definer set search_path = public, auth
as $$
declare v_name text; v_open_count integer;
begin
  if auth.uid() is distinct from 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid then
    raise exception 'Admin अनुमति आवश्यक छ।';
  end if;
  if nullif(btrim(coalesce(p_reason,'')),'') is null then raise exception 'कारण लेख्नुहोस्।'; end if;
  select full_name into v_name from public.hb_installment_customers where id=p_customer_id for update;
  if not found then raise exception 'ग्राहक भेटिएन।'; end if;
  if p_archive then
    select count(*) into v_open_count from public.hb_installment_contracts
      where customer_id=p_customer_id and contract_status not in ('completed','cancelled');
    if v_open_count > 0 then raise exception 'खुला/बाँकी किस्ता सम्झौता भएकाले Archive गर्न मिल्दैन।'; end if;
    update public.hb_installment_customers set is_archived=true, archived_at=now(), archived_by=auth.uid(), archive_reason=btrim(p_reason), updated_at=now() where id=p_customer_id;
    insert into public.hb_installment_audit_logs(actor_user_id,entity_type,entity_id,action,details)
      values(auth.uid(),'customer',p_customer_id::text,'archived',jsonb_build_object('reason',btrim(p_reason),'name',v_name));
  else
    update public.hb_installment_customers set is_archived=false, archived_at=null, archived_by=null, archive_reason=null, updated_at=now() where id=p_customer_id;
    insert into public.hb_installment_audit_logs(actor_user_id,entity_type,entity_id,action,details)
      values(auth.uid(),'customer',p_customer_id::text,'restored',jsonb_build_object('reason',btrim(p_reason),'name',v_name));
  end if;
  return jsonb_build_object('success',true,'customer_name',v_name,'archived',p_archive);
end; $$;

-- Permanent deletion is deliberately limited to a customer with no device/contract/payment history.
-- Requires a fresh sign-in (auth_time within 10 minutes), exact name confirmation and a reason.
create or replace function public.hb_ims_permanently_delete_customer(
  p_customer_id uuid, p_confirm_name text, p_reason text
) returns jsonb
language plpgsql security definer set search_path = public, auth
as $$
declare v_name text; v_auth_time bigint; v_deps integer;
begin
  if auth.uid() is distinct from 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid then
    raise exception 'Admin अनुमति आवश्यक छ।';
  end if;
  v_auth_time := nullif(auth.jwt()->>'auth_time','')::bigint;
  if v_auth_time is null or extract(epoch from now())::bigint-v_auth_time > 600 then
    raise exception 'सुरक्षाका लागि फेरि Admin Login गर्नुहोस् र Delete पुनः प्रयास गर्नुहोस्।';
  end if;
  if nullif(btrim(coalesce(p_reason,'')),'') is null then raise exception 'स्थायी Delete को कारण अनिवार्य छ।'; end if;
  select full_name into v_name from public.hb_installment_customers where id=p_customer_id for update;
  if not found then raise exception 'ग्राहक भेटिएन।'; end if;
  if btrim(coalesce(p_confirm_name,'')) <> v_name then raise exception 'ग्राहकको पूरा नाम मिलेन।'; end if;
  select
    (select count(*) from public.hb_installment_devices where customer_id=p_customer_id) +
    (select count(*) from public.hb_installment_contracts where customer_id=p_customer_id)
    into v_deps;
  if v_deps > 0 then raise exception 'यस ग्राहकसँग उपकरण/सम्झौता इतिहास जोडिएको छ। इतिहास सुरक्षित राख्न स्थायी Delete रोकियो; Archive प्रयोग गर्नुहोस्।'; end if;
  insert into public.hb_installment_audit_logs(actor_user_id,entity_type,entity_id,action,details)
    values(auth.uid(),'customer',p_customer_id::text,'permanently_deleted',jsonb_build_object('reason',btrim(p_reason),'name',v_name));
  delete from public.hb_installment_customers where id=p_customer_id;
  return jsonb_build_object('success',true,'deleted_name',v_name);
end; $$;

-- Admin verifies actual funds received before approving. Schedule and payment update atomically.
create or replace function public.hb_ims_review_payment(
  p_payment_id uuid, p_approve boolean, p_reason text
) returns jsonb
language plpgsql security definer set search_path = public, auth
as $$
declare v_pay public.hb_installment_payments%rowtype; v_sch public.hb_installment_schedules%rowtype;
        v_new_paid numeric(12,2); v_new_status text; v_total_due numeric(12,2); v_total_paid numeric(12,2);
begin
  if auth.uid() is distinct from 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid then
    raise exception 'Admin अनुमति आवश्यक छ।';
  end if;
  if not p_approve and nullif(btrim(coalesce(p_reason,'')),'') is null then raise exception 'अस्वीकृतिको कारण अनिवार्य छ।'; end if;
  select * into v_pay from public.hb_installment_payments where id=p_payment_id for update;
  if not found then raise exception 'भुक्तानी भेटिएन।'; end if;
  if v_pay.payment_status <> 'pending' then raise exception 'यो भुक्तानी Pending अवस्थामा छैन।'; end if;
  if p_approve then
    if v_pay.schedule_id is null then raise exception 'किस्ता तालिका नजोडिएकाले स्वीकृत गर्न मिल्दैन।'; end if;
    select * into v_sch from public.hb_installment_schedules where id=v_pay.schedule_id for update;
    if not found or v_sch.contract_id <> v_pay.contract_id then raise exception 'किस्ता विवरण मिलेन।'; end if;
    if v_sch.amount_paid + v_pay.amount > v_sch.amount_due then raise exception 'स्वीकृत रकम बाँकी किस्ताभन्दा बढी हुन्छ।'; end if;
    v_new_paid := round(v_sch.amount_paid + v_pay.amount,2);
    v_new_status := case when v_new_paid >= v_sch.amount_due then 'paid' else 'partially_paid' end;
    update public.hb_installment_schedules set amount_paid=v_new_paid, schedule_status=v_new_status,
      paid_at=case when v_new_status='paid' then now() else null end where id=v_sch.id;
    update public.hb_installment_payments set payment_status='confirmed', reviewed_by=auth.uid(), reviewed_at=now(), review_reason=null, received_at=coalesce(received_at,now()) where id=p_payment_id;
    select coalesce(sum(amount_due),0), coalesce(sum(amount_paid),0) into v_total_due,v_total_paid
      from public.hb_installment_schedules where contract_id=v_pay.contract_id;
    if v_total_due > 0 and v_total_paid >= v_total_due then
      update public.hb_installment_contracts set contract_status='completed', updated_at=now() where id=v_pay.contract_id;
    end if;
    insert into public.hb_installment_audit_logs(actor_user_id,entity_type,entity_id,action,details)
      values(auth.uid(),'payment',p_payment_id::text,'approved',jsonb_build_object('amount',v_pay.amount,'schedule_id',v_pay.schedule_id,'reason',coalesce(p_reason,'बैंक/Wallet रकम जाँच गरी स्वीकृत')));
  else
    update public.hb_installment_payments set payment_status='failed', reviewed_by=auth.uid(), reviewed_at=now(), review_reason=btrim(p_reason), notes=concat_ws(E'\n',notes,'अस्वीकृत: '||btrim(p_reason)) where id=p_payment_id;
    insert into public.hb_installment_audit_logs(actor_user_id,entity_type,entity_id,action,details)
      values(auth.uid(),'payment',p_payment_id::text,'rejected',jsonb_build_object('amount',v_pay.amount,'reason',btrim(p_reason)));
  end if;
  return jsonb_build_object('success',true,'status',case when p_approve then 'confirmed' else 'failed' end);
end; $$;

revoke all on function public.hb_ims_set_customer_archive(uuid,boolean,text) from public;
revoke all on function public.hb_ims_permanently_delete_customer(uuid,text,text) from public;
revoke all on function public.hb_ims_review_payment(uuid,boolean,text) from public;
grant execute on function public.hb_ims_set_customer_archive(uuid,boolean,text) to authenticated;
grant execute on function public.hb_ims_permanently_delete_customer(uuid,text,text) to authenticated;
grant execute on function public.hb_ims_review_payment(uuid,boolean,text) to authenticated;

commit;

-- Notes:
-- * Customer archive/delete and payment review are enforced server-side by the fixed Admin UID.
-- * Permanent delete intentionally refuses customers with device/contract history; archive instead.
-- * Payment approval only updates installment balances after Admin approval.
-- * This migration does not touch legacy customers, orders, KYC, products or Lucky Spin tables.
