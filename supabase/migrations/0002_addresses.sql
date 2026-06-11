-- Senda — Tabla de direcciones (señas) con RLS y FK a profiles.
-- Cómo aplicarla: Supabase → SQL Editor → pegá todo → Run. Idempotente.

-- 1) Tabla -------------------------------------------------------------------
create table if not exists public.addresses (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references public.profiles (id) on delete cascade,
  label       text not null default 'Casa',     -- Casa, Trabajo, Otro
  reference   text not null,                     -- señas: "100m sur de la iglesia…"
  lat         double precision,
  lng         double precision,
  is_default  boolean not null default false,
  created_at  timestamptz not null default now()
);

-- 2) Índice en la FK (Postgres no lo crea solo) — JOINs y CASCADE rápidos.
create index if not exists addresses_user_id_idx on public.addresses (user_id);

-- 3) Una sola dirección por defecto por usuario (índice único parcial).
create unique index if not exists addresses_one_default_per_user
  on public.addresses (user_id)
  where is_default;

-- 4) Permisos para el rol authenticated -------------------------------------
grant select, insert, update, delete on public.addresses to authenticated;

-- 5) Row Level Security ------------------------------------------------------
alter table public.addresses enable row level security;
alter table public.addresses force row level security;

-- Cada usuario solo ve/gestiona SUS direcciones. (select auth.uid()) = una vez.
drop policy if exists addresses_select_own on public.addresses;
create policy addresses_select_own on public.addresses
  for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists addresses_insert_own on public.addresses;
create policy addresses_insert_own on public.addresses
  for insert to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists addresses_update_own on public.addresses;
create policy addresses_update_own on public.addresses
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists addresses_delete_own on public.addresses;
create policy addresses_delete_own on public.addresses
  for delete to authenticated
  using ((select auth.uid()) = user_id);
