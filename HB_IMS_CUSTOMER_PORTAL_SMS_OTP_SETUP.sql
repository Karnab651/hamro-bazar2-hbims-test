-- HB-IMS CUSTOMER INSTALLMENT PORTAL (TEST PROJECT FIRST)
-- Customers authenticate with Supabase Phone OTP. SMS provider must be configured in Supabase Auth.
-- Customer can view only their own contracts and submit PENDING payment requests.
-- Only the fixed Admin UID can approve/reject via the existing hb_ims_review_payment RPC.
begin;

create or replace function public.hb_ims_phone_digits(p text)
returns text language sql immutable as $$
  select regexp_replace(coalesce(p,''),'[^0-9]','','g');
$$;

create or replace function public.hb_ims_customer_portal_data()
returns jsonb language plpgsql security definer set search_path=public,auth as $$
declare v_phone text; v_digits text; v_customer public.hb_installment_customers%rowtype; v_count integer;
        v_contracts jsonb; v_schedules jsonb; v_payments jsonb;
begin
  if auth.uid() is null then raise exception 'ग्राहक Login आवश्यक छ।'; end if;
  select phone into v_phone from auth.users where id=auth.uid() and phone_confirmed_at is not null;
  if nullif(v_phone,'') is null then raise exception 'प्रमाणित मोबाइल OTP Login आवश्यक छ।'; end if;
  v_digits:=public.hb_ims_phone_digits(v_phone);
  -- Accept local 98xxxxxxxx and +97798xxxxxxxx formats, but never partial matching.
  select count(*) into v_count from public.hb_installment_customers c
   where public.hb_ims_phone_digits(c.phone)=v_digits
      or (length(v_digits)=13 and left(v_digits,3)='977' and public.hb_ims_phone_digits(c.phone)=substring(v_digits from 4))
      or (length(public.hb_ims_phone_digits(c.phone))=13 and left(public.hb_ims_phone_digits(c.phone),3)='977' and substring(public.hb_ims_phone_digits(c.phone) from 4)=v_digits);
  if v_count=0 then raise exception 'यो मोबाइल नम्बर HB-IMS मा दर्ता भएको ग्राहकसँग मिलेन। Admin लाई सम्पर्क गर्नुहोस्।'; end if;
  if v_count>1 then raise exception 'यो मोबाइल नम्बर एकभन्दा बढी ग्राहकमा दर्ता छ। Admin ले पहिले नम्बर सच्याउनुपर्छ।'; end if;
  select * into v_customer from public.hb_installment_customers c
   where public.hb_ims_phone_digits(c.phone)=v_digits
      or (length(v_digits)=13 and left(v_digits,3)='977' and public.hb_ims_phone_digits(c.phone)=substring(v_digits from 4))
      or (length(public.hb_ims_phone_digits(c.phone))=13 and left(public.hb_ims_phone_digits(c.phone),3)='977' and substring(public.hb_ims_phone_digits(c.phone) from 4)=v_digits)
   limit 1;
  if coalesce(v_customer.is_archived,false) then raise exception 'यो किस्ता ग्राहक खाता Archive गरिएको छ। Admin लाई सम्पर्क गर्नुहोस्।'; end if;
  select coalesce(jsonb_agg(to_jsonb(k) order by k.created_at desc),'[]'::jsonb) into v_contracts
    from public.hb_installment_contracts k where k.customer_id=v_customer.id;
  select coalesce(jsonb_agg(to_jsonb(s) order by s.due_date),'[]'::jsonb) into v_schedules
    from public.hb_installment_schedules s join public.hb_installment_contracts k on k.id=s.contract_id where k.customer_id=v_customer.id;
  select coalesce(jsonb_agg(to_jsonb(p) order by p.created_at desc),'[]'::jsonb) into v_payments
    from public.hb_installment_payments p join public.hb_installment_contracts k on k.id=p.contract_id where k.customer_id=v_customer.id;
  return jsonb_build_object('customer',jsonb_build_object('id',v_customer.id,'full_name',v_customer.full_name,'phone',v_customer.phone),
    'contracts',v_contracts,'schedules',v_schedules,'payments',v_payments);
end; $$;

create or replace function public.hb_ims_customer_submit_payment(
  p_schedule_id uuid, p_amount numeric, p_payment_channel text, p_payment_reference text default null, p_notes text default null
) returns jsonb language plpgsql security definer set search_path=public,auth as $$
declare v_data jsonb; v_customer_id uuid; v_contract_id uuid; v_sch public.hb_installment_schedules%rowtype; v_id uuid;
begin
  v_data:=public.hb_ims_customer_portal_data();
  v_customer_id:=(v_data->'customer'->>'id')::uuid;
  if p_amount is null or p_amount<=0 then raise exception 'सही भुक्तानी रकम राख्नुहोस्।'; end if;
  if p_payment_channel not in ('bank','wallet','other') then raise exception 'भुक्तानी माध्यम मिलेन।'; end if;
  select s.* into v_sch from public.hb_installment_schedules s join public.hb_installment_contracts k on k.id=s.contract_id
    where s.id=p_schedule_id and k.customer_id=v_customer_id for update of s;
  if not found then raise exception 'यो किस्ता तपाईंको खातामा भेटिएन।'; end if;
  if v_sch.schedule_status in ('paid','waived') then raise exception 'यो किस्ता पहिले नै चुक्ता भएको छ।'; end if;
  if p_amount > (v_sch.amount_due-v_sch.amount_paid) then raise exception 'भुक्तानी रकम बाँकी रकमभन्दा बढी भयो।'; end if;
  insert into public.hb_installment_payments(contract_id,schedule_id,amount,payment_channel,payment_reference,payment_status,recorded_by,notes)
   values(v_sch.contract_id,v_sch.id,round(p_amount,2),p_payment_channel,nullif(btrim(p_payment_reference),''),'pending',auth.uid(),nullif(btrim(p_notes),'')) returning id into v_id;
  return jsonb_build_object('success',true,'payment_id',v_id,'status','pending');
end; $$;

revoke all on function public.hb_ims_customer_portal_data() from public;
revoke all on function public.hb_ims_customer_submit_payment(uuid,numeric,text,text,text) from public;
grant execute on function public.hb_ims_customer_portal_data() to authenticated;
grant execute on function public.hb_ims_customer_submit_payment(uuid,numeric,text,text,text) to authenticated;
commit;
