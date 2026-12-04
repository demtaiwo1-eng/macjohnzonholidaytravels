-- Macjohnzon Holiday Travels: secure initial schema.
-- Prices are integer minor units (e.g. kobo/cents) and always carry ISO currency.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  phone text,
  preferred_currency text not null default 'NGN' check (preferred_currency ~ '^[A-Z]{3}$'),
  country_code text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.user_roles (
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('customer','travel_agent','admin','super_admin')),
  created_at timestamptz not null default now(),
  primary key (user_id, role)
);

create table if not exists public.destinations (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  name text not null,
  country text not null,
  country_code text,
  region text,
  description text,
  hero_image_url text,
  featured boolean not null default false,
  published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.hotels (
  id uuid primary key default gen_random_uuid(),
  destination_id uuid not null references public.destinations(id) on delete restrict,
  slug text not null unique,
  name text not null,
  description text,
  address text,
  star_rating numeric(2,1) check (star_rating between 0 and 5),
  guest_rating numeric(2,1) check (guest_rating between 0 and 5),
  review_count integer not null default 0 check (review_count >= 0),
  facilities text[] not null default '{}',
  board_options text[] not null default '{}',
  hero_image_url text,
  published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.hotel_images (
  id uuid primary key default gen_random_uuid(),
  hotel_id uuid not null references public.hotels(id) on delete cascade,
  image_url text not null,
  alt_text text,
  sort_order integer not null default 0
);

create table if not exists public.package_offers (
  id uuid primary key default gen_random_uuid(),
  hotel_id uuid not null references public.hotels(id) on delete restrict,
  supplier_code text,
  supplier_offer_ref text,
  departure_city text not null,
  departure_airport_code text,
  departure_date date not null,
  return_date date not null,
  nights integer not null check (nights > 0),
  adults integer not null default 2 check (adults > 0),
  children integer not null default 0 check (children >= 0),
  board_basis text,
  inclusions jsonb not null default '[]'::jsonb,
  exclusions jsonb not null default '[]'::jsonb,
  price_minor bigint not null check (price_minor >= 0),
  currency text not null check (currency ~ '^[A-Z]{3}$'),
  availability_count integer check (availability_count is null or availability_count >= 0),
  status text not null default 'draft' check (status in ('draft','published','paused','sold_out','expired')),
  price_checked_at timestamptz,
  valid_until timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (return_date > departure_date)
);
create index if not exists package_offers_search_idx on public.package_offers(status, departure_date, departure_city, price_minor);
create index if not exists hotels_destination_idx on public.hotels(destination_id, published);

create table if not exists public.shortlists (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null default 'My holiday ideas',
  share_token uuid not null default gen_random_uuid() unique,
  is_shared boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.shortlist_items (
  id uuid primary key default gen_random_uuid(),
  shortlist_id uuid not null references public.shortlists(id) on delete cascade,
  hotel_id uuid references public.hotels(id) on delete set null,
  offer_id uuid references public.package_offers(id) on delete set null,
  note text,
  created_at timestamptz not null default now(),
  check (hotel_id is not null or offer_id is not null)
);

create table if not exists public.bookings (
  id uuid primary key default gen_random_uuid(),
  booking_reference text not null unique,
  customer_id uuid not null references auth.users(id) on delete restrict,
  offer_id uuid references public.package_offers(id) on delete set null,
  status text not null default 'enquiry' check (status in ('enquiry','pending_payment','payment_due','confirmed','amendment_requested','cancellation_requested','cancelled','completed','refunded','failed')),
  customer_name text not null,
  customer_email text not null,
  customer_phone text,
  departure_city text,
  destination_snapshot jsonb not null default '{}'::jsonb,
  hotel_snapshot jsonb not null default '{}'::jsonb,
  travel_dates daterange,
  passenger_count integer not null default 1 check (passenger_count > 0),
  total_minor bigint not null check (total_minor >= 0),
  paid_minor bigint not null default 0 check (paid_minor >= 0),
  currency text not null check (currency ~ '^[A-Z]{3}$'),
  deposit_due_minor bigint not null default 0 check (deposit_due_minor >= 0),
  balance_due_at timestamptz,
  supplier_booking_ref text,
  confirmed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (paid_minor <= total_minor)
);
create index if not exists bookings_customer_idx on public.bookings(customer_id, created_at desc);
create table if not exists public.booking_travellers (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings(id) on delete cascade,
  first_name text not null,
  last_name text not null,
  date_of_birth date,
  traveller_type text not null default 'adult' check (traveller_type in ('adult','child','infant')),
  passport_country text,
  passport_expiry date,
  created_at timestamptz not null default now()
);
create table if not exists public.booking_payments (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings(id) on delete restrict,
  provider text not null,
  provider_reference text unique,
  status text not null default 'initiated' check (status in ('initiated','pending','successful','failed','reversed','refunded')),
  amount_minor bigint not null check (amount_minor > 0),
  currency text not null check (currency ~ '^[A-Z]{3}$'),
  verified_at timestamptz,
  created_at timestamptz not null default now()
);
create table if not exists public.booking_events (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings(id) on delete cascade,
  event_type text not null,
  message text,
  actor_id uuid references auth.users(id) on delete set null,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);
create table if not exists public.support_requests (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid references auth.users(id) on delete set null,
  booking_id uuid references public.bookings(id) on delete set null,
  name text not null,
  email text not null,
  subject text not null,
  message text not null,
  status text not null default 'open' check (status in ('open','in_progress','resolved','closed')),
  created_at timestamptz not null default now()
);
create table if not exists public.newsletter_subscribers (
  id uuid primary key default gen_random_uuid(),
  email text not null unique,
  consent_at timestamptz not null default now(),
  unsubscribed_at timestamptz
);
create table if not exists public.admin_audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references auth.users(id) on delete set null,
  action text not null,
  entity_type text not null,
  entity_id text,
  before_data jsonb,
  after_data jsonb,
  created_at timestamptz not null default now()
);

create or replace function public.has_staff_role()
returns boolean language sql stable security definer set search_path = public
as $$
  select auth.uid() is not null and exists (
    select 1 from public.user_roles
    where user_id = auth.uid() and role in ('travel_agent','admin','super_admin')
  );
$$;

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public
as $$
  select auth.uid() is not null and exists (
    select 1 from public.user_roles
    where user_id = auth.uid() and role in ('admin','super_admin')
  );
$$;

create or replace function public.handle_new_auth_user()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles(id, full_name)
  values (new.id, coalesce(new.raw_user_meta_data->>'full_name', ''))
  on conflict (id) do nothing;
  insert into public.user_roles(user_id, role) values (new.id, 'customer') on conflict do nothing;
  return new;
end;
$$;
drop trigger if exists on_auth_user_created_macjohnzon on auth.users;
create trigger on_auth_user_created_macjohnzon
after insert on auth.users for each row execute procedure public.handle_new_auth_user();
revoke all on function public.handle_new_auth_user() from public, anon, authenticated;

alter table public.profiles enable row level security;
alter table public.user_roles enable row level security;
alter table public.destinations enable row level security;
alter table public.hotels enable row level security;
alter table public.hotel_images enable row level security;
alter table public.package_offers enable row level security;
alter table public.shortlists enable row level security;
alter table public.shortlist_items enable row level security;
alter table public.bookings enable row level security;
alter table public.booking_travellers enable row level security;
alter table public.booking_payments enable row level security;
alter table public.booking_events enable row level security;
alter table public.support_requests enable row level security;
alter table public.newsletter_subscribers enable row level security;
alter table public.admin_audit_logs enable row level security;

create policy "profiles read own or staff" on public.profiles for select using (id = auth.uid() or public.has_staff_role());
create policy "profiles update own or staff" on public.profiles for update using (id = auth.uid() or public.has_staff_role()) with check (id = auth.uid() or public.has_staff_role());
create policy "roles read own or staff" on public.user_roles for select using (user_id = auth.uid() or public.is_admin());
create policy "destinations public published" on public.destinations for select using (published or public.has_staff_role());
create policy "destinations staff manage" on public.destinations for all using (public.has_staff_role()) with check (public.has_staff_role());
create policy "hotels public published" on public.hotels for select using ((published and exists(select 1 from public.destinations d where d.id = destination_id and d.published)) or public.has_staff_role());
create policy "hotels staff manage" on public.hotels for all using (public.has_staff_role()) with check (public.has_staff_role());
create policy "hotel images published or staff" on public.hotel_images for select using (exists(select 1 from public.hotels h join public.destinations d on d.id = h.destination_id where h.id = hotel_id and h.published and d.published) or public.has_staff_role());
create policy "hotel images staff manage" on public.hotel_images for all using (public.has_staff_role()) with check (public.has_staff_role());
create policy "offers public published" on public.package_offers for select using ((status = 'published' and (valid_until is null or valid_until > now()) and exists(select 1 from public.hotels h join public.destinations d on d.id = h.destination_id where h.id = hotel_id and h.published and d.published)) or public.has_staff_role());
create policy "offers staff manage" on public.package_offers for all using (public.has_staff_role()) with check (public.has_staff_role());
create policy "shortlists owner manage" on public.shortlists for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "shortlist items owner manage" on public.shortlist_items for all using (exists(select 1 from public.shortlists s where s.id = shortlist_id and s.user_id = auth.uid())) with check (exists(select 1 from public.shortlists s where s.id = shortlist_id and s.user_id = auth.uid()));
create policy "bookings owner read" on public.bookings for select using (customer_id = auth.uid() or public.has_staff_role());
create policy "travellers booking owner read" on public.booking_travellers for select using (exists(select 1 from public.bookings b where b.id = booking_id and b.customer_id = auth.uid()) or public.has_staff_role());
create policy "payments booking owner read" on public.booking_payments for select using (exists(select 1 from public.bookings b where b.id = booking_id and b.customer_id = auth.uid()) or public.has_staff_role());
create policy "booking events owner read" on public.booking_events for select using (exists(select 1 from public.bookings b where b.id = booking_id and b.customer_id = auth.uid()) or public.has_staff_role());
create policy "support owner read" on public.support_requests for select using (customer_id = auth.uid() or public.has_staff_role());
create policy "support staff manage" on public.support_requests for all using (public.has_staff_role()) with check (public.has_staff_role());
create policy "newsletter staff manage" on public.newsletter_subscribers for all using (public.is_admin()) with check (public.is_admin());
create policy "audit admin read" on public.admin_audit_logs for select using (public.is_admin());
create policy "audit admin insert" on public.admin_audit_logs for insert with check (public.is_admin());

grant usage on schema public to anon, authenticated;
grant select on public.destinations, public.hotels, public.hotel_images, public.package_offers to anon, authenticated;
grant select, insert, update, delete on public.shortlists, public.shortlist_items to authenticated;
grant select, update on public.profiles to authenticated;
grant select on public.user_roles, public.bookings, public.booking_travellers, public.booking_payments, public.booking_events, public.support_requests to authenticated;
grant select, insert, update, delete on public.destinations, public.hotels, public.hotel_images, public.package_offers, public.support_requests to authenticated;
grant select on public.newsletter_subscribers, public.admin_audit_logs to authenticated;
