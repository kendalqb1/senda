-- Senda — Pedidos: orders + order_items con RLS y guardado atómico.
-- Cómo aplicarla: Supabase → SQL Editor → pegá todo → Run. Idempotente.

-- 1) Tablas ------------------------------------------------------------------
create table if not exists public.orders (
  id                uuid primary key default gen_random_uuid(),
  user_id           uuid not null references public.profiles (id) on delete cascade,
  restaurant_id     text not null,
  restaurant_name   text not null,
  type              text not null check (type in ('delivery', 'pickup')),
  status            text not null default 'received'
                      check (status in ('received','preparing','ready','on_the_way','delivered')),
  address_id        uuid references public.addresses (id) on delete set null,
  address_reference text,                 -- copia de las señas al momento del pedido
  payment_method    text not null check (payment_method in ('sinpe','cash','card')),
  subtotal          integer not null,
  delivery_fee      integer not null default 0,
  total             integer not null,
  created_at        timestamptz not null default now()
);

create table if not exists public.order_items (
  id            uuid primary key default gen_random_uuid(),
  order_id      uuid not null references public.orders (id) on delete cascade,
  product_id    text not null,
  product_name  text not null,
  unit_price    integer not null,
  qty           integer not null check (qty > 0),
  options       text[] not null default '{}',
  notes         text
);

-- 2) Índices en las FKs ------------------------------------------------------
create index if not exists orders_user_id_idx on public.orders (user_id);
create index if not exists orders_address_id_idx on public.orders (address_id);
create index if not exists order_items_order_id_idx on public.order_items (order_id);

-- 3) Permisos ----------------------------------------------------------------
grant select, insert on public.orders to authenticated;
grant select, insert on public.order_items to authenticated;

-- 4) RLS ---------------------------------------------------------------------
alter table public.orders enable row level security;
alter table public.orders force row level security;
alter table public.order_items enable row level security;
alter table public.order_items force row level security;

-- orders: cada usuario ve/crea los suyos.
drop policy if exists orders_select_own on public.orders;
create policy orders_select_own on public.orders
  for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists orders_insert_own on public.orders;
create policy orders_insert_own on public.orders
  for insert to authenticated
  with check ((select auth.uid()) = user_id);

-- order_items: visibles/insertables solo si el pedido padre es del usuario.
drop policy if exists order_items_select_own on public.order_items;
create policy order_items_select_own on public.order_items
  for select to authenticated
  using (exists (
    select 1 from public.orders o
    where o.id = order_id and o.user_id = (select auth.uid())
  ));

drop policy if exists order_items_insert_own on public.order_items;
create policy order_items_insert_own on public.order_items
  for insert to authenticated
  with check (exists (
    select 1 from public.orders o
    where o.id = order_id and o.user_id = (select auth.uid())
  ));

-- 5) Guardar el pedido + sus items en una sola transacción -------------------
-- security invoker: corre como el usuario → RLS aplica en ambas tablas.
create or replace function public.place_order(
  p_restaurant_id     text,
  p_restaurant_name   text,
  p_type              text,
  p_address_id        uuid,
  p_address_reference text,
  p_payment_method    text,
  p_subtotal          integer,
  p_delivery_fee      integer,
  p_total             integer,
  p_items             jsonb
) returns uuid
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_order_id uuid;
  v_item     jsonb;
begin
  insert into public.orders (
    user_id, restaurant_id, restaurant_name, type, address_id,
    address_reference, payment_method, subtotal, delivery_fee, total
  )
  values (
    (select auth.uid()), p_restaurant_id, p_restaurant_name, p_type, p_address_id,
    p_address_reference, p_payment_method, p_subtotal, p_delivery_fee, p_total
  )
  returning id into v_order_id;

  for v_item in select * from jsonb_array_elements(p_items)
  loop
    insert into public.order_items (
      order_id, product_id, product_name, unit_price, qty, options, notes
    )
    values (
      v_order_id,
      v_item ->> 'product_id',
      v_item ->> 'product_name',
      (v_item ->> 'unit_price')::int,
      (v_item ->> 'qty')::int,
      coalesce(
        (select array_agg(value) from jsonb_array_elements_text(v_item -> 'options')),
        '{}'
      ),
      v_item ->> 'notes'
    );
  end loop;

  return v_order_id;
end;
$$;

revoke execute on function public.place_order(text,text,text,uuid,text,text,integer,integer,integer,jsonb) from public, anon;
grant execute on function public.place_order(text,text,text,uuid,text,text,integer,integer,integer,jsonb) to authenticated;
