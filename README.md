# Petter.Co Online Bakery — concept store

Premium, mobile-first storefront and private order-management dashboard for a BellnBrand Productions prospect demo.

## Pages

- `index.html` — branded storefront, product catalogue, product detail modal, cart, order request checkout.
- `admin.html` — staff login and private order dashboard with status updates, filters, details and CSV export.
- `config.js` — safe public configuration placeholders.
- `supabase/schema.sql` — isolated order database schema and RLS policies.
- `PETTER_RESEARCH.md` — business, brand and catalogue research notes and caveats.

## Current demo behaviour

The public checkout does not collect money. Before a dedicated Petter.Co Supabase project is configured, an order request is stored in the browser's localStorage on that same device only. The admin dashboard shows two clearly labelled sample records in offline preview mode. Those are not real orders and cannot be edited or exported.

## Live order workflow — requires a separate Petter.Co project

The connected Supabase accounts currently available contain BellnBuy, BellnBrand Productions and employee data projects. This repo deliberately does not connect to any of them. Do not use those projects for Petter.Co orders.

1. Create a new, dedicated Supabase project named **Petter.Co Orders**. Select an appropriate Southeast Asia region based on availability and expected customer location. Review any plan/billing implications before creating it.
2. In the new project's SQL Editor, run the contents of `supabase/schema.sql`.
3. In Supabase Authentication, create an admin user. Do not enable public sign-up for this dashboard.
4. Grant the approved admin account its role through a trusted owner-only SQL session (replace the email):
   ```sql
   update auth.users
   set raw_app_meta_data =
     coalesce(raw_app_meta_data, '{}'::jsonb) || '{"role":"petter_admin"}'::jsonb
   where email = 'YOUR-ADMIN-EMAIL';
   ```
   Authorization reads `app_metadata`, not user-editable `user_metadata`. Refresh the admin session after role changes.
5. In `config.js`, set the new project's API URL and **publishable key**:
   ```js
   window.PETTER_CONFIG = {
     supabaseUrl: "https://YOUR-PROJECT-REF.supabase.co",
     supabasePublishableKey: "sb_publishable_..."
   };
   ```
   The publishable key is designed for browser use with RLS. Never put a `service_role` key, secret API key, database password or personal access token in this file.
6. Ensure the Supabase Data API is enabled for the public schema and the site origin is allowed in Auth URL configuration. Keep RLS enabled.
7. Test with a real test order from the storefront, verify it appears in the admin dashboard, update status, sign out, then confirm unauthorised sessions cannot read or update orders.

The SQL grants public visitors only INSERT access for pending website orders. It grants authenticated users SELECT/UPDATE at SQL level but RLS requires `auth.jwt()->'app_metadata'->>'role' = 'petter_admin'`. There is no public order-reading or status-update policy, and no delete policy.

## GitHub Pages

The included workflow publishes the static concept from the `main` branch to GitHub Pages. The first workflow attempt was blocked because the connected GitHub integration cannot create the repository's Pages site. The repository owner must open Settings → Pages and choose **GitHub Actions** as the build/deployment source once. After that, pushes to `main` run the workflow and the Actions summary contains the site URL. The public admin page is not a substitute for access control; Supabase Auth and RLS protect the order data.

## Before showing this as an official live bakery site

- Get Petter.Co approval to present the concept and use the logo / product photos.
- Replace marketplace CDN images with owner-approved originals when available.
- Confirm direct-store prices, stock, size/weight, allergens, recipes, Halal claims, delivery zones/charges, pickup rules, time slots and lead times.
- Confirm official business email, social accounts, operating hours and decision-maker.
- Configure a real payment provider only after the bakery approves its account and settlement process.
- Replace all concept/preview language once the owner authorises the website.

## Brand and content provenance

Visual direction is based on the customer-supplied Petter logo and the bakery's public marketplace imagery. The palette is approximate, not an official brand guideline. Product prices are third-party marketplace reference prices and are not confirmed direct-store prices. See `PETTER_RESEARCH.md`.
