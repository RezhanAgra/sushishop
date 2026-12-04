-- Tokyo Sushi: initial schema.
-- Prices are integers in Rupiah. All money math happens in the database
-- (place_order), never in the app, so a modified app cannot change prices,
-- discounts or totals.

-- ---------------------------------------------------------------------------
-- Menu & settings (readable by everyone, editable only from the dashboard)
-- ---------------------------------------------------------------------------

create table public.menu_items (
  id           text primary key,
  name         text not null,
  description  text not null default '',
  price        integer not null check (price >= 0),
  rating       numeric(2, 1) not null default 0 check (rating between 0 and 5),
  image_path   text not null,
  is_available boolean not null default true,
  sort_order   integer not null default 0,
  created_at   timestamptz not null default now()
);

create table public.app_settings (
  id           integer primary key default 1 check (id = 1), -- single row
  shipping_fee integer not null default 10000 check (shipping_fee >= 0)
);

alter table public.menu_items enable row level security;
alter table public.app_settings enable row level security;

create policy "menu is public" on public.menu_items
  for select using (true);
create policy "settings are public" on public.app_settings
  for select using (true);

-- ---------------------------------------------------------------------------
-- Per-user cart & favorites (synced across devices)
-- ---------------------------------------------------------------------------

create table public.cart_items (
  user_id      uuid not null references auth.users (id) on delete cascade,
  menu_item_id text not null references public.menu_items (id) on delete cascade,
  quantity     integer not null check (quantity between 1 and 99),
  updated_at   timestamptz not null default now(),
  primary key (user_id, menu_item_id)
);

create table public.favorites (
  user_id      uuid not null references auth.users (id) on delete cascade,
  menu_item_id text not null references public.menu_items (id) on delete cascade,
  created_at   timestamptz not null default now(),
  primary key (user_id, menu_item_id)
);

alter table public.cart_items enable row level security;
alter table public.favorites enable row level security;

create policy "own cart" on public.cart_items
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own favorites" on public.favorites
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------------
-- Vouchers (no direct access; checked through functions only)
-- ---------------------------------------------------------------------------

create table public.vouchers (
  code        text primary key check (code = upper(code)),
  percent     integer not null check (percent between 1 and 100),
  valid_from  timestamptz not null default now(),
  valid_until timestamptz,
  is_active   boolean not null default true
);

create table public.voucher_redemptions (
  code       text not null references public.vouchers (code),
  user_id    uuid not null references auth.users (id) on delete cascade,
  order_id   uuid not null,
  created_at timestamptz not null default now(),
  primary key (code, user_id) -- each user can use a voucher once
);

alter table public.vouchers enable row level security;
alter table public.voucher_redemptions enable row level security;
-- No policies: only security-definer functions below can touch these.

-- ---------------------------------------------------------------------------
-- Orders (read-only for the owner; created only via place_order)
-- ---------------------------------------------------------------------------

create table public.orders (
  id                    uuid primary key default gen_random_uuid(),
  user_id               uuid references auth.users (id) on delete set null,
  customer_name         text not null,
  phone                 text not null,
  address               text not null,
  notes                 text not null default '',
  payment_method        text not null check (payment_method in ('cod', 'midtrans')),
  status                text not null check (status in (
                          'pending_payment', 'processing', 'delivering',
                          'completed', 'cancelled')),
  subtotal              integer not null,
  discount              integer not null default 0,
  shipping_fee          integer not null,
  total                 integer not null,
  voucher_code          text,
  midtrans_redirect_url text,
  created_at            timestamptz not null default now()
);

create table public.order_items (
  order_id     uuid not null references public.orders (id) on delete cascade,
  menu_item_id text not null,
  name         text not null,  -- snapshot: menu may change later
  price        integer not null,
  quantity     integer not null,
  primary key (order_id, menu_item_id)
);

create index orders_user_created_idx on public.orders (user_id, created_at desc);

alter table public.orders enable row level security;
alter table public.order_items enable row level security;

create policy "read own orders" on public.orders
  for select using (auth.uid() = user_id);
create policy "read own order items" on public.order_items
  for select using (exists (
    select 1 from public.orders o
    where o.id = order_id and o.user_id = auth.uid()
  ));

-- ---------------------------------------------------------------------------
-- Functions
-- ---------------------------------------------------------------------------

