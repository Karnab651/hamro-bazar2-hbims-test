HAMRO BAZAR 2 - SOCIAL SHARING ADD-ON

This update is based on the user-provided HAMRO_BAZAR_Safe_Catalog_Admin_Upgrade.zip.

Added to product cards:
- Facebook share link for the product page URL.
- WhatsApp share with product name, price, description and product URL.
- Messenger/native share using the device share sheet when supported; otherwise copies/prompts the product details for manual paste.
- Admin panel section linking to the supplied Hamro Bazar Facebook Page share URL.

Important limitations:
- These are customer-initiated sharing actions. They do not publish a post directly to the Facebook Page.
- Direct Page publishing requires a Meta Developer App, Page ID, approved permissions and a server-side function that securely stores/uses the Page Access Token. Never put that token in index.html.
- Facebook may show a generic preview until the live site provides correct Open Graph metadata and Facebook has scraped the page. Product-specific public URLs/previews require server-side or routing/metadata support.
- Messenger photo auto-replies are intentionally deferred as requested.

Data safety:
- No existing SQL migration was changed.
- No DROP, DELETE, TRUNCATE, storage deletion, or data reset was added.
- Existing Supabase tables, records, auth users and storage objects are not intentionally modified by this front-end sharing addition.

Deploy:
1. Keep a backup of the current Netlify deployment ZIP.
2. Deploy the contents of this ZIP (index.html must be at the site root).
3. Test one product each with Facebook, WhatsApp, Messenger on a phone.
4. Do not run SQL again just for these sharing buttons; this add-on requires no database migration.

Not live-tested against the user's Netlify/Supabase project.
