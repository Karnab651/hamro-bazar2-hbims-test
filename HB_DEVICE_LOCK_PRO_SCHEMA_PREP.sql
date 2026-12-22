-- HB-Device Lock Pro: additive, non-destructive schema preparation.
-- Run in Supabase SQL Editor. This does NOT issue remote lock commands.
BEGIN;
ALTER TABLE public.hb_installment_devices
  ADD COLUMN IF NOT EXISTS management_provider text,
  ADD COLUMN IF NOT EXISTS enrollment_state text NOT NULL DEFAULT 'not_enrolled',
  ADD COLUMN IF NOT EXISTS management_device_id text,
  ADD COLUMN IF NOT EXISTS management_verified boolean NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS last_management_sync_at timestamptz,
  ADD COLUMN IF NOT EXISTS lock_state text NOT NULL DEFAULT 'not_managed',
  ADD COLUMN IF NOT EXISTS lock_state_updated_at timestamptz;

COMMENT ON COLUMN public.hb_installment_devices.enrollment_state IS
  'MDM enrollment state; not_enrolled, pending, enrolled, failed';
COMMENT ON COLUMN public.hb_installment_devices.lock_state IS
  'Reported state from an authorized MDM connector; not_managed until connector exists';
COMMIT;
