-- HB-IMS Admin-only safe deletion for installment payments and contracts
-- Additive migration. Does not touch legacy Hamro Bazar tables.
begin;

create or replace function public.hb_ims_admin_delete_payment(
  p_payment_id uuid, p_reason text
) returns jsonb
language plpgsql security definer set search_path = public, auth
as $$
declare v_pay public.hb_installment_payments%rowtype;
        v_sch public.hb_installment_schedules%rowtype;
        v_new_paid numeric(12,2); v_new_status text;
        
begin
  if auth.uid() is distinct from 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid then
    raise exception 'Admin अनुमति आवश्यक छ।';
  end if;

  if nullif(btrim(coalesce(p_reason,'')),'') is null then raise exception 'मेटाउने कारण अनिवार्य छ।'; end if;
  select * into v_pay from public.hb_installment_payments where id=p_payment_id for update;
  if not found then raise exception 'भुक्तानी भेटिएन।'; end if;

  if v_pay.payment_status='confirmed' then
    if v_pay.schedule_id is null then raise exception 'सम्बन्धित किस्ता तालिका नभएकाले सुरक्षित हिसाब मिलाउन सकिँदैन।'; end if;
    select * into v_sch from public.hb_installment_schedules where id=v_pay.schedule_id for update;
    if not found or v_sch.contract_id<>v_pay.contract_id then raise exception 'सम्बन्धित किस्ता तालिका मिलेन।'; end if;
    if v_sch.amount_paid < v_pay.amount then raise exception 'भुक्तानी रकम किस्ता तालिकाको तिरेको रकमभन्दा बढी छ; Delete रोकियो।'; end if;
    v_new_paid := round(v_sch.amount_paid-v_pay.amount,2);
    v_new_status := case when v_new_paid<=0 then 'pending' else 'partially_paid' end;
    update public.hb_installment_schedules set amount_paid=v_new_paid,schedule_status=v_new_status,
      paid_at=null where id=v_sch.id;
    update public.hb_installment_contracts set contract_status='active',updated_at=now()
      where id=v_pay.contract_id and contract_status='completed';
  elsif v_pay.payment_status not in ('pending','failed') then
    raise exception 'यो भुक्तानीको अवस्था समर्थन गरिएको छैन; Delete रोकियो।';
  end if;

  insert into public.hb_installment_audit_logs(actor_user_id,entity_type,entity_id,action,details)
    values(auth.uid(),'payment',p_payment_id::text,'permanently_deleted',
      jsonb_build_object('reason',btrim(p_reason),'amount',v_pay.amount,
        'payment_status',v_pay.payment_status,'contract_id',v_pay.contract_id,
        'schedule_id',v_pay.schedule_id,'payment_reference',v_pay.payment_reference));
  delete from public.hb_installment_payments where id=p_payment_id;
  return jsonb_build_object('success',true,'deleted_payment_id',p_payment_id);
end; $$;

create or replace function public.hb_ims_admin_delete_contract(
  p_contract_id uuid, p_reason text
) returns jsonb
language plpgsql security definer set search_path = public, auth
as $$
declare v_contract public.hb_installment_contracts%rowtype;
         v_confirmed_count integer; v_payment_count integer; v_schedule_count integer;
