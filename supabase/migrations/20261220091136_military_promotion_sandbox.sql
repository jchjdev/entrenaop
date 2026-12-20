-- Canje de prueba: la cuenta y la oferta se validan en servidor; no concede Pro.
begin;
create table public.pro_military_codes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  code_hash bytea not null unique,
  issued_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default (now() + interval '30 days'),
  redeemed_at timestamptz,
  revoked_at timestamptz
);
create unique index pro_military_codes_current on public.pro_military_codes(user_id)
  where revoked_at is null;
create table public.pro_military_apple_codes (
  code text primary key,
  expires_at timestamptz not null,
  assigned_at timestamptz,
  promotion_id uuid unique references public.pro_military_codes(id) on delete set null
);
alter table public.pro_military_codes enable row level security;
alter table public.pro_military_apple_codes enable row level security;
revoke all on public.pro_military_codes, public.pro_military_apple_codes from public, anon, authenticated;

create function public.check_military_promotion(p_admin boolean) returns void
language plpgsql security definer set search_path='' as $$
begin
  if auth.uid() is null or
     (select environment from public.revenuecat_access_settings where singleton) is distinct from 'SANDBOX'
     or (p_admin and not coalesce(public.can_manage_pro_accounts(), false)) then
    raise insufficient_privilege;
  end if;
end $$;

create function public.admin_military_promotion_status(p_user_id uuid) returns jsonb
language plpgsql security definer set search_path='' as $$
declare promo public.pro_military_codes;
begin
  perform public.check_military_promotion(true);
  select * into promo from public.pro_military_codes
    where user_id=p_user_id and revoked_at is null;
  return jsonb_build_object('status', case when promo.id is null then 'none'
    when promo.expires_at <= now() then 'expired'
    when promo.redeemed_at is not null then 'redeemed' else 'issued' end,
    'expires_at',promo.expires_at,
    'apple_available',(select count(*) from public.pro_military_apple_codes
      where assigned_at is null and expires_at > now()));
end $$;

create function public.admin_issue_military_promotion(p_user_id uuid) returns text
language plpgsql security definer set search_path='' as $$
declare secret text;
begin
  perform public.check_military_promotion(true);
  perform 1 from auth.users where id=p_user_id for update;
  if not found then raise exception 'Cuenta inexistente'; end if;
  update public.pro_military_codes set revoked_at=now()
    where user_id=p_user_id and revoked_at is null;
  secret := 'OP-' || upper(encode(extensions.gen_random_bytes(12),'hex'));
  insert into public.pro_military_codes(user_id,code_hash,issued_by)
    values(p_user_id,extensions.digest(secret,'sha256'),auth.uid());
  return secret;
end $$;

create function public.admin_revoke_military_promotion(p_user_id uuid) returns void
language plpgsql security definer set search_path='' as $$
begin
  perform public.check_military_promotion(true);
  perform 1 from auth.users where id=p_user_id for update;
  update public.pro_military_codes set revoked_at=now()
    where user_id=p_user_id and revoked_at is null;
end $$;

create function public.admin_import_military_apple_codes(p_codes text[],p_expires_at timestamptz) returns integer
language plpgsql security definer set search_path='' as $$
declare inserted integer;
begin
  perform public.check_military_promotion(true);
  if coalesce(cardinality(p_codes),0) not between 1 and 500
     or p_expires_at is null or p_expires_at <= now()
     or p_expires_at > now() + interval '6 months'
     or exists(select 1 from unnest(p_codes) c where c is null or c !~ '^[A-Za-z0-9]{6,80}$') then
    raise exception 'Revisa los códigos y su fecha de caducidad';
  end if;
  insert into public.pro_military_apple_codes(code,expires_at)
    select upper(c),p_expires_at from unnest(p_codes) c on conflict do nothing;
  get diagnostics inserted = row_count;
  return inserted;
end $$;

create function public.redeem_military_promotion(p_code text) returns boolean
language plpgsql security definer set search_path='' as $$
begin
  perform public.check_military_promotion(false);
  if p_code is null or length(p_code)>100 then return false; end if;
  update public.pro_military_codes set redeemed_at=coalesce(redeemed_at,now())
    where user_id=auth.uid() and revoked_at is null and expires_at>now()
      and code_hash=extensions.digest(upper(trim(p_code)),'sha256');
  return found;
end $$;

create function public.has_military_promotion() returns boolean
language plpgsql security definer set search_path='' as $$
begin
  perform public.check_military_promotion(false);
  return exists(select 1 from public.pro_military_codes where user_id=auth.uid()
    and redeemed_at is not null and revoked_at is null and expires_at>now());
end $$;

create function public.claim_military_apple_code() returns text
language plpgsql security definer set search_path='' as $$
declare promo_id uuid; native_code text;
begin
  perform public.check_military_promotion(false);
  select id into promo_id from public.pro_military_codes where user_id=auth.uid()
    and redeemed_at is not null and revoked_at is null and expires_at>now() for update;
  if promo_id is null then raise insufficient_privilege; end if;
  select code into native_code from public.pro_military_apple_codes
    where promotion_id=promo_id and expires_at>now();
  if native_code is not null then return native_code; end if;
  -- Un código entregado nunca vuelve a estar disponible para otra cuenta.
  update public.pro_military_apple_codes set promotion_id=null where promotion_id=promo_id;
  select code into native_code from public.pro_military_apple_codes
    where assigned_at is null and expires_at>now() order by expires_at,code
    limit 1 for update skip locked;
  if native_code is null then return null; end if;
  update public.pro_military_apple_codes set promotion_id=promo_id, assigned_at=now()
    where code=native_code;
  return native_code;
end $$;

revoke all on function public.check_military_promotion(boolean) from public,anon,authenticated;
revoke all on function public.admin_military_promotion_status(uuid),
  public.admin_issue_military_promotion(uuid), public.admin_revoke_military_promotion(uuid),
  public.admin_import_military_apple_codes(text[],timestamptz), public.redeem_military_promotion(text),
  public.has_military_promotion(), public.claim_military_apple_code() from public,anon;
grant execute on function public.admin_military_promotion_status(uuid),
  public.admin_issue_military_promotion(uuid), public.admin_revoke_military_promotion(uuid),
  public.admin_import_military_apple_codes(text[],timestamptz), public.redeem_military_promotion(text),
  public.has_military_promotion(), public.claim_military_apple_code() to authenticated;
commit;
