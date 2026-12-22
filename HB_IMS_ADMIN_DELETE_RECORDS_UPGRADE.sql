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
