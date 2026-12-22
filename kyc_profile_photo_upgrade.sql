-- HAMRO BAZAR: Add customer profile photo to existing KYC system
-- Run once in Supabase SQL Editor. Uses the existing PRIVATE customer-identity bucket.
alter table public.customer_profiles
  add column if not exists profile_photo_path text,
  add column if not exists address text,
  add column if not exists citizenship_number text;

-- Ensure the bucket remains private and accepts normal image formats.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('customer-identity', 'customer-identity', false, 5242880,
        array['image/jpeg','image/png','image/webp'])
on conflict (id) do update
set public = false,
    file_size_limit = 5242880,
    allowed_mime_types = array['image/jpeg','image/png','image/webp'];

-- Existing folder-based policies restrict uploads/reads to owner and Admin.
-- Admin read policy is restricted to the configured Admin Auth UID.
notify pgrst, 'reload schema';
