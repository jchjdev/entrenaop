-- Solo en una base aislada. La FK adicional simula otra prueba protegida.
begin;
create table account_deletion_private.test_receipt_dependency(
  request_id uuid references account_deletion_private.requests(id) on delete restrict
);
do $$
declare
  expired uuid:=gen_random_uuid(); fresh uuid:=gen_random_uuid();
  held uuid:=gen_random_uuid(); purchase uuid:=gen_random_uuid();
  waiting uuid:=gen_random_uuid(); review uuid:=gen_random_uuid();
  linked uuid:=gen_random_uuid(); role_name text;
  cutoff timestamptz:=statement_timestamp()-interval '4320 hours';
begin
  if exists(select from account_deletion_private.requests
    where completed_at<=cutoff and not retention_hold) then
    raise exception 'La prueba requiere una base aislada sin bajas antiguas';
  end if;
  foreach role_name in array array['anon','authenticated','service_role'] loop
    if has_function_privilege(role_name,'account_deletion_private.prune_receipts()','execute')
      or has_function_privilege(role_name,'account_deletion_private.receipt_cutoff()','execute') then
      raise exception 'Acceso de mantenimiento indebido para %',role_name;
    end if;
  end loop;
  insert into account_deletion_private.requests(id,owner_id,requested_at,state,review_reason)
  values (waiting,gen_random_uuid(),cutoff-interval '4 days','requested',null),
         (review,gen_random_uuid(),cutoff-interval '4 days','review','media');
  insert into account_deletion_private.requests(id,state,requested_at,local_deleted_at,completed_at,retention_hold)
  select id,'completed',cutoff-interval '4 days',cutoff-interval '3 days',ts,blocked from
    (values (expired,cutoff,false),(fresh,cutoff+interval '1 second',false),
       (linked,cutoff-interval '2 days',false),(held,cutoff,true),(purchase,cutoff,false))
    as fixture(id,ts,blocked);
  insert into account_deletion_private.store_purchase_archive(request_id,events) values(purchase,'[]');
  insert into account_deletion_private.test_receipt_dependency values(linked);

  if public.get_account_deletion_receipt(expired) is not null
    or public.get_account_deletion_receipt(held) is not null
    or public.get_account_deletion_receipt(purchase) is not null
    or public.get_account_deletion_receipt(fresh)->>'state' is distinct from 'completed'
    or public.get_account_deletion_receipt(waiting)->>'state' is distinct from 'pending'
    or public.get_account_deletion_receipt(review)->>'state' is distinct from 'pending' then
    raise exception 'Ventana de consulta incorrecta';
  end if;
  if account_deletion_private.prune_receipts()<>1 then raise exception 'Lote incorrecto'; end if;
  if exists(select from account_deletion_private.requests where id=expired)
    or (select count(*) from account_deletion_private.requests
       where id in (held,purchase,linked,waiting,review,fresh))<>6
    or not exists(select from account_deletion_private.store_purchase_archive where request_id=purchase)
    or account_deletion_private.prune_receipts()<>0 then
    raise exception 'No se respetaron las excepciones o la idempotencia';
  end if;
  update account_deletion_private.requests set retention_hold=false where id=held;
  if account_deletion_private.prune_receipts()<>1 then raise exception 'Retención no liberada'; end if;
  insert into account_deletion_private.requests(state,requested_at,local_deleted_at,completed_at)
    select 'completed',cutoff,cutoff,cutoff from generate_series(1,501);
  if account_deletion_private.prune_receipts()<>500 then raise exception 'Límite incorrecto'; end if;
  if account_deletion_private.prune_receipts()<>1 then raise exception 'Resto incorrecto'; end if;
end $$;
rollback;
