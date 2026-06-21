-- Migration 002: Row-Level Security
-- Every table is locked to the owning restaurant via get_my_restaurant_id().

-- ─── Enable RLS ───────────────────────────────────────────────────────────────
alter table public.restaurants  enable row level security;
alter table public.profiles     enable row level security;
alter table public.outlets      enable row level security;
alter table public.products     enable row level security;
alter table public.customers    enable row level security;
alter table public.orders       enable row level security;
alter table public.order_items  enable row level security;

-- ─── restaurants ──────────────────────────────────────────────────────────────
create policy "owner can read own restaurant"
  on public.restaurants for select
  using (owner_id = auth.uid());

create policy "owner can update own restaurant"
  on public.restaurants for update
  using (owner_id = auth.uid());

-- ─── profiles ─────────────────────────────────────────────────────────────────
create policy "user can read own profile"
  on public.profiles for select
  using (id = auth.uid());

create policy "user can update own profile"
  on public.profiles for update
  using (id = auth.uid());

-- ─── outlets ──────────────────────────────────────────────────────────────────
create policy "restaurant members can read outlets"
  on public.outlets for select
  using (restaurant_id = get_my_restaurant_id());

create policy "restaurant members can insert outlets"
  on public.outlets for insert
  with check (restaurant_id = get_my_restaurant_id());

create policy "restaurant members can update outlets"
  on public.outlets for update
  using (restaurant_id = get_my_restaurant_id());

-- ─── products ─────────────────────────────────────────────────────────────────
create policy "restaurant members can read products"
  on public.products for select
  using (restaurant_id = get_my_restaurant_id());

create policy "restaurant members can insert products"
  on public.products for insert
  with check (restaurant_id = get_my_restaurant_id());

create policy "restaurant members can update products"
  on public.products for update
  using (restaurant_id = get_my_restaurant_id());

create policy "restaurant members can delete products"
  on public.products for delete
  using (restaurant_id = get_my_restaurant_id());

-- ─── customers ────────────────────────────────────────────────────────────────
create policy "restaurant members can read customers"
  on public.customers for select
  using (restaurant_id = get_my_restaurant_id());

create policy "restaurant members can upsert customers"
  on public.customers for insert
  with check (restaurant_id = get_my_restaurant_id());

create policy "restaurant members can update customers"
  on public.customers for update
  using (restaurant_id = get_my_restaurant_id());

-- ─── orders ───────────────────────────────────────────────────────────────────
create policy "restaurant members can read orders"
  on public.orders for select
  using (restaurant_id = get_my_restaurant_id());

create policy "restaurant members can insert orders"
  on public.orders for insert
  with check (restaurant_id = get_my_restaurant_id());

-- ─── order_items ──────────────────────────────────────────────────────────────
create policy "restaurant members can read order_items"
  on public.order_items for select
  using (
    order_id in (
      select id from public.orders where restaurant_id = get_my_restaurant_id()
    )
  );

create policy "restaurant members can insert order_items"
  on public.order_items for insert
  with check (
    order_id in (
      select id from public.orders where restaurant_id = get_my_restaurant_id()
    )
  );
