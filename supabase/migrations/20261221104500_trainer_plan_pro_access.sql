begin;

-- Únicamente la cobertura pagada del plan vigente da derecho a Pro personal.
-- Los alumnos conservan el derecho mientras exista un vínculo aceptado y activo.
create function commerce_private.included_pro_sources(p_user_id uuid)
returns table(valid_until timestamptz, source text)
language sql stable security definer set search_path='' as $$
  select o.paid_until, 'trainer_plan'::text
    from commerce_private.orders o
    join commerce_private.offers f on f.id=coalesce(o.current_offer_id,o.offer_id)
    join public.trainer_access a on a.trainer_id=o.owner_id
    where o.owner_id=p_user_id and f.plan_key in ('professional','complete')
      and o.paid_until>statement_timestamp() and a.enabled and not a.suspended
  union all
  select o.paid_until, 'trainer_client_plan'::text
    from public.trainer_client_relations r
    join public.trainer_access a on a.trainer_id=r.trainer_id
    join commerce_private.orders o on o.owner_id=r.trainer_id
    join commerce_private.offers f on f.id=coalesce(o.current_offer_id,o.offer_id)
    where r.client_id=p_user_id and r.trainer_id<>r.client_id
      and r.ended_at is null and r.accepted_at<=statement_timestamp()
      and f.plan_key='complete' and o.paid_until>statement_timestamp()
      and a.enabled and not a.suspended;
$$;
revoke all on function commerce_private.included_pro_sources(uuid) from public,anon,authenticated,service_role;

-- Completo incluye Pro para todos sus alumnos externos. El cupo pagado debe
-- cubrirlos incluso si ADMIN ha concedido más plazas de herramientas.
create function commerce_private.active_external_clients(p_trainer uuid)
returns integer language sql stable set search_path='' as $$
  select count(*)::integer from public.trainer_client_relations
    where trainer_id=p_trainer and client_id<>p_trainer and ended_at is null;
$$;
revoke all on function commerce_private.active_external_clients(uuid) from public,anon,authenticated,service_role;

create function commerce_private.assert_complete_capacity(p_trainer uuid,p_offer uuid)
returns void language plpgsql set search_path='' as $$
declare capacity integer;
begin
  select f.capacity into capacity from commerce_private.offers f where f.id=p_offer and f.plan_key='complete';
  if not found then return; end if;
  -- La aceptación de invitaciones bloquea la misma fila antes de contar alumnos.
  perform 1 from public.trainer_access where trainer_id=p_trainer for update;
  if commerce_private.active_external_clients(p_trainer)>capacity then
    raise exception 'Completo debe cubrir todos tus alumnos activos.' using errcode='23514';
  end if;
end $$;
revoke all on function commerce_private.assert_complete_capacity(uuid,uuid) from public,anon,authenticated,service_role;

create function commerce_private.complete_client_limit(p_trainer uuid)
returns integer language sql stable set search_path='' as $$
  select min(capacity) from (
    select f.capacity from commerce_private.orders o
      join commerce_private.offers f on f.id=coalesce(o.current_offer_id,o.offer_id)
      where o.owner_id=p_trainer and f.plan_key='complete'
        and (o.paid_until>statement_timestamp() or (o.paid_until is null and o.state in ('prepared','open')))
    union all
    select f.capacity from commerce_private.orders o
      join commerce_private.plan_changes c on c.order_id=o.id
      join commerce_private.offers f on f.id=c.offer_id
      where o.owner_id=p_trainer and f.plan_key='complete'
        and c.state in ('processing','payment_pending','scheduled')
  ) coverage;
$$;
revoke all on function commerce_private.complete_client_limit(uuid) from public,anon,authenticated,service_role;

