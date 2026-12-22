HAMRO BAZAR - Lucky Spin multi-device sync fix

What changed:
- Lucky Spin prize list now synchronizes through Supabase instead of relying only on browser localStorage.
- Existing browser prize list is retained as an offline cache.
- On first Admin login after applying the SQL, the current device's existing prizes are copied to the new shared configuration row.
- Existing cloud prize names are preserved; local-only prize names are merged in. No existing product, customer, order, bill, KYC, or Lucky Draw record is deleted or modified.
- Adding/editing/removing a prize now writes the shared configuration (removal affects only the prize configuration, not historic Lucky Draw records).

IMPORTANT SETUP:
1. Open Supabase Dashboard for project nigcfqiecacrhypqsfvh.
2. Open SQL Editor > New query.
3. Paste and run lucky_spin_prizes_sync.sql from this ZIP.
4. Deploy the updated hb_work/index.html to the same hosting location, replacing the old index.html.
5. Open the site on a device, log in with the authorized Admin account, and open Lucky Spin prize management. The existing prize list on that device will be synchronized.
6. Repeat Admin login on the other device once while it still has its local prize list. Local-only prize names are merged into the shared list; refresh both devices afterwards.

The SQL is additive: it creates a new table and policies only. It does not truncate, drop, or delete existing application data.
