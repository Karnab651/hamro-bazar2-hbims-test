HB-DEVICE LOCK PRO – INITIAL INTEGRATION

This update adds Android Mobile, Android Tablet, Windows Laptop and Windows Desktop as device registration types inside the existing HB-IMS area. It reuses hb_installment_devices and does not create or delete customer, contract, payment, schedule, product or KYC records.

INSTALL
1. Back up the current project ZIP and database first.
2. In Supabase SQL Editor, run HB_DEVICE_LOCK_PRO_SCHEMA_PREP.sql.
3. Deploy this ZIP to the staging/test Netlify site, not production.
4. Admin-login and register one DEMO device of each supported type. Verify the existing customer/device/contract/payment screens still work.

IMPORTANT LIMITATION
This is the first UI/schema preparation stage, not a live remote lock implementation. The UI intentionally reports MDM Enrollment pending and does not pretend a device is locked. Live Android control requires an authorized Android Enterprise / OEM enrollment (such as Samsung Knox where supported) and a server-side provider integration. Windows control requires an enrolled and managed device, typically through Microsoft Intune / Windows Autopilot or another supported MDM. A serial number or IMEI alone cannot remotely lock a device. Never deploy lock enforcement without documented customer consent, an authorized management tenant, tested recovery/unlock procedures, and secure server-side credentials.

No provider credentials or secrets are included in this ZIP. Do not put MDM tokens in index.html.
