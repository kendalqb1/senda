-- Senda — Tabla profiles con RLS y creación automática al registrarse.
-- Cómo aplicarla: Supabase → SQL Editor → pegá todo → Run.
-- Es idempotente: podés correrla varias veces sin romper nada.

-- 1) Tabla -------------------------------------------------------------------
-- id referencia a auth.users; al borrar el usuario, se borra su profile.
create table if not exists public.profiles (
  id          uuid primary key references auth.users (id) on delete cascade,
  full_name   text not null default '',
  cedula      text not null default '',
  phone       text not null default '',
  email       text,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

-- Si la tabla ya existía sin la columna, la agregamos (idempotente).
alter table public.profiles add column if not exists phone text not null default '';

-- 2) Permisos de tabla para el rol authenticated -----------------------------
grant select, insert, update on public.profiles to authenticated;

-- 3) Row Level Security ------------------------------------------------------
alter table public.profiles enable row level security;
alter table public.profiles force row level security;

-- Cada usuario solo ve/edita SU fila. auth.uid() envuelto en (select ...)
-- para que se evalúe una vez (recomendación de performance de Supabase).
drop policy if exists profiles_select_own on public.profiles;
create policy profiles_select_own on public.profiles
  for select to authenticated
  using ((select auth.uid()) = id);

drop policy if exists profiles_insert_own on public.profiles;
create policy profiles_insert_own on public.profiles
  for insert to authenticated
  with check ((select auth.uid()) = id);

drop policy if exists profiles_update_own on public.profiles;
create policy profiles_update_own on public.profiles
  for update to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

-- 4) Crear el profile automáticamente al registrarse -------------------------
-- security definer: corre con privilegios del creador para poder insertar.
-- search_path = '' y nombres calificados para evitar secuestro de search_path.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name, cedula, phone, email)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', ''),
    coalesce(new.raw_user_meta_data ->> 'cedula', ''),
    coalesce(new.raw_user_meta_data ->> 'phone', ''),
    new.email
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- 5) Mantener updated_at al día ---------------------------------------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

-- 6) Backfill: crear profiles para usuarios que ya existían -------------------
insert into public.profiles (id, full_name, cedula, phone, email)
select
  u.id,
  coalesce(u.raw_user_meta_data ->> 'full_name', ''),
  coalesce(u.raw_user_meta_data ->> 'cedula', ''),
  coalesce(u.raw_user_meta_data ->> 'phone', ''),
  u.email
from auth.users u
on conflict (id) do nothing;

-- OPCIONAL — exigir cédula única (descomentá si querés impedir duplicados):
-- do $$
-- begin
--   if not exists (
--     select 1 from pg_constraint
--     where conname = 'profiles_cedula_key'
--       and conrelid = 'public.profiles'::regclass
--   ) then
--     alter table public.profiles add constraint profiles_cedula_key unique (cedula);
--   end if;
-- end $$;