-- Returns the discount percent of a voucher the current user may still use,
-- or raises an error with a user-facing message.
create or replace function public.check_voucher(p_code text)
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v public.vouchers;
begin
  if auth.uid() is null then
    raise exception 'Please sign in first';
  end if;

  select * into v from public.vouchers
  where code = upper(trim(p_code))
    and is_active
    and valid_from <= now()
    and (valid_until is null or valid_until > now());

  if not found then
    raise exception 'Voucher is invalid or expired';
  end if;

  if exists (select 1 from public.voucher_redemptions
             where code = v.code and user_id = auth.uid()) then
    raise exception 'You have already used this voucher';
  end if;

  return v.percent;
end;
$$;

-- Creates an order from p_items = [{"id": "...", "quantity": 2}, ...].
-- Prices, discount, shipping and total are computed here from the database.
create or replace function public.place_order(
  p_items          jsonb,
  p_customer_name  text,
  p_phone          text,
  p_address        text,
  p_notes          text,
  p_payment_method text,
  p_voucher_code   text default null
)
returns public.orders
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user     uuid := auth.uid();
  v_order    public.orders;
  v_subtotal integer;
  v_percent  integer := 0;
  v_code     text := nullif(upper(trim(coalesce(p_voucher_code, ''))), '');
  v_discount integer := 0;
  v_shipping integer;
begin
  if v_user is null then
    raise exception 'Please sign in first';
  end if;
  if coalesce(trim(p_customer_name), '') = '' then
    raise exception 'Name is required';
  end if;
  if coalesce(trim(p_phone), '') !~ '^\+?[0-9 -]{8,16}$' then
    raise exception 'Phone number is invalid';
  end if;
  if length(coalesce(trim(p_address), '')) < 10 then
    raise exception 'Please enter a complete address';
  end if;
  if p_payment_method not in ('cod', 'midtrans') then
    raise exception 'Unknown payment method';
  end if;
  if jsonb_typeof(p_items) <> 'array' or jsonb_array_length(p_items) = 0 then
    raise exception 'Your cart is empty';
  end if;

  -- Resolve items against the live menu.
  drop table if exists _items;
  create temp table _items on commit drop as
  select m.id, m.name, m.price, (i->>'quantity')::integer as quantity
  from jsonb_array_elements(p_items) i
  join public.menu_items m on m.id = i->>'id' and m.is_available;

  if (select count(*) from _items) <> jsonb_array_length(p_items) then
    raise exception 'Some items are no longer available';
  end if;
  if exists (select 1 from _items where quantity not between 1 and 99) then
    raise exception 'Invalid quantity';
  end if;

  select sum(price * quantity) into v_subtotal from _items;

  if v_code is not null then
    v_percent := public.check_voucher(v_code);
    v_discount := round(v_subtotal * v_percent / 100.0);
  end if;

  select shipping_fee into v_shipping from public.app_settings where id = 1;
  v_shipping := coalesce(v_shipping, 0);

  insert into public.orders (
    user_id, customer_name, phone, address, notes, payment_method, status,
    subtotal, discount, shipping_fee, total, voucher_code
  ) values (
    v_user, trim(p_customer_name), trim(p_phone), trim(p_address),
    coalesce(trim(p_notes), ''), p_payment_method,
    case when p_payment_method = 'cod' then 'processing' else 'pending_payment' end,
    v_subtotal, v_discount, v_shipping, v_subtotal - v_discount + v_shipping,
    v_code
  ) returning * into v_order;

  insert into public.order_items (order_id, menu_item_id, name, price, quantity)
  select v_order.id, id, name, price, quantity from _items;

  if v_code is not null then
    begin
      insert into public.voucher_redemptions (code, user_id, order_id)
      values (v_code, v_user, v_order.id);
    exception when unique_violation then
      -- Two orders raced with the same voucher; the whole order rolls back.
      raise exception 'You have already used this voucher';
    end;
  end if;

  delete from public.cart_items where user_id = v_user;

  return v_order;
end;
$$;

-- Deletes the signed-in user's account (required by Google Play / App Store).
-- Orders are kept for bookkeeping but stripped of personal data.
create or replace function public.delete_my_account()
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user uuid := auth.uid();
begin
  if v_user is null then
    raise exception 'Please sign in first';
  end if;

  update public.orders
  set customer_name = 'Deleted user', phone = '-', address = '-', notes = ''
  where user_id = v_user;

  delete from auth.users where id = v_user; -- cascades to cart & favorites
end;
$$;

revoke all on function public.check_voucher(text) from public, anon;
revoke all on function public.place_order(jsonb, text, text, text, text, text, text) from public, anon;
revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.check_voucher(text) to authenticated;
grant execute on function public.place_order(jsonb, text, text, text, text, text, text) to authenticated;
grant execute on function public.delete_my_account() to authenticated;
