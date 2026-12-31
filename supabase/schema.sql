-- Petter.Co Online Bakery — dedicated order database
-- Run this in the SQL Editor of a NEW Petter.Co-only Supabase project.
-- Do not run this in BellnBuy, BellnBrand Productions, or Employee Data.

create extension if not exists pgcrypto;

create table if not exists public.petter_orders (
  id uuid primary key default gen_random_uuid(),
  order_code text not null unique default ('PT-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8))),
  created_at timestamptz not null default now(),
  status text not null default 'pending'
    check (status in ('pending','confirmed','preparing','ready','completed','cancelled')),
  source text not null default 'website' check (source = 'website'),
  customer_name text not null check (char_length(trim(customer_name)) between 2 and 100),
  customer_phone text not null check (char_length(trim(customer_phone)) between 5 and 30),
  customer_email text check (customer_email is null or char_length(customer_email) <= 160),
  recipient_name text check (recipient_name is null or char_length(recipient_name) <= 100),
  delivery_address text not null check (char_length(trim(delivery_address)) between 3 and 500),
  delivery_date date,
  delivery_slot text not null default 'Bakery to confirm'
    check (char_length(delivery_slot) <= 60),
  order_note text check (order_note is null or char_length(order_note) <= 500),
  items jsonb not null check (
    jsonb_typeof(items) = 'array'
    and jsonb_array_length(items) between 1 and 20
  ),
  total_reference numeric(10,2) not null default 0
    check (total_reference >= 0 and total_reference <= 999999)
);

create index if not exists petter_orders_created_at_idx
  on public.petter_orders (created_at desc);
create index if not exists petter_orders_status_created_at_idx
  on public.petter_orders (status, created_at desc);

-- Enable the table for the dashboard's live order refresh channel when the
-- Supabase Realtime publication exists in this project.
do $
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime')
     and not exists (
       select 1 from pg_publication_tables
       where pubname = 'supabase_realtime'
         and schemaname = 'public'
         and tablename = 'petter_orders'
     ) then
    alter publication supabase_realtime add table public.petter_orders;
  end if;
end
$;

alter table public.petter_orders enable row level security;

-- Explicit grants: unauthenticated visitors can INSERT only.
revoke all on table public.petter_orders from anon, authenticated;
grant usage on schema public to anon, authenticated;
grant insert (
  order_code,
  customer_name,
  customer_phone,
  customer_email,
  recipient_name,
  delivery_address,
  delivery_date,
  delivery_slot,
  order_note,
  items,
  total_reference
) on table public.petter_orders to anon;

-- The browser cannot SELECT any order as anon. This is deliberate.
drop policy if exists "Public can submit pending order requests" on public.petter_orders;
create policy "Public can submit pending order requests"
  on public.petter_orders
  for insert
  to anon
  with check (
    status = 'pending'
    and source = 'website'
    and char_length(trim(customer_name)) between 2 and 100
    and char_length(trim(customer_phone)) between 5 and 30
    and char_length(trim(delivery_address)) between 3 and 500
    and jsonb_typeof(items) = 'array'
    and jsonb_array_length(items) between 1 and 20
    and total_reference >= 0
  );

-- Admin accounts are created by the project owner in Supabase Auth.
-- Set app_metadata.role = 'petter_admin' on the approved user.
-- Do not use user_metadata for authorization; users can edit it themselves.
grant select on table public.petter_orders to authenticated;
grant update (status) on table public.petter_orders to authenticated;

drop policy if exists "Petter admins can read orders" on public.petter_orders;
create policy "Petter admins can read orders"
  on public.petter_orders
  for select
  to authenticated
  using ((select auth.jwt() -> 'app_metadata' ->> 'role') = 'petter_admin');

drop policy if exists "Petter admins can update order status" on public.petter_orders;
create policy "Petter admins can update order status"
  on public.petter_orders
  for update
  to authenticated
  using ((select auth.jwt() -> 'app_metadata' ->> 'role') = 'petter_admin')
  with check ((select auth.jwt() -> 'app_metadata' ->> 'role') = 'petter_admin');

-- No public SELECT, no public UPDATE, and no public DELETE policy is defined.
