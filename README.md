# DomainSouq — starter project

This is an early front-end prototype intended to be edited and deployed from an Android phone.

## Included
- `index.html`: responsive Arabic/English marketplace prototype.
- `schema.sql`: starter Supabase database schema with Row Level Security policies.

## Important limitations
- If Supabase settings are empty, the site runs in **demo mode** using this browser's local storage. Demo accounts and listings are not shared with other people and are not real authentication.
- The included UI is a prototype. It does not yet connect listings, accounts, orders, or payments to Supabase.
- No real payment is processed. The “Request to buy” action only creates a local demo inquiry.
- Do not collect money or promise escrow/guaranteed transfers until you have a compliant payment provider and a secure server-side workflow.
- Never put a Supabase `service_role` key in browser code. Only a publishable/anon key may be used in a browser, with correctly configured RLS.
- The SQL policies are a starting point, not a complete production security audit. Admin approval and payment verification require trusted server-side functions and an admin role.

## Try it on Android
1. Extract the ZIP using your phone's Files app.
2. Open `index.html` in Chrome. Some browsers restrict local features; demo mode should still display.
3. Try language switching, search, demo sign-in, and listing a domain. Data is saved only in that browser on that phone.

## Publish for free (prototype)
1. Create a GitHub account and a new repository named `domainsouq`.
2. Upload `index.html` and `schema.sql` (and this README).
3. In Cloudflare Pages, create a project connected to the GitHub repository.
4. Choose **Direct Upload / static site** if offered, or connect the repository and use:
   - Framework preset: None
   - Build command: leave blank
   - Build output directory: `/` or the repository root as requested by the current Cloudflare interface.
5. Deploy and test the public URL.

## Next development steps
1. Create a Supabase project.
2. Run `schema.sql` in Supabase SQL Editor.
3. Implement real Supabase Auth and CRUD queries in the front end.
4. Add server-side domain ownership verification (DNS TXT challenge).
5. Add a trusted admin moderation workflow.
6. Integrate a payment provider that explicitly supports your country, marketplace activity, refunds/disputes, and seller payouts.
7. Add domain transfer status tracking and legal terms/privacy policy.

## Suggested initial business rules
- Commission: 10% (configurable by admin only).
- Listing status: pending until verified and approved.
- Currency: choose one currency per listing and order; do not silently convert.
- Never mark a sale completed until the buyer confirms control/transfer and payment has been verified by the provider.
