-- Senda — Cambiar la dirección por defecto de forma atómica.
-- Cómo aplicarla: Supabase → SQL Editor → pegá todo → Run. Idempotente.
--
-- Primero pone en false la default actual y luego marca la nueva, todo en una
-- transacción, para no violar el índice único parcial addresses_one_default_per_user.
-- security invoker (default): corre con permisos del usuario → RLS aplica y solo
-- puede tocar SUS direcciones.

create or replace function public.set_default_address(addr_id uuid)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
begin
  update public.addresses
    set is_default = false
    where user_id = (select auth.uid()) and is_default;

  update public.addresses
    set is_default = true
    where id = addr_id and user_id = (select auth.uid());
end;
$$;

revoke execute on function public.set_default_address(uuid) from public, anon;
grant execute on function public.set_default_address(uuid) to authenticated;
