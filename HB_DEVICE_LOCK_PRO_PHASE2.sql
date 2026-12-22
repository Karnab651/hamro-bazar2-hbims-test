-- HB-Device Lock Pro Phase 2: Admin-only lock/unlock request queue and history.
-- This records requests only. It does NOT remotely lock/unlock devices until a trusted MDM connector is deployed.
BEGIN;
CREATE TABLE IF NOT EXISTS public.hb_device_lock_requests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  device_id uuid REFERENCES public.hb_installment_devices(id) ON DELETE SET NULL,
  requested_action text NOT NULL CHECK (requested_action IN ('lock','unlock')),
  request_status text NOT NULL DEFAULT 'awaiting_connector' CHECK (request_status IN ('awaiting_connector','queued','sent','succeeded','failed','cancelled')),
  reason text NOT NULL,
  requested_by uuid NOT NULL REFERENCES auth.users(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  processed_at timestamptz,
  result_message text,
  device_snapshot jsonb NOT NULL DEFAULT '{}'::jsonb
);
CREATE INDEX IF NOT EXISTS hb_device_lock_requests_device_created_idx ON public.hb_device_lock_requests(device_id,created_at DESC);
ALTER TABLE public.hb_device_lock_requests ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS hb_device_lock_requests_admin_select ON public.hb_device_lock_requests;
CREATE POLICY hb_device_lock_requests_admin_select ON public.hb_device_lock_requests FOR SELECT TO authenticated USING (auth.uid()='ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid);
REVOKE ALL ON public.hb_device_lock_requests FROM anon, authenticated;
GRANT SELECT ON public.hb_device_lock_requests TO authenticated;
CREATE OR REPLACE FUNCTION public.hb_device_lock_request(p_device_id uuid,p_action text,p_reason text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=public,auth AS $$
DECLARE v_device public.hb_installment_devices%rowtype; v_id uuid;
BEGIN
 IF auth.uid() IS DISTINCT FROM 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid THEN RAISE EXCEPTION 'Admin अनुमति आवश्यक छ।'; END IF;
 IF p_action NOT IN ('lock','unlock') THEN RAISE EXCEPTION 'अमान्य अनुरोध।'; END IF;
 IF nullif(btrim(coalesce(p_reason,'')),'') IS NULL THEN RAISE EXCEPTION 'कारण अनिवार्य छ।'; END IF;
 SELECT * INTO v_device FROM public.hb_installment_devices WHERE id=p_device_id FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION 'उपकरण भेटिएन।'; END IF;
 INSERT INTO public.hb_device_lock_requests(device_id,requested_action,reason,requested_by,device_snapshot)
 VALUES(p_device_id,p_action,btrim(p_reason),auth.uid(),to_jsonb(v_device)) RETURNING id INTO v_id;
 RETURN jsonb_build_object('success',true,'request_id',v_id,'request_status','awaiting_connector','message','अनुरोध सुरक्षित भयो; MDM connector नभएसम्म उपकरणमा वास्तविक परिवर्तन भएको छैन।');
END; $$;
REVOKE ALL ON FUNCTION public.hb_device_lock_request(uuid,text,text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.hb_device_lock_request(uuid,text,text) TO authenticated;
COMMIT;
