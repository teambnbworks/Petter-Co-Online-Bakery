# Petter.Co Online Bakery — client demo

A backend-free prospect demo built by BellnBrand Productions.

## Pages
- `index.html` — branded storefront, catalogue, product detail, cart and demo order request.
- `admin.html` — order dashboard with search, filters, details, local status workflow and CSV export.
- `PETTER_RESEARCH.md` — researched business, brand and catalogue notes.
- `supabase/schema.sql` — optional future isolated backend; **not used by this demo**.

## Demo behaviour — no backend
The storefront and admin use browser localStorage on the same browser origin. Orders submitted through the storefront in that browser appear in the admin page opened in that same browser. Status changes and CSV export are local demo operations. Two sample records are labelled SAMPLE. No order is sent to Petter.Co or stored on a server. Different browsers or devices do not share preview orders.

No Supabase client, database credentials, or other business project is used by the demo.

## GitHub Pages
The workflow is ready, but GitHub's connected integration cannot create the repository's Pages resource. The repository owner must enable Pages once at Settings → Pages → Build and deployment → Source → GitHub Actions. After that, pushes to main will publish the preview.

Expected URLs after Pages is enabled:
- Storefront: https://teambnbworks.github.io/Petter-Co-Online-Bakery/
- Admin preview: https://teambnbworks.github.io/Petter-Co-Online-Bakery/admin.html

## Demo caveats
- The supplied Petter.Co logo is used on both pages and as the favicon.
- Palette is a provisional interpretation of the logo and public product photography, not an official brand guide.
- Product photos are hot-linked from marketplace image CDNs. Replace with owner-approved originals before commercial launch.
- Product names and prices are third-party marketplace references, not confirmed Petter.Co direct prices or stock.
- Sizes, allergens, preparation lead times, delivery coverage/fees, pickup and payment options require Petter.Co confirmation.
- Checkout is a request simulation only; no real payment is taken.
- Present as a concept demo until Petter.Co approves the identity, content and imagery.
