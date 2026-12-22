HAMRO BAZAR 2 - SAFE CATALOG / ADMIN FOLDER UPGRADE

This ZIP is based on the previously working Email OTP 10-minute ZIP.
Existing product loading has a fallback to the original columns when company/series columns are not installed.
The included SQL only adds nullable company and series columns plus an index. It does not delete, truncate, update, or recreate existing rows and does not change RLS policies.

Deploy steps:
1. Keep the currently working ZIP as a backup.
2. Deploy this ZIP to Netlify.
3. Check old products on the public site and Admin panel.
4. Only after old products are visible, optionally run catalog_admin_folders_upgrade.sql in Supabase. It is additive only and enables saving structured company/series values.
5. Reload the site and test one new product before bulk editing existing products.

Do not run DROP TABLE, TRUNCATE, DELETE, or policy replacement SQL for this upgrade. Existing product IDs/rows are not recreated or removed.
