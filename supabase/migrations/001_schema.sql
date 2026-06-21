-- Migration 001: Core schema
-- restaurants → profiles → outlets → products → customers → orders → order_items

-- ─── Helper: restaurant scoping ───────────────────────────────────────────────
create or replace function get_my_restaurant_id()
returns uuid language sql stable security definer as $$
  select restaurant_id from public.profiles where id = auth.uid()
$$;

-- ─── restaurants ──────────────────────────────────────────────────────────────
create table if not exists public.restaurants (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,
  owner_id    uuid references auth.users(id) on delete cascade not null,
  created_at  timestamptz default now() not null
);

-- ─── profiles (extends auth.users) ────────────────────────────────────────────
create table if not exists public.profiles (
  id              uuid primary key references auth.users(id) on delete cascade,
  full_name       text,
  restaurant_id   uuid references public.restaurants(id) on delete cascade,
  created_at      timestamptz default now() not null
);

-- ─── outlets ──────────────────────────────────────────────────────────────────
create table if not exists public.outlets (
  id              uuid primary key default gen_random_uuid(),
  restaurant_id   uuid references public.restaurants(id) on delete cascade not null,
  name            text not null,
  address         text,
  created_at      timestamptz default now() not null
);

-- ─── products ─────────────────────────────────────────────────────────────────
create table if not exists public.products (
  id              uuid primary key default gen_random_uuid(),
  restaurant_id   uuid references public.restaurants(id) on delete cascade not null,
  name            text not null,
  price           integer not null check (price > 0),   -- whole rupees (INR)
  category        text not null check (category in (
                    'Coffee', 'Pastries', 'Main Course', 'Cold Drinks', 'Snacks'
                  )),
  tax_rate        numeric(4,3) not null default 0.05,
  is_veg          boolean not null default true,
  sku             text,
  icon            text,
  image_url       text,
  stock           integer,
  created_at      timestamptz default now() not null
);

-- ─── customers ────────────────────────────────────────────────────────────────
create table if not exists public.customers (
  id              uuid primary key default gen_random_uuid(),
  restaurant_id   uuid references public.restaurants(id) on delete cascade not null,
  phone           text not null,
  name            text,
  loyalty_points  integer not null default 0,
  created_at      timestamptz default now() not null,
  unique (restaurant_id, phone)
);

-- ─── orders ───────────────────────────────────────────────────────────────────
create table if not exists public.orders (
  id              uuid primary key default gen_random_uuid(),
  restaurant_id   uuid references public.restaurants(id) on delete cascade not null,
  outlet_id       uuid references public.outlets(id) on delete restrict not null,
  customer_id     uuid references public.customers(id) on delete set null,
  payment_method  text not null check (payment_method in ('cash', 'upi', 'qr')),
  subtotal        numeric(10,2) not null,
  cgst            numeric(10,2) not null,
  sgst            numeric(10,2) not null,
  total           numeric(10,2) not null,
  table_number    text,
  status          text not null default 'completed',  -- stub for future order lifecycle
  created_at      timestamptz default now() not null
);

-- ─── order_items ──────────────────────────────────────────────────────────────
create table if not exists public.order_items (
  id              uuid primary key default gen_random_uuid(),
  order_id        uuid references public.orders(id) on delete cascade not null,
  product_id      uuid references public.products(id) on delete set null,
  product_name    text not null,        -- snapshot (survives product deletion)
  price_at_add    numeric(10,2) not null,  -- snapshot
  qty             integer not null check (qty > 0),
  tax_rate        numeric(4,3) not null
);