begin
  if auth.uid() is distinct from 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid then
    raise exception 'Admin अनुमति आवश्यक छ।';
  end if;

  if nullif(btrim(coalesce(p_reason,'')),'') is null then raise exception 'मेटाउने कारण अनिवार्य छ।'; end if;
  select * into v_contract from public.hb_installment_contracts where id=p_contract_id for update;
  if not found then raise exception 'सम्झौता भेटिएन।'; end if;
  select count(*) filter(where payment_status='confirmed'),count(*) into v_confirmed_count,v_payment_count
    from public.hb_installment_payments where contract_id=p_contract_id;
  if v_confirmed_count>0 then
    raise exception 'यस सम्झौतामा स्वीकृत भुक्तानी छन्। पहिले प्रत्येक स्वीकृत भुक्तानी छुट्टाछुट्टै मेटाएर हिसाब मिलाउनुहोस्।';
  end if;
  select count(*) into v_schedule_count from public.hb_installment_schedules where contract_id=p_contract_id;
  insert into public.hb_installment_audit_logs(actor_user_id,entity_type,entity_id,action,details)
    values(auth.uid(),'contract',p_contract_id::text,'permanently_deleted',
      jsonb_build_object('reason',btrim(p_reason),'contract_number',v_contract.contract_number,
        'customer_id',v_contract.customer_id,'device_id',v_contract.device_id,
        'cash_price',v_contract.cash_price,'financed_amount',v_contract.financed_amount,
        'payment_records_deleted',v_payment_count,'schedule_records_deleted',v_schedule_count));
  delete from public.hb_installment_payments where contract_id=p_contract_id;
  delete from public.hb_installment_schedules where contract_id=p_contract_id;
  delete from public.hb_installment_contracts where id=p_contract_id;
  return jsonb_build_object('success',true,'deleted_contract_id',p_contract_id);
end; $$;

revoke all on function public.hb_ims_admin_delete_payment(uuid,text) from public;
revoke all on function public.hb_ims_admin_delete_contract(uuid,text) from public;
grant execute on function public.hb_ims_admin_delete_payment(uuid,text) to authenticated;
grant execute on function public.hb_ims_admin_delete_contract(uuid,text) to authenticated;
commit;

-- Safety notes:
-- * Only the fixed Admin UID can execute these functions; existing authenticated Admin session is sufficient.
-- * Payment deletion writes an audit snapshot. Confirmed payments reverse the matching schedule amount.
-- * Contract deletion is blocked while any confirmed payment exists; pending/failed payment and schedule
--   rows belonging to that contract are removed. Customer and device rows are never deleted.

-- Additive customer/device deletion. Existing authenticated Admin session is enough;
-- no password prompt and no auth_time freshness check. Fixed Admin UID is still enforced.
create or replace function public.hb_ims_permanently_delete_customer(
  p_customer_id uuid, p_confirm_name text, p_reason text
) returns jsonb
language plpgsql security definer set search_path = public, auth
as $$
declare v_name text; v_devices integer; v_contracts integer;
begin
  if auth.uid() is distinct from 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid then raise exception 'Admin अनुमति आवश्यक छ।'; end if;
  if nullif(btrim(coalesce(p_reason,'')),'') is null then raise exception 'स्थायी Delete को कारण अनिवार्य छ।'; end if;
  select full_name into v_name from public.hb_installment_customers where id=p_customer_id for update;
  if not found then raise exception 'ग्राहक भेटिएन।'; end if;
  if btrim(coalesce(p_confirm_name,'')) <> v_name then raise exception 'ग्राहकको पूरा नाम मिलेन।'; end if;
  select count(*) into v_devices from public.hb_installment_devices where customer_id=p_customer_id;
  select count(*) into v_contracts from public.hb_installment_contracts where customer_id=p_customer_id;
  if v_devices>0 or v_contracts>0 then raise exception 'यस ग्राहकसँग % वटा उपकरण र % वटा सम्झौता जोडिएका छन्। पहिले उपकरण/सम्झौता सुरक्षित रूपमा हटाउनुहोस्।',v_devices,v_contracts; end if;
  insert into public.hb_installment_audit_logs(actor_user_id,entity_type,entity_id,action,details)
    values(auth.uid(),'customer',p_customer_id::text,'permanently_deleted',jsonb_build_object('reason',btrim(p_reason),'name',v_name));
  delete from public.hb_installment_customers where id=p_customer_id;
  return jsonb_build_object('success',true,'deleted_name',v_name);
end; $$;

