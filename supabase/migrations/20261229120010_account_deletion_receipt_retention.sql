-- La consulta pública caduca aunque falle la limpieza o exista una retención.
-- Contar horas evita que un cambio horario altere la ventana de 180 días.
alter table account_deletion_private.requests
  add column retention_hold boolean not null default false;

create index deletion_receipts_by_completion
  on account_deletion_private.requests(completed_at,id)
  where state='completed' and not retention_hold;

create function account_deletion_private.receipt_cutoff()
returns timestamptz language sql stable set search_path='' as $$
  select statement_timestamp() - interval '4320 hours'
$$;
revoke all on function account_deletion_private.receipt_cutoff()
  from public,anon,authenticated,service_role;

create or replace function public.get_account_deletion_receipt(p_reference uuid)
returns jsonb language sql stable security definer set search_path='' as $$
  select jsonb_build_object(
    'state',case when r.state='completed' then 'completed' else 'pending' end,
    'completed_at',r.completed_at,'account_removed',r.local_deleted_at is not null)
  from account_deletion_private.requests r
  where r.id=p_reference and (r.state<>'completed'
    or r.completed_at>account_deletion_private.receipt_cutoff());
$$;

-- Solo el propietario del trabajo programa y ejecuta el mantenimiento.
-- Mantener las referencias de compra y los controles de identidad retirada.
create function account_deletion_private.prune_receipts()
returns integer language plpgsql security invoker set search_path='' as $$
declare candidate uuid; removed integer:=0;
begin
  -- No permitir que futuras relaciones con cascada o comprobación diferida
  -- eliminen datos de terceros ni invaliden el lote al cerrar la transacción.
  if exists(select from pg_constraint where contype='f'
    and confrelid='account_deletion_private.requests'::regclass
    and (confdeltype not in ('a','r') or condeferrable)) then
    raise exception 'Revisar las dependencias de los justificantes antes de depurar';
  end if;
  for candidate in
    select r.id from account_deletion_private.requests r
    where r.state='completed' and not r.retention_hold
      and r.completed_at<=account_deletion_private.receipt_cutoff()
      and not exists(select from account_deletion_private.store_purchase_archive a
        where a.request_id=r.id)
    order by r.completed_at,r.id
    for update of r skip locked
  loop
    begin
      delete from account_deletion_private.requests where id=candidate;
      if found then removed:=removed+1; end if;
    exception when foreign_key_violation then
      -- Otra referencia restrictiva conserva este registro. Continuar el lote.
      continue;
    end;
    exit when removed>=500;
  end loop;
  return removed;
end $$;
revoke all on function account_deletion_private.prune_receipts()
  from public,anon,authenticated,service_role;
