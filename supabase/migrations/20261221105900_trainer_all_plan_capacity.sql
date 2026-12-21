begin;

-- Toda contratación debe cubrir el número de alumnos activos. Una reducción
-- exige finalizar las relaciones de quienes ya no reciben servicio; el historial permanece.
alter function commerce_private.assert_complete_capacity(uuid,uuid) rename to assert_plan_capacity;
create or replace function commerce_private.assert_plan_capacity(p_trainer uuid,p_offer uuid)
returns void language plpgsql set search_path='' as $$
declare capacity integer;
begin
  select f.capacity into capacity from commerce_private.offers f where f.id=p_offer;
  if not found then return; end if;
  perform 1 from public.trainer_access where trainer_id=p_trainer for update;
  if commerce_private.active_external_clients(p_trainer)>capacity then
    raise exception 'El cupo debe cubrir todos tus alumnos activos.' using errcode='23514';
  end if;
end $$;

alter function commerce_private.complete_client_limit(uuid) rename to contracted_client_limit;
create or replace function commerce_private.contracted_client_limit(p_trainer uuid)
returns integer language sql stable set search_path='' as $$
  select min(capacity) from (
    -- Una concesión administrativa de plazas permite ampliar las herramientas,
    -- pero no extender por encima del cupo contratado el Pro de Completo.
    select f.capacity from commerce_private.orders o
      join commerce_private.offers f on f.id=coalesce(o.current_offer_id,o.offer_id)
      where o.owner_id=p_trainer and (
        (f.plan_key='complete' and o.paid_until>statement_timestamp())
        or (o.paid_until is null and o.state in ('prepared','open')))
    union all
    select f.capacity from commerce_private.orders o
      join commerce_private.plan_changes c on c.order_id=o.id
      join commerce_private.offers f on f.id=c.offer_id
      where o.owner_id=p_trainer and o.state not in ('expired','canceled')
        and c.state in ('processing','payment_pending','scheduled')
  ) coverage;
$$;

do $migration$
declare definition text;
begin
  definition:=pg_get_functiondef('commerce_private.prepare(uuid,uuid)'::regprocedure);
  if strpos(definition,'perform commerce_private.assert_complete_capacity(p_owner,p_offer);')=0
    or strpos(definition,'select id,offer_id into result,selected_offer')=0 then
    raise exception 'Revisar contratación profesional';end if;
  definition:=replace(definition,'perform commerce_private.assert_complete_capacity(p_owner,p_offer);','');
  execute replace(definition,'select id,offer_id into result,selected_offer',
    'perform commerce_private.assert_plan_capacity(p_owner,p_offer);'||chr(10)||' select id,offer_id into result,selected_offer');

  definition:=pg_get_functiondef('commerce_private.prepare_change(uuid,uuid)'::regprocedure);
  if strpos(definition,'commerce_private.assert_complete_capacity')=0 then raise exception 'Revisar cambios de plan';end if;
  execute replace(definition,'commerce_private.assert_complete_capacity','commerce_private.assert_plan_capacity');

  definition:=pg_get_functiondef('commerce_private.server(text,jsonb)'::regprocedure);
  if strpos(definition,'commerce_private.assert_complete_capacity')=0 then raise exception 'Revisar confirmación del cambio';end if;
  execute replace(definition,'commerce_private.assert_complete_capacity','commerce_private.assert_plan_capacity');

  definition:=pg_get_functiondef('trainer_private.accept_trainer_invitation_id(uuid)'::regprocedure);
  if strpos(definition,'commerce_private.complete_client_limit')=0 then raise exception 'Revisar aceptación de invitaciones';end if;
  execute replace(definition,'commerce_private.complete_client_limit','commerce_private.contracted_client_limit');
end $migration$;

commit;