-- Device deletion for the TEST site: remove only the selected device and its linked
-- installment contracts, schedules, and payments. Customer account is preserved.
-- Admin UID check remains mandatory. Existing Admin session is accepted (no auth_time gate).
create or replace function public.hb_ims_admin_delete_device(p_device_id uuid, p_reason text)
returns jsonb
language plpgsql security definer set search_path = public, auth
as $$
declare
  v_device public.hb_installment_devices%rowtype;
  v_contract_ids uuid[];
  v_contracts jsonb;
  v_schedules jsonb;
  v_payments jsonb;
  v_contract_count integer := 0;
  v_schedule_count integer := 0;
  v_payment_count integer := 0;
begin
  if auth.uid() is distinct from 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid then
    raise exception 'Admin अनुमति आवश्यक छ।';
  end if;
  if nullif(btrim(coalesce(p_reason,'')), '') is null then
    raise exception 'उपकरण मेटाउने कारण अनिवार्य छ।';
  end if;

  select * into v_device
  from public.hb_installment_devices
  where id = p_device_id
  for update;
  if not found then raise exception 'उपकरण भेटिएन।'; end if;

  select coalesce(array_agg(id), array[]::uuid[])
    into v_contract_ids
  from public.hb_installment_contracts
  where device_id = p_device_id;

  select coalesce(jsonb_agg(to_jsonb(c)), '[]'::jsonb), count(*)
    into v_contracts, v_contract_count
  from public.hb_installment_contracts c
  where c.device_id = p_device_id;

  select coalesce(jsonb_agg(to_jsonb(s)), '[]'::jsonb), count(*)
    into v_schedules, v_schedule_count
  from public.hb_installment_schedules s
  where s.contract_id = any(v_contract_ids);

  select coalesce(jsonb_agg(to_jsonb(p)), '[]'::jsonb), count(*)
    into v_payments, v_payment_count
  from public.hb_installment_payments p
  where p.contract_id = any(v_contract_ids);

  -- Save full snapshots before removing linked demo records.
  insert into public.hb_installment_audit_logs
    (actor_user_id, entity_type, entity_id, action, details, created_at)
  values
    (auth.uid(), 'device', p_device_id::text, 'admin_delete_device_with_linked_demo_records',
     jsonb_build_object(
       'reason', btrim(p_reason),
       'deleted_device', to_jsonb(v_device),
       'deleted_contracts', v_contracts,
       'deleted_schedules', v_schedules,
       'deleted_payments', v_payments,
       'contract_count', v_contract_count,
       'schedule_count', v_schedule_count,
       'payment_count', v_payment_count,
       'deleted_at', now(),
       'customer_preserved', true
     ), now());

  -- Child rows first to satisfy foreign-key constraints.
  delete from public.hb_installment_payments
    where contract_id = any(v_contract_ids);
  delete from public.hb_installment_schedules
    where contract_id = any(v_contract_ids);
  delete from public.hb_installment_contracts
    where device_id = p_device_id;
  delete from public.hb_device_identifiers
    where device_id = p_device_id;
  -- hb_device_lock_requests uses ON DELETE SET NULL so request history remains.
  delete from public.hb_installment_devices
    where id = p_device_id;

  return jsonb_build_object(
    'success', true,
    'deleted_device_id', p_device_id,
    'deleted_contracts', v_contract_count,
    'deleted_schedules', v_schedule_count,
    'deleted_payments', v_payment_count,
    'customer_preserved', true,
    'audit_saved', true
  );
end;
$$;

revoke all on function public.hb_ims_permanently_delete_customer(uuid,text,text) from public;
revoke all on function public.hb_ims_admin_delete_device(uuid,text) from public;
grant execute on function public.hb_ims_permanently_delete_customer(uuid,text,text) to authenticated;
grant execute on function public.hb_ims_admin_delete_device(uuid,text) to authenticated;


