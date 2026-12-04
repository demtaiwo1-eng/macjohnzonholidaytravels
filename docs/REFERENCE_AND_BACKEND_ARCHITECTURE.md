# Macjohnzon Holiday Travels — architecture and booking rules

## Reference workflow study

The Jet2holidays reference was reviewed across its homepage, holiday search/results, hotel detail, all-inclusive discovery, part-payment information and manage-booking entry points. Functional ideas adopted for Macjohnzon include:
- Search by origin, destination, dates, duration and party/room composition.
- Destination, holiday-type and hotel discovery.
- Hotel detail pages with photos, location, board basis, facilities, reviews and nearby properties.
- Search filters and price/rating sorting.
- Save, compare and share shortlists.
- Customer account, booking history and manage-booking centre.
- Deposit/part-payment schedule, payment history and receipts.
- Booking amendments, cancellation requests, check-in links and travel extras.
- Group quote, customer support and travel guidance.

The implementation must remain visually and technically original. Do not copy Jet2 logos, text, source code, proprietary endpoints, photographs, or protected assets. Only use authorised supplier APIs and licensed media.

## Backend model

The initial Supabase migration creates:
- Auth-linked customer profiles and protected user roles.
- Publicly readable published destinations, hotels, hotel images and offers.
- Customer-owned shortlists.
- Booking, passenger, payment and event records.
- Support requests, newsletter consent and admin audit records.

Bookings, payment rows, booking events, passenger details and newsletter writes are deliberately not writable directly from the browser. Create/confirm them through authenticated Edge Functions after validating ownership, supplier availability, pricing and payment-provider webhooks.

## Security and payments

- Enable Supabase Auth email verification and suitable MFA for staff.
- Never expose service-role or supplier/payment secrets in frontend code.
- Use RLS for every customer-owned row.
- Do not let users self-assign staff roles.
- Validate supplier prices and availability again before checkout.
- Treat payment redirects as untrusted until a signed webhook/provider verification confirms settlement.
- Make payment webhook processing idempotent.
- Store all amounts as integer minor units plus ISO-4217 currency.
- Keep quote, reservation hold, payment, confirmation, amendment, cancellation and refund states separate.
- Avoid claiming ATOL/ABTA or other financial protection unless the operator and package are legally covered and the relevant credentials are verified.

## Initial frontend status

The initial homepage is a responsive prototype. The cards and prices in `app.js` are illustrative sample content. The form currently filters this local sample set and does not query live flights/hotels. Account and newsletter forms are clearly marked preview-only.

## Decisions needed before live booking

1. Confirm the operator's legal country/registration and target customer markets.
2. Confirm default currency and currencies to accept (e.g. NGN, GBP, USD, EUR).
3. Select authorised hotel/flight/package suppliers or an aggregator/API contract.
4. Select payment provider(s) and settlement account country.
5. Approve booking terms, refund/amendment rules, customer support channels and travel-protection disclosures.
6. Provision a separate Supabase project for Macjohnzon; do not reuse Boatswain or another product's database.

## Recommended implementation sequence

1. Dedicated Supabase project, migration, Auth, RLS and private media storage.
2. Destination/hotel detail pages, search result filters and responsive booking flow.
3. Admin inventory, supplier feeds and rate/availability refresh.
4. Customer account, shortlist, booking management and support.
5. Payment provider integration, deposits, instalments, refunds and reconciliation.
6. Supplier-confirmed reservations, documents, check-in links and notifications.
7. Selenium/Chromium end-to-end tests, security checks and production deployment.
