-- Campañas de prueba sobre la suscripción anual ordinaria. Cada asignación
-- consume una plaza irrevocable mientras el código nativo pueda ser usado.
begin;
create table public.pro_campaigns (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 100),
  max_uses integer not null check (max_uses between 1 and 100000),
  starts_at timestamptz not null,
  ends_at timestamptz not null check (ends_at>starts_at),
  first_price_cents integer not null check (first_price_cents>0),
  renewal_price_cents integer not null check (renewal_price_cents>first_price_cents),
  apple_offer text not null unique check (char_length(apple_offer) between 1 and 100),
  google_offer text not null unique check (google_offer ~ '^[a-z0-9][a-z0-9-]{0,62}$'),
  enabled boolean not null default false,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);
create table public.pro_campaign_codes (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.pro_campaigns(id),
  code_hash bytea not null unique,
  shared_code text,
  max_uses integer not null check (max_uses between 1 and 100000),
  created_at timestamptz not null default now(),
  check (shared_code is not null or max_uses=1)
);
create index pro_campaign_codes_campaign on public.pro_campaign_codes(campaign_id);
create table public.pro_campaign_apple_codes (
  code text primary key,
  campaign_id uuid not null references public.pro_campaigns(id),
  expires_at timestamptz not null,
  assigned_at timestamptz
);
create index pro_campaign_apple_available on public.pro_campaign_apple_codes(campaign_id,expires_at) where assigned_at is null;
create table public.pro_campaign_redemptions (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.pro_campaigns(id),
  code_id uuid not null references public.pro_campaign_codes(id),
  user_id uuid references auth.users(id) on delete set null,
  store text not null check (store in ('apple','google')),
  apple_code text unique references public.pro_campaign_apple_codes(code),
  assigned_at timestamptz not null default now(),
  confirmed_at timestamptz,
  transaction_id text,
  unique(campaign_id,user_id),
  unique(store,transaction_id),
  check ((store='apple')=(apple_code is not null)),
  check ((confirmed_at is null)=(transaction_id is null))
);
create index pro_campaign_redemptions_code on public.pro_campaign_redemptions(code_id);
create index pro_campaign_redemptions_user on public.pro_campaign_redemptions(user_id);
alter table public.pro_campaigns enable row level security;
alter table public.pro_campaign_codes enable row level security;
alter table public.pro_campaign_apple_codes enable row level security;
alter table public.pro_campaign_redemptions enable row level security;
revoke all on public.pro_campaigns,public.pro_campaign_codes,public.pro_campaign_apple_codes,
  public.pro_campaign_redemptions from public,anon,authenticated;

create function public.admin_create_pro_campaign(p_name text,p_code text,p_max_uses integer,
 p_starts_at timestamptz,p_ends_at timestamptz,p_first_price_cents integer,p_renewal_price_cents integer,
 p_apple_offer text,p_google_offer text) returns uuid
language plpgsql security definer set search_path='' as $$
declare campaign_id uuid; normalized text:=upper(trim(p_code));
begin
  perform public.check_military_promotion(true);
  if p_ends_at is null or p_ends_at<=now() or p_ends_at>now()+interval '1 year'
    or (normalized is not null and normalized !~ '^[A-Z0-9][A-Z0-9-]{2,63}$') then raise invalid_parameter_value; end if;
  insert into public.pro_campaigns(name,max_uses,starts_at,ends_at,first_price_cents,renewal_price_cents,
    apple_offer,google_offer,created_by) values(trim(p_name),p_max_uses,p_starts_at,p_ends_at,
      p_first_price_cents,p_renewal_price_cents,trim(p_apple_offer),trim(p_google_offer),auth.uid()) returning id into campaign_id;
  if normalized is not null then
    insert into public.pro_campaign_codes(campaign_id,code_hash,shared_code,max_uses)
      values(campaign_id,extensions.digest(normalized,'sha256'),normalized,p_max_uses);
  end if;
  return campaign_id;
end $$;

create function public.admin_list_pro_campaigns() returns jsonb
language plpgsql stable security definer set search_path='' as $$
begin
  perform public.check_military_promotion(true);
  return coalesce((select jsonb_agg(to_jsonb(q) order by q.created_at desc) from (
      select c.id,c.name,c.max_uses,c.starts_at,c.ends_at,c.first_price_cents,c.renewal_price_cents,
        c.apple_offer,c.google_offer,c.enabled,c.created_at,
        (select shared_code from public.pro_campaign_codes k where k.campaign_id=c.id and shared_code is not null limit 1) shared_code,
        (select count(*) from public.pro_campaign_codes k where k.campaign_id=c.id and shared_code is null) personal_codes,
        (select count(*) from public.pro_campaign_redemptions r where r.campaign_id=c.id) assigned,
        (select count(*) from public.pro_campaign_redemptions r where r.campaign_id=c.id and confirmed_at is not null) confirmed,
        (select count(*) from public.pro_campaign_apple_codes a where a.campaign_id=c.id and assigned_at is null and expires_at>now()) apple_available
      from public.pro_campaigns c) q),'[]'::jsonb);
