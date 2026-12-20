begin;

-- Una campaña detenida conserva las asignaciones, pero deja de ofrecer su
-- contratación en EntrenaOP. El proveedor sigue confirmando compras ya realizadas.
create or replace function public.pro_campaign_redemption_snapshot(p_id uuid) returns jsonb
language sql stable security definer set search_path='' as $$
  select case when not c.enabled or now()<c.starts_at then
    jsonb_build_object('status','unavailable')
  else jsonb_build_object('status',case when r.confirmed_at is not null then 'confirmed'
    when c.ends_at<=now() or (r.store='apple' and a.expires_at<=now()) then 'expired' else 'assigned' end,
    'id',r.id,'name',c.name,'campaign_id',c.id,'store',r.store,'ends_at',c.ends_at,
    'first_price_cents',c.first_price_cents,'renewal_price_cents',c.renewal_price_cents,
    'apple_code',case when r.confirmed_at is null and a.expires_at>now() and c.ends_at>now() then a.code end,
    'google_offer',c.google_offer) end
  from public.pro_campaign_redemptions r join public.pro_campaigns c on c.id=r.campaign_id
  left join public.pro_campaign_apple_codes a on a.code=r.apple_code where r.id=p_id;
$$;

create or replace function public.get_my_pro_campaigns() returns jsonb
language plpgsql stable security definer set search_path='' as $$
begin
  perform public.check_military_promotion(false);
  return coalesce((select jsonb_agg(public.pro_campaign_redemption_snapshot(r.id) order by r.assigned_at desc)
    from public.pro_campaign_redemptions r join public.pro_campaigns c on c.id=r.campaign_id
    where r.user_id=auth.uid() and c.enabled and now()>=c.starts_at and now()<c.ends_at),
    '[]'::jsonb);
end $$;

-- La acreditación vigente es una condición comercial, independiente de Pro.
-- El helper privado se comparte entre la comprobación propia y el resumen ADMIN.
create function public.military_promotion_eligible_for(p_user_id uuid) returns boolean
language sql stable security definer set search_path='' as $$
  select exists(select 1 from public.pro_military_requests r
    join public.pro_military_codes c on c.id=r.promotion_id and c.user_id=r.user_id
    where r.user_id=p_user_id and r.status='approved' and r.verified_until>now()
      and c.revoked_at is null and c.redeemed_at is not null);
$$;
revoke all on function public.military_promotion_eligible_for(uuid) from public,anon,authenticated,service_role;

create or replace function public.has_military_promotion() returns boolean
language plpgsql security definer set search_path='' as $$
begin
  perform public.check_military_promotion(false);
  return public.military_promotion_eligible_for(auth.uid());
end $$;

create or replace function public.admin_list_pro_accounts(
  p_search text default '', p_after_id uuid default null, p_limit integer default 25
) returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare result jsonb;
begin
  if not public.can_manage_pro_accounts() then
    raise exception 'Solo el responsable de cuentas puede gestionar Cuentas y Pro.' using errcode='42501';
  end if;
  if p_limit is null or p_limit not between 1 and 50 or p_search is null or char_length(p_search)>200 then
    raise exception 'Revisa la búsqueda y el tamaño de página.' using errcode='22023';
  end if;
  with candidates as materialized (
    select u.id,u.email from auth.users u join public.profiles p on p.id=u.id
    where u.email is not null and (p_after_id is null or u.id>p_after_id)
      and strpos(lower(u.email),lower(btrim(p_search)))>0
    order by u.id limit p_limit+1
  ), page as (select * from candidates order by id limit p_limit), rows as (
    select p.id,jsonb_build_object(
      'user_id',p.id,'email',p.email,
      'tier',case when public.has_pro_access(p.id) then 'pro' else 'free' end,
      'free_pro_active',exists(select 1 from public.pro_gift_grants g where g.user_id=p.id
        and g.revoked_at is null and g.starts_at<=statement_timestamp()
        and (g.ends_at is null or g.ends_at>statement_timestamp()))
        or exists(select 1 from public.pro_access_grants g where g.user_id=p.id
          and g.revoked_at is null and g.starts_at<=statement_timestamp() and g.ends_at>statement_timestamp()),
      'subscription_active',exists(select 1 from public.revenuecat_pro_state s
        join public.revenuecat_access_settings c on c.singleton and c.environment=s.environment
        where s.user_id=p.id and s.active and s.valid_until>statement_timestamp()),
      'subscription_environment',(select s.environment from public.revenuecat_pro_state s
        join public.revenuecat_access_settings c on c.singleton and c.environment=s.environment
        where s.user_id=p.id and s.active and s.valid_until>statement_timestamp()),
      'trainer_status',case when a.trainer_id is null then 'none'
        when a.suspended then 'suspended'
        when a.enabled and (a.valid_until is null or a.valid_until>statement_timestamp()) then 'active'
        else 'inactive' end,
      'military_eligible',public.military_promotion_eligible_for(p.id)
    ) value from page p left join public.trainer_access a on a.trainer_id=p.id
  )
  select jsonb_build_object('accounts',coalesce((select jsonb_agg(value order by id) from rows),'[]'::jsonb),
    'next_cursor',case when (select count(*) from candidates)>p_limit
      then (select id::text from page order by id desc limit 1) else null end) into result;
  return result;
end $$;

commit;
