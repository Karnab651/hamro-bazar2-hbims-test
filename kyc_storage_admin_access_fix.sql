-- HAMRO BAZAR: KYC STORAGE ADMIN ACCESS + VERIFICATION SAFETY
-- Run in Supabase SQL Editor after the existing KYC/profile setup.
-- Admin UID: ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be

BEGIN;

-- Ensure the identity bucket is private.
INSERT INTO storage.buckets
  (id, name, public, file_size_limit, allowed_mime_types)
VALUES
  ('customer-identity', 'customer-identity', false, 5242880,
   ARRAY['image/jpeg','image/png','image/webp'])
ON CONFLICT (id) DO UPDATE SET
  public = false,
  file_size_limit = 5242880,
  allowed_mime_types = ARRAY['image/jpeg','image/png','image/webp'];

-- Replace policies so customers can access only their own folder,
-- while the verified Admin can manage files in any customer's folder.
DROP POLICY IF EXISTS customer_identity_upload_own ON storage.objects;
CREATE POLICY customer_identity_upload_own
ON storage.objects FOR INSERT TO authenticated
WITH CHECK (
  bucket_id = 'customer-identity'
  AND (
    (storage.foldername(name))[1] = auth.uid()::text
    OR auth.uid() = 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid
  )
);

DROP POLICY IF EXISTS customer_identity_read_own ON storage.objects;
CREATE POLICY customer_identity_read_own
ON storage.objects FOR SELECT TO authenticated
USING (
  bucket_id = 'customer-identity'
  AND (
    (storage.foldername(name))[1] = auth.uid()::text
    OR auth.uid() = 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid
  )
);

DROP POLICY IF EXISTS customer_identity_update_own ON storage.objects;
CREATE POLICY customer_identity_update_own
ON storage.objects FOR UPDATE TO authenticated
USING (
  bucket_id = 'customer-identity'
  AND (
    (storage.foldername(name))[1] = auth.uid()::text
    OR auth.uid() = 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid
  )
)
WITH CHECK (
  bucket_id = 'customer-identity'
  AND (
    (storage.foldername(name))[1] = auth.uid()::text
    OR auth.uid() = 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid
  )
);

DROP POLICY IF EXISTS customer_identity_delete_own ON storage.objects;
CREATE POLICY customer_identity_delete_own
ON storage.objects FOR DELETE TO authenticated
USING (
  bucket_id = 'customer-identity'
  AND (
    (storage.foldername(name))[1] = auth.uid()::text
    OR auth.uid() = 'ef1ddd5d-d1e9-4173-8eec-ca2bb243a0be'::uuid
  )
);

NOTIFY pgrst, 'reload schema';
COMMIT;

-- Verification: bucket must report public=false.
SELECT id, name, public, file_size_limit
FROM storage.buckets
WHERE id = 'customer-identity';

-- Verification: list the policies applied to this bucket.
SELECT policyname, cmd, roles
FROM pg_policies
WHERE schemaname = 'storage'
  AND tablename = 'objects'
  AND policyname LIKE 'customer_identity_%'
ORDER BY policyname;