do $migration$
declare definition text;
begin
  definition:=pg_get_functiondef('commerce_private.prepare(uuid,uuid)'::regprocedure);
  if strpos(definition,'insert into commerce_private.customers(owner_id)')=0 then raise exception 'Revisar contratación profesional';end if;
  execute replace(definition,'insert into commerce_private.customers(owner_id)',
    'perform commerce_private.assert_complete_capacity(p_owner,p_offer);'||chr(10)||' insert into commerce_private.customers(owner_id)');

  definition:=pg_get_functiondef('commerce_private.prepare_change(uuid,uuid)'::regprocedure);
  if strpos(definition,'select * into c from commerce_private.plan_changes')=0 then raise exception 'Revisar cambios de plan';end if;
  execute replace(definition,'select * into c from commerce_private.plan_changes',
    'perform commerce_private.assert_complete_capacity(p_owner,p_offer);'||chr(10)||' select * into c from commerce_private.plan_changes');

  definition:=pg_get_functiondef('commerce_private.server(text,jsonb)'::regprocedure);
  if strpos(definition,'if c.state=''quoted'' then')=0 then raise exception 'Revisar confirmación del cambio';end if;
  execute replace(definition,'if c.state=''quoted'' then',
    'if c.state=''quoted'' then'||chr(10)||'   perform commerce_private.assert_complete_capacity(o.owner_id,c.offer_id);');

  definition:=pg_get_functiondef('trainer_private.accept_trainer_invitation_id(uuid)'::regprocedure);
  if strpos(definition,'if used>=v.client_limit then')=0 then raise exception 'Revisar aceptación de invitaciones';end if;
  execute replace(definition,'if used>=v.client_limit then',
    'if used>=least(v.client_limit,coalesce(commerce_private.complete_client_limit(invite.trainer_id),v.client_limit)) then');

  definition:=pg_get_functiondef('commerce_private.status(uuid)'::regprocedure);
  if strpos(definition,'''offers'',')=0 then raise exception 'Revisar estado comercial';end if;
  execute replace(definition,'''offers'',',
    '''active_clients'',commerce_private.active_external_clients(p_owner),''offers'',');
end $migration$;

-- Una única resolución de derechos para las cuotas, el motor y Mi suscripción.
create function commerce_private.pro_sources(p_user_id uuid)
returns table(valid_until timestamptz, source text, environment text)
language sql stable security definer set search_path='' as $$
  select g.ends_at, 'development_manual'::text, null::text
    from public.pro_access_grants g where g.user_id=p_user_id and g.revoked_at is null
      and g.starts_at<=statement_timestamp() and g.ends_at>statement_timestamp()
  union all
  select g.ends_at, 'administrative_gift', null
    from public.pro_gift_grants g where g.user_id=p_user_id and g.revoked_at is null
      and g.starts_at<=statement_timestamp() and (g.ends_at is null or g.ends_at>statement_timestamp())
  union all
  select s.valid_until, 'revenuecat', s.environment from public.revenuecat_pro_state s
    join public.revenuecat_access_settings c on c.singleton and c.environment=s.environment
    where s.user_id=p_user_id and s.active and s.valid_until>statement_timestamp()
  union all
  select i.valid_until, i.source, null from commerce_private.included_pro_sources(p_user_id) i;
$$;
revoke all on function commerce_private.pro_sources(uuid) from public,anon,authenticated,service_role;

create or replace function public.has_pro_access(p_user_id uuid) returns boolean
language sql stable security definer set search_path='' as $$
  select exists(select 1 from commerce_private.pro_sources(p_user_id));
$$;

create or replace function public.pro_access_snapshot(p_user_id uuid) returns jsonb
language sql stable security definer set search_path='' as $$
  with subscription as (
    select s.* from public.revenuecat_pro_state s
      join public.revenuecat_access_settings c on c.singleton and c.environment=s.environment
      where s.user_id=p_user_id and s.active and s.valid_until>statement_timestamp()
  ), sources as (select * from commerce_private.pro_sources(p_user_id)),
  selected as (select * from sources order by valid_until desc nulls first,source limit 1),
  included as (select * from sources where source in ('trainer_plan','trainer_client_plan')
    order by valid_until desc,source limit 1)
  select jsonb_build_object(
    'user_id',p_user_id,'tier',case when exists(select 1 from sources) then 'pro' else 'free' end,
    'checked_at',statement_timestamp(),'valid_until',(select valid_until from selected),
    'source',(select source from selected),'billing_environment',(select environment from selected),
    'trainer_pro_valid_until',(select valid_until from included),
    'trainer_pro_source',(select source from included),
    'subscription',(select jsonb_build_object(
      'product_identifier',s.product_identifier,'store',s.store,'valid_until',s.valid_until,
      'billing_environment',s.environment,
      'last_price_amount',case when s.last_price_observed_at=s.observed_at then s.last_price_amount end,
      'last_price_currency',case when s.last_price_observed_at=s.observed_at then s.last_price_currency end
    ) from subscription s),
    'personal_exercises',(select count(*) from public.exercises where created_by=p_user_id and origin='user'),
    'personal_sessions',(select count(distinct family_id) from public.workout_templates
      where owner_user_id=p_user_id and origin='user' and status <> 'archived'),
    'exercise_limit',case when exists(select 1 from sources) then null else 8 end,
    'session_limit',case when exists(select 1 from sources) then null else 4 end
  );
$$;

-- El listado de administración distingue las tres vías comerciales, incluso
-- cuando una compra de tienda o un regalo coexisten con el plan profesional.
do $migration$
declare definition text;
begin
  definition:=pg_get_functiondef('public.admin_list_pro_accounts(text,uuid,integer)'::regprocedure);
  if strpos(definition,'''military_eligible'',public.military_promotion_eligible_for(p.id)')=0 then
    raise exception 'Revisar el contrato del listado de cuentas';
  end if;
  execute replace(definition,'''military_eligible'',public.military_promotion_eligible_for(p.id)',
    '''military_eligible'',public.military_promotion_eligible_for(p.id),'
    || '''trainer_pro_active'',exists(select 1 from commerce_private.included_pro_sources(p.id))');
end $migration$;

commit;
