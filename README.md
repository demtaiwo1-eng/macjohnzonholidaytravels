# Macjohnzon Holiday Travels

A responsive travel-booking platform inspired by the breadth of package-holiday services offered by major tour operators, with an original Macjohnzon identity and implementation.

## Product scope

- Holiday search: departure airport/city, destination, departure date, flexible duration, rooms, adults and child ages.
- Destination and hotel discovery with filters, ratings, board basis, facilities and gallery.
- Package composition: flight, accommodation, baggage, transfers and optional experiences, only when confirmed by supplier data.
- Saved holidays and shareable shortlists.
- Customer accounts, booking history and traveller profiles.
- Booking checkout, price breakdown, deposit/part-payment schedule, payment status and receipts.
- Manage booking: passenger details, amendments, cancellation requests, check-in links and travel documents.
- Admin operations: destinations, hotels, suppliers, availability, package prices, promotions, bookings, payments, customer support and reports.
- Responsive web/PWA experience.

## Reference research

Jet2holidays public workflows were reviewed for product inspiration: search form, destination/hotel discovery, holiday categories, flexible dates and durations, hotel detail pages, shortlists, customer accounts, booking management, part payment, travel extras and support. Macjohnzon must use its own visual identity, content, copy and implementation. Do not reuse Jet2 source code, logos, images, trademarks, private APIs or protected page layouts.

## Current implementation status

The repository was empty at the start of this work. This first commit establishes the product scope and implementation plan. Any holiday cards, destinations, prices, ratings or availability shown in an early prototype must be clearly labelled sample data and must not be presented as live bookable inventory.

## Target architecture

- Frontend: responsive progressive web application, deployable as a static site.
- Backend: Supabase PostgreSQL, Auth, private Storage and Edge Functions (subject to project provisioning).
- Supplier integrations: adapter layer for flight, hotel, transfer and activity providers. Never scrape supplier inventory as a substitute for an authorised API or contract.
- Payments: provider adapter with server-side verification, idempotent webhooks, reconciliation and auditable booking/payment states.
- Security: row-level security, least privilege, server-only secrets, audit logs, rate limits and ownership checks.

## Important booking rules

A search result is not a reservation. Prices and availability must be revalidated with the supplier before payment. A booking is confirmed only after supplier confirmation and verified payment or approved credit terms. Store amounts in integer minor units with an ISO currency code. Keep quoted, held, paid, refunded and cancelled states distinct.

## First release priorities

1. Establish business settings: operating country, currencies, contact channels, booking terms and supplier strategy.
2. Build responsive discovery and search experience with clearly marked sample inventory.
3. Provision a dedicated backend project, schema, authentication and RLS.
4. Build admin inventory and booking management.
5. Integrate at least one authorised inventory source and one payment provider.
6. Test customer and admin journeys end-to-end before enabling live booking.
