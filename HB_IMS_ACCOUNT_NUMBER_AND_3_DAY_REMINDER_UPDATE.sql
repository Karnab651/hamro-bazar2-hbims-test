-- HB-IMS additive migration: unique customer account number + 3-day due reminder view
-- Run ONLY after a database backup and schema review. This does not delete customer,
-- contract, schedule, payment, KYC, product, or order records.
begin;

alter table public.hb_installment_customers
  add column if not exists customer_account_no text;

update public.hb_installment_customers
set customer_account_no = 'HB-' || to_char(coalesce(created_at, now()), 'YYMM') || '-' ||
  upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8))
where customer_account_no is null or btrim(customer_account_no) = '';

create unique index if not exists hb_installment_customers_account_no_uidx
  on public.hb_installment_customers(customer_account_no);

alter table public.hb_installment_customers
  alter column customer_account_no set not null;

create or replace function public.hb_ims_assign_customer_account_no()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if new.customer_account_no is null or btrim(new.customer_account_no) = '' then
    new.customer_account_no := 'HB-' || to_char(now(), 'YYMM') || '-' ||
      upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8));
  end if;
  return new;
end;
$$;

drop trigger if exists hb_ims_customer_account_no_before_insert
  on public.hb_installment_customers;

create trigger hb_ims_customer_account_no_before_insert
before insert on public.hb_installment_customers
for each row execute function public.hb_ims_assign_customer_account_no();

-- Read-only view for the admin reminder list. It does not send SMS or push notifications.
create or replace view public.hb_ims_due_soon_reminders
with (security_invoker = true)
as
select
  s.id as schedule_id,
  s.contract_id,
  c.customer_id,
  cu.full_name,
  cu.phone,
  cu.customer_account_no,
  s.due_date,
  s.amount_due,
  s.amount_paid,
  greatest(coalesce(s.amount_due,0) - coalesce(s.amount_paid,0),0) as remaining_amount
from public.hb_installment_schedules s
join public.hb_installment_contracts c on c.id = s.contract_id
join public.hb_installment_customers cu on cu.id = c.customer_id
where s.due_date = current_date + 3
  and coalesce(s.amount_paid,0) < coalesce(s.amount_due,0);

commit;

-- IMPORTANT:
-- The website's Admin Panel can display the 3-day reminder list from loaded data.
-- Actual SMS / notification on a locked Android or Windows device requires a secure
-- scheduled backend (e.g. Supabase Edge Function + Cron) and a separately enrolled
-- Android Enterprise/Knox or Windows management/push connector. Do not claim delivery
-- until those providers are configured and tested.
