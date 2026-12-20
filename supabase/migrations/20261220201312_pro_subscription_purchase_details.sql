begin;

-- Datos descriptivos de la última compra, sin participar en el derecho Pro.
alter table public.revenuecat_pro_state
  add column last_price_amount numeric,
  add column last_price_currency text,
  add column last_price_observed_at timestamptz,
  add constraint revenuecat_pro_last_price_check check (
    (last_price_amount is null and last_price_currency is null) or
    (last_price_amount is not null and last_price_amount between 0 and 1000000000
      and last_price_currency is not null and last_price_currency ~ '^[A-Z]{3}$'
      and last_price_observed_at is not null)
  );

create or replace function public.pro_access_snapshot(p_user_id uuid) returns jsonb
language sql stable security definer set search_path = '' as $$
  with subscription as (
    select s.* from public.revenuecat_pro_state s
      join public.revenuecat_access_settings c on c.singleton and c.environment=s.environment
      where s.user_id=p_user_id and s.active and s.valid_until > statement_timestamp()
  ), sources as (
    select ends_at valid_until, 'development_manual'::text source, null::text environment
      from public.pro_access_grants where user_id=p_user_id and revoked_at is null
      and starts_at <= statement_timestamp() and ends_at > statement_timestamp()
    union all
    select ends_at, 'administrative_gift', null from public.pro_gift_grants
      where user_id=p_user_id and revoked_at is null and starts_at <= statement_timestamp()
      and (ends_at is null or ends_at > statement_timestamp())
    union all
    select s.valid_until, 'revenuecat', s.environment from subscription s
  ), selected as (select * from sources order by valid_until desc nulls first, source limit 1)
  select jsonb_build_object(
    'user_id',p_user_id,'tier',case when exists(select 1 from sources) then 'pro' else 'free' end,
    'checked_at',statement_timestamp(),'valid_until',(select valid_until from selected),
    'source',(select source from selected),'billing_environment',(select environment from selected),
    'subscription',(select jsonb_build_object(
      'product_identifier',s.product_identifier,'store',s.store,'valid_until',s.valid_until,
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

-- Mantiene las comprobaciones, la idempotencia y las escrituras existentes.
-- El precio solo se asocia a la revisión exacta de la compra confirmada.
create function public.apply_revenuecat_pro_snapshot_with_price(
  p_user_id uuid, p_environment text, p_active boolean,
  p_product_identifier text, p_store text, p_valid_until timestamptz,
  p_observed_at timestamptz, p_price_amount numeric, p_price_currency text,
  p_event_id text default null, p_event_type text default null
) returns jsonb language plpgsql security definer set search_path = '' as $$
declare result jsonb;
begin
  result := public.apply_revenuecat_pro_snapshot(p_user_id,p_environment,p_active,
    p_product_identifier,p_store,p_valid_until,p_observed_at,p_event_id,p_event_type);
  if result is null then return null; end if;

  if not p_active or p_price_amount is null or p_price_currency is null or
    p_price_amount not between 0 and 1000000000 or p_price_currency !~ '^[A-Z]{3}$' then
    p_price_amount := null;
    p_price_currency := null;
  end if;

  update public.revenuecat_pro_state
    set last_price_amount=p_price_amount,last_price_currency=p_price_currency,
        last_price_observed_at=p_observed_at
    where user_id=p_user_id and environment=p_environment and observed_at=p_observed_at
      and active=p_active and product_identifier is not distinct from p_product_identifier
      and store is not distinct from p_store and valid_until is not distinct from p_valid_until;

  return public.pro_access_snapshot(p_user_id);
end $$;

revoke all on function public.apply_revenuecat_pro_snapshot_with_price(
  uuid,text,boolean,text,text,timestamptz,timestamptz,numeric,text,text,text
) from public,anon,authenticated;
grant execute on function public.apply_revenuecat_pro_snapshot_with_price(
  uuid,text,boolean,text,text,timestamptz,timestamptz,numeric,text,text,text
) to service_role;

commit;