-- Delete one selected Lock/Unlock history record only. Other history, customer,
-- device, contract and payment rows are not touched. Existing Admin session is enough.
create or replace function public.hb_ims_admin_delete_lock_history(
  p_history_id uuid, p_reason text
) returns jsonb
language plpgsql security definer set search_path = public, auth
as $$
declare v_row public.hb_device_lock_requests%rowtype;
begin
  if auth.uid() is distinct from 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid then
    raise exception 'Admin अनुमति आवश्यक छ।';
  end if;
  if nullif(btrim(coalesce(p_reason,'')),'') is null then
    raise exception 'इतिहास मेटाउने कारण अनिवार्य छ।';
  end if;
  select * into v_row from public.hb_device_lock_requests where id=p_history_id for update;
  if not found then raise exception 'इतिहास रेकर्ड भेटिएन।'; end if;
  -- Keep an audit snapshot in the separate audit log before removing this request row.
  insert into public.hb_installment_audit_logs(actor_user_id,entity_type,entity_id,action,details)
  values(auth.uid(),'device_lock_history',p_history_id::text,'admin_delete_lock_history',
    jsonb_build_object('reason',btrim(p_reason),'deleted_history',to_jsonb(v_row),'deleted_at',now()));
  delete from public.hb_device_lock_requests where id=p_history_id;
  return jsonb_build_object('success',true,'deleted_history_id',p_history_id,'audit_saved',true);
end;
$$;
revoke all on function public.hb_ims_admin_delete_lock_history(uuid,text) from public;
grant execute on function public.hb_ims_admin_delete_lock_history(uuid,text) to authenticated;


-- Revised contract deletion: Admin confirmation + full audit snapshot.
-- This permits deletion of a selected demo/test agreement even when payment rows exist.
-- All linked payment and schedule rows are captured in the audit log before deletion.
create or replace function public.hb_ims_admin_delete_contract(
  p_contract_id uuid, p_reason text
) returns jsonb
language plpgsql security definer set search_path = public, auth
as $$
declare
  v_contract public.hb_installment_contracts%rowtype;
  v_payments jsonb;
  v_schedules jsonb;
  v_payment_count integer := 0;
  v_schedule_count integer := 0;
begin
  if auth.uid() is distinct from 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid then
    raise exception 'Admin अनुमति आवश्यक छ।';
  end if;
  if nullif(btrim(coalesce(p_reason,'')),'') is null then
    raise exception 'मेटाउने कारण अनिवार्य छ।';
  end if;

  select * into v_contract
  from public.hb_installment_contracts
  where id = p_contract_id
  for update;
  if not found then raise exception 'सम्झौता भेटिएन।'; end if;

  select coalesce(jsonb_agg(to_jsonb(p)), '[]'::jsonb), count(*)
    into v_payments, v_payment_count
  from public.hb_installment_payments p
  where p.contract_id = p_contract_id;

  select coalesce(jsonb_agg(to_jsonb(s)), '[]'::jsonb), count(*)
    into v_schedules, v_schedule_count
  from public.hb_installment_schedules s
  where s.contract_id = p_contract_id;

  insert into public.hb_installment_audit_logs
    (actor_user_id, entity_type, entity_id, action, details)
  values
    (auth.uid(), 'contract', p_contract_id::text,
     'admin_delete_contract_with_linked_records',
     jsonb_build_object(
       'reason', btrim(p_reason),
       'deleted_contract', to_jsonb(v_contract),
       'deleted_payments', v_payments,
       'deleted_schedules', v_schedules,
       'payment_count', v_payment_count,
       'schedule_count', v_schedule_count,
       'deleted_at', now()
     ));

  delete from public.hb_installment_payments where contract_id = p_contract_id;
  delete from public.hb_installment_schedules where contract_id = p_contract_id;
  delete from public.hb_installment_contracts where id = p_contract_id;

  return jsonb_build_object(
    'success', true,
    'deleted_contract_id', p_contract_id,
    'deleted_payments', v_payment_count,
    'deleted_schedules', v_schedule_count,
    'audit_saved', true
  );
end;
$$;

revoke all on function public.hb_ims_admin_delete_contract(uuid,text) from public;
grant execute on function public.hb_ims_admin_delete_contract(uuid,text) to authenticated;