end $$;

create function public.admin_set_pro_campaign_enabled(p_campaign_id uuid,p_enabled boolean) returns void
language plpgsql security definer set search_path='' as $$
begin
  perform public.check_military_promotion(true);
  update public.pro_campaigns set enabled=p_enabled where id=p_campaign_id and (not p_enabled or ends_at>now());
  if not found then raise invalid_parameter_value; end if;
end $$;

create function public.admin_issue_pro_campaign_codes(p_campaign_id uuid,p_count integer) returns text[]
language plpgsql security definer set search_path='' as $$
declare c public.pro_campaigns; secret text; result text[]:='{}';
begin
  perform public.check_military_promotion(true);
  select * into c from public.pro_campaigns where id=p_campaign_id for update;
  if c.id is null or c.ends_at<=now() or p_count is null or p_count not between 1 and 500
    or p_count > c.max_uses-(select count(*) from public.pro_campaign_codes where campaign_id=c.id and shared_code is null)
    then raise invalid_parameter_value; end if;
  for i in 1..p_count loop
    secret:='OPC-'||upper(encode(extensions.gen_random_bytes(12),'hex'));
    insert into public.pro_campaign_codes(campaign_id,code_hash,max_uses) values(c.id,extensions.digest(secret,'sha256'),1);
    result:=array_append(result,secret);
  end loop;
  return result;
end $$;

create function public.admin_import_pro_campaign_apple_codes(p_campaign_id uuid,p_codes text[],p_expires_at timestamptz) returns integer
language plpgsql security definer set search_path='' as $$
declare c public.pro_campaigns; inserted integer;
begin
  perform public.check_military_promotion(true);
  select * into c from public.pro_campaigns where id=p_campaign_id for update;
  if c.id is null or coalesce(cardinality(p_codes),0) not between 1 and 500
    or p_expires_at is null or p_expires_at<=now() or p_expires_at>least(c.ends_at,now()+interval '6 months')
    or exists(select 1 from unnest(p_codes) x where x is null or x !~ '^[A-Za-z0-9]{6,80}$')
    or exists(select 1 from public.pro_military_apple_codes a where a.code=any(p_codes))
    or exists(select 1 from public.pro_campaign_apple_codes a where a.code=any(p_codes) and a.campaign_id<>c.id)
    then raise invalid_parameter_value; end if;
  insert into public.pro_campaign_apple_codes(code,campaign_id,expires_at)
    select distinct x,c.id,p_expires_at from unnest(p_codes) x on conflict(code) do nothing;
  get diagnostics inserted=row_count;
  return inserted;
end $$;

create function public.pro_campaign_redemption_snapshot(p_id uuid) returns jsonb
language sql stable security definer set search_path='' as $$
  select jsonb_build_object('status',case when r.confirmed_at is not null then 'confirmed'
    when c.ends_at<=now() or (r.store='apple' and a.expires_at<=now()) then 'expired' else 'assigned' end,
    'id',r.id,'name',c.name,'campaign_id',c.id,'store',r.store,'ends_at',c.ends_at,
    'first_price_cents',c.first_price_cents,'renewal_price_cents',c.renewal_price_cents,
    'apple_code',case when r.confirmed_at is null and a.expires_at>now() and c.ends_at>now() then a.code end,
    'google_offer',c.google_offer)
  from public.pro_campaign_redemptions r join public.pro_campaigns c on c.id=r.campaign_id
  left join public.pro_campaign_apple_codes a on a.code=r.apple_code where r.id=p_id;
$$;

create function public.get_my_pro_campaigns() returns jsonb
language plpgsql stable security definer set search_path='' as $$
begin
  perform public.check_military_promotion(false);
  return coalesce((select jsonb_agg(public.pro_campaign_redemption_snapshot(r.id) order by r.assigned_at desc)
    from public.pro_campaign_redemptions r where r.user_id=auth.uid()),'[]'::jsonb);
end $$;

