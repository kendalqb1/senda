-- Senda — Favoritos por usuario con RLS.
-- Cómo aplicarla: Supabase → SQL Editor → pegá todo → Run. Idempotente.

-- 1) Tabla ------------------------------------------------------------------
-- PK compuesta (user_id, restaurant_id): evita duplicados y su índice ya cubre
-- la búsqueda por user_id (no hace falta un índice extra para la FK).
create table if not exists public.favorites (
  user_id       uuid not null references public.profiles (id) on delete cascade,
  restaurant_id text not null,
  created_at    timestamptz not null default now(),
  primary key (user_id, restaurant_id)
);

-- 2) Permisos ---------------------------------------------------------------
grant select, insert, delete on public.favorites to authenticated;

-- 3) RLS --------------------------------------------------------------------
alter table public.favorites enable row level security;
alter table public.favorites force row level security;

drop policy if exists favorites_select_own on public.favorites;
create policy favorites_select_own on public.favorites
  for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists favorites_insert_own on public.favorites;
create policy favorites_insert_own on public.favorites
  for insert to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists favorites_delete_own on public.favorites;
create policy favorites_delete_own on public.favorites
  for delete to authenticated
  using ((select auth.uid()) = user_id);
