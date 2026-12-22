HB2 + HB-IMS Unified Test Package — Restored Features
====================================================

Included in this revision:
1. Restored display of the unique HB-IMS customer account number in the Admin customer list.
2. Added an additive SQL migration that creates a unique account number for existing customers
   only when missing, and assigns one automatically to future customer rows.
3. Added an Admin Panel reminder preview for unpaid installments due exactly three days from
   the browser's current date.
4. Added the two Admin Support phone/WhatsApp contacts:
   9862476823 and 9865711339.
5. Added a read-only SQL view for three-day reminders.

Safety:
- This ZIP is for the separate TEST Netlify site only.
- Do NOT deploy to the original Hamro Bazar 2 production site.
- Do NOT run the SQL automatically or before taking a full Supabase backup.
- The SQL is additive; it does not delete customer, product, KYC, order, contract, schedule,
  or payment rows.
- Existing account numbers are retained; only blank/missing account numbers are assigned.
- The Admin reminder panel is an in-app reminder preview, not a delivered SMS or push message.
- Actual notifications on locked devices require a scheduled backend and enrolled push/MDM
  connector. No real device lock or push delivery is claimed by this package.

Test checklist:
- After reviewing and applying the SQL to the correct test database, create a new demo customer
  and verify that a unique HB account number is generated.
- Verify existing customers keep their prior account numbers.
- Verify the Admin customer list displays the account number.
- Create a demo installment with due date three days ahead and partial/unpaid balance; verify
  it appears in the reminder preview.
- Verify both support phone links open the expected numbers.
- Do not test by changing or deleting real customer/payment data.