create function public.redeem_pro_campaign(p_code text,p_store text) returns jsonb
language plpgsql security definer set search_path='' as $$
declare c public.pro_campaigns; k public.pro_campaign_codes; redemption_id uuid; native_code text;
begin
  perform public.check_military_promotion(false);
  if p_store is null or p_store not in ('apple','google') or p_code is null or length(p_code)>100 then raise invalid_parameter_value; end if;
  select * into k from public.pro_campaign_codes where code_hash=extensions.digest(upper(trim(p_code)),'sha256');
  if k.id is null then return jsonb_build_object('status','not_found'); end if;
  -- Serializa todas las asignaciones de cada campaña, incluso entre tiendas.
  select * into c from public.pro_campaigns where id=k.campaign_id for update;
  select id into redemption_id from public.pro_campaign_redemptions where campaign_id=c.id and user_id=auth.uid();
  if redemption_id is not null then return public.pro_campaign_redemption_snapshot(redemption_id); end if;
  if not c.enabled or now()<c.starts_at or now()>=c.ends_at then return jsonb_build_object('status','unavailable'); end if;
  if public.has_pro_access(auth.uid()) then return jsonb_build_object('status','active_pro'); end if;
  if (select count(*) from public.pro_campaign_redemptions where campaign_id=c.id)>=c.max_uses
    or (select count(*) from public.pro_campaign_redemptions where code_id=k.id)>=k.max_uses then
    return jsonb_build_object('status','sold_out'); end if;
  if p_store='apple' then
    select code into native_code from public.pro_campaign_apple_codes where campaign_id=c.id and assigned_at is null and expires_at>now()
      order by expires_at,code limit 1 for update;
    if native_code is null then return jsonb_build_object('status','apple_unavailable'); end if;
    update public.pro_campaign_apple_codes set assigned_at=now() where code=native_code;
  end if;
  insert into public.pro_campaign_redemptions(campaign_id,code_id,user_id,store,apple_code)
    values(c.id,k.id,auth.uid(),p_store,native_code) returning id into redemption_id;
  return public.pro_campaign_redemption_snapshot(redemption_id);
end $$;

create function public.get_my_pro_campaign_purchase(p_redemption_id uuid,p_store text) returns jsonb
language plpgsql stable security definer set search_path='' as $$
begin
  perform public.check_military_promotion(false);
  if not exists(select 1 from public.pro_campaign_redemptions r where r.id=p_redemption_id and r.user_id=auth.uid() and r.store=p_store) then
    raise insufficient_privilege;
  end if;
  return public.pro_campaign_redemption_snapshot(p_redemption_id);
end $$;

-- Únicamente la notificación autenticada de RevenueCat, ya conciliada, confirma
-- una compra de campaña. La compra normal concede Pro, pero no cuenta aquí.
create function public.record_pro_campaign_purchase(p_user_id uuid,p_event_id text,p_store text,p_product text,
 p_offer text,p_transaction_id text,p_purchased_at timestamptz) returns void
language plpgsql security definer set search_path='' as $$
begin
  if (select environment from public.revenuecat_access_settings where singleton) is distinct from 'SANDBOX'
    or p_store not in ('apple','google') or p_offer is null or p_transaction_id is null or p_purchased_at is null
    or (p_store='apple' and p_product<>'entrenaop_pro_annual')
    or (p_store='google' and p_product not in ('entrenaop_pro_annual','entrenaop_pro_annual:annual'))
    or not exists(select 1 from public.revenuecat_processed_events e where e.event_id=p_event_id and e.user_id=p_user_id
      and e.event_type in ('INITIAL_PURCHASE','RENEWAL','PRODUCT_CHANGE')) then return; end if;
  update public.pro_campaign_redemptions r set confirmed_at=p_purchased_at,transaction_id=p_transaction_id
    from public.pro_campaigns c where c.id=r.campaign_id and r.user_id=p_user_id and r.store=p_store
    and r.confirmed_at is null and p_purchased_at>=r.assigned_at
    and (case when p_store='apple' then p_offer in (c.apple_offer,r.apple_code) else p_offer=c.google_offer end)
    and not exists(select 1 from public.pro_campaign_redemptions other where other.store=p_store and other.transaction_id=p_transaction_id);
end $$;

revoke all on function public.pro_campaign_redemption_snapshot(uuid),public.record_pro_campaign_purchase(uuid,text,text,text,text,text,timestamptz)
  from public,anon,authenticated;
grant execute on function public.record_pro_campaign_purchase(uuid,text,text,text,text,text,timestamptz) to service_role;
revoke all on function public.admin_create_pro_campaign(text,text,integer,timestamptz,timestamptz,integer,integer,text,text),
  public.admin_list_pro_campaigns(),public.admin_set_pro_campaign_enabled(uuid,boolean),public.admin_issue_pro_campaign_codes(uuid,integer),
  public.admin_import_pro_campaign_apple_codes(uuid,text[],timestamptz),public.get_my_pro_campaigns(),public.redeem_pro_campaign(text,text),
  public.get_my_pro_campaign_purchase(uuid,text) from public,anon;
grant execute on function public.admin_create_pro_campaign(text,text,integer,timestamptz,timestamptz,integer,integer,text,text),
  public.admin_list_pro_campaigns(),public.admin_set_pro_campaign_enabled(uuid,boolean),public.admin_issue_pro_campaign_codes(uuid,integer),
  public.admin_import_pro_campaign_apple_codes(uuid,text[],timestamptz),public.get_my_pro_campaigns(),public.redeem_pro_campaign(text,text),
  public.get_my_pro_campaign_purchase(uuid,text) to authenticated;
commit;
