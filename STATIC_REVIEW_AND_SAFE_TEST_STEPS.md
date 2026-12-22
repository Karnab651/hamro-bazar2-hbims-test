# HB2 + HB-IMS unified TEST package — static review report

## What is included
- `index.html`: latest flexible EMI version selected from `HAMRO_BAZAR_HB_IMS_FLEXIBLE_EMI_DELETE_UPDATE.zip`.
- Existing Hamro Bazar / HB-IMS support files and SQL scripts from `HAMRO_BAZAR_HB_IMS_CUSTOMER_INSTALLMENT_PORTAL_UPDATE.zip`.
- `database_HB_IMS_ADMIN_DELETE_AND_FLEXIBLE_EMI_UPDATE.sql`: flexible down-payment, 6/8/12-month and admin delete SQL patch.

## Shared database finding
The reviewed Hamro Bazar 2 Facebook preview build, HB-IMS customer installment portal build, and flexible EMI build all point to the same Supabase project URL:
`https://nigcfqiecacrhypqsfvh.supabase.co`

This means those reviewed browser builds are configured for the same Supabase project/database already. The unified package keeps that configuration and does not change the Supabase URL or existing data. A Supabase URL alone does not prove that every required table, RLS policy, trigger, storage policy, or migration is already installed.

## Static checks performed
- Extracted both inline JavaScript blocks from `index.html` and ran `node --check`: both passed.
- Confirmed the UI code includes Hamro Bazar catalog/social sharing references, KYC/admin features, HB-IMS customer/device/contract/payment features, customer OTP portal references, and flexible installment validation for 6, 8, or 12 months.
- Confirmed the selected HTML and supporting source files were packaged without running SQL against the live/shared database.

## Important gaps / not verified
- No live Netlify browser session or Supabase credentials were available; database reads/writes, RLS, OTP delivery, payment approval, deletion RPCs, and real device behavior were NOT end-to-end tested.
- No borrower + witness separate KYC form/persistence was found in the selected `index.html` (search terms: witness, guarantor, साक्षी). This remains to be implemented and tested.
- The included device-lock functionality records/administers lock requests; the source README states real Android/Windows remote lock is not active without an enrolled official MDM/vendor connector. The .NET prototype is not integrated into this web package.
- SMS OTP needs a configured Supabase SMS provider. QR/eSewa display or transaction ID submission is not automatic settlement verification.
- The delete SQL includes permanent record deletion paths. Because the same Supabase project is shared, do NOT run the SQL until a full database backup is made and the current migration state is checked. Do not run every SQL file as a batch.

## Safe test sequence
1. Keep the original Hamro Bazar 2 production site untouched.
2. Export/backup the shared Supabase database and storage first.
3. Deploy this package only to the separate test Netlify site.
4. Before running any SQL, compare each migration with the currently installed database schema and identify which migrations have already been applied. Run only a required migration, one at a time, after backup.
5. Test with newly created demo customer/device/contract records only. Verify existing products, orders, KYC, Lucky Spin, and all old HB-IMS rows remain intact.
6. Do not promote to production until borrower/witness KYC, OTP, payment, deletion, access isolation, and device-management requirements are all verified.

## Shared Supabase configuration
The HTML uses the same Supabase project URL as the reviewed Hamro Bazar 2 build. Do not paste service-role keys or provider secrets into `index.html`. Keep privileged keys in server-side secrets only.
