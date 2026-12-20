-- La verificación administrativa habilita la tarifa recurrente de pruebas.
begin;
create table public.pro_military_requests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  requested_at timestamptz not null default now(),
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  reviewed_by uuid references auth.users(id) on delete set null,
  reviewed_at timestamptz,
  verification_method text check (verification_method in ('institutional_email','redacted_evidence','known_person')),
  verified_until timestamptz,
  promotion_id uuid references public.pro_military_codes(id) on delete set null,
  check ((status='pending' and reviewed_at is null and verification_method is null and verified_until is null)
      or (status='rejected' and reviewed_at is not null and verification_method is null and verified_until is null)
      or (status='approved' and reviewed_at is not null and verification_method is not null and verified_until is not null))
);
create unique index pro_military_request_pending on public.pro_military_requests(user_id) where status='pending';
create index pro_military_request_history on public.pro_military_requests(user_id,requested_at desc);
alter table public.pro_military_requests enable row level security;
revoke all on public.pro_military_requests from public,anon,authenticated;

create or replace function public.has_military_promotion() returns boolean
language plpgsql security definer set search_path='' as $$
begin
  perform public.check_military_promotion(false);
  return exists(select 1 from public.pro_military_codes c where c.user_id=auth.uid()
    and c.redeemed_at is not null and c.revoked_at is null and
    (exists(select 1 from public.pro_military_requests r
      where r.promotion_id=c.id and r.user_id=c.user_id and r.status='approved' and r.verified_until>now())
      or (c.expires_at>now() and not exists(select 1 from public.pro_military_requests r
        where r.promotion_id=c.id and r.user_id=c.user_id and r.status='approved'))));
end $$;

create function public.get_my_military_request() returns jsonb
language plpgsql security definer set search_path='' as $$
declare req public.pro_military_requests; current_status text;
begin
  perform public.check_military_promotion(false);
  select * into req from public.pro_military_requests where user_id=auth.uid()
    order by requested_at desc,id desc limit 1;
  current_status := case when req.id is null then 'none'
    when req.status='approved' and (req.verified_until<=now() or not exists(
      select 1 from public.pro_military_codes c where c.id=req.promotion_id and c.revoked_at is null))
      then 'expired' else req.status end;
  return jsonb_build_object('id',req.id,'status',current_status,'requested_at',req.requested_at,
    'verified_until',req.verified_until,'eligible',public.has_military_promotion());
end $$;

create function public.submit_military_request(p_declared_active boolean) returns jsonb
language plpgsql security definer set search_path='' as $$
begin
  perform public.check_military_promotion(false);
  if p_declared_active is distinct from true then raise invalid_parameter_value; end if;
  perform 1 from auth.users where id=auth.uid() for update;
  if public.has_military_promotion() then return public.get_my_military_request(); end if;
  insert into public.pro_military_requests(user_id) values(auth.uid())
    on conflict(user_id) where status='pending' do nothing;
  return public.get_my_military_request();
end $$;

create function public.admin_list_military_requests() returns jsonb
language plpgsql stable security definer set search_path='' as $$
begin
  perform public.check_military_promotion(true);
  return jsonb_build_object(
    'count',(select count(*) from public.pro_military_requests where status='pending'),
    'requests',coalesce((select jsonb_agg(to_jsonb(q) order by q.requested_at,q.id)
      from (select r.id,r.requested_at,u.email from public.pro_military_requests r
        join auth.users u on u.id=r.user_id where r.status='pending'
        order by r.requested_at,r.id limit 100) q),'[]'::jsonb));
end $$;

create or replace function public.admin_military_promotion_status(p_user_id uuid) returns jsonb
language plpgsql security definer set search_path='' as $$
declare promo public.pro_military_codes; verification public.pro_military_requests;
begin
  perform public.check_military_promotion(true);
  select * into promo from public.pro_military_codes where user_id=p_user_id and revoked_at is null;
  select * into verification from public.pro_military_requests where promotion_id=promo.id
    and status='approved' order by reviewed_at desc limit 1;
  return jsonb_build_object('status',case when promo.id is null then 'none'
    when verification.id is not null then case when verification.verified_until>now() then 'approved' else 'expired' end
    when promo.expires_at<=now() then 'expired'
    when promo.redeemed_at is not null then 'redeemed' else 'issued' end,
    'expires_at',coalesce(verification.verified_until,promo.expires_at),
    'apple_available',0);
end $$;

create function public.admin_review_military_requests(p_ids uuid[],p_approve boolean,p_method text default null)
returns integer language plpgsql security definer set search_path='' as $$
declare selected public.pro_military_requests; promo_id uuid; changed integer:=0;
begin
  perform public.check_military_promotion(true);
  if coalesce(cardinality(p_ids),0) not between 1 and 100 or p_approve is null
    or exists(select 1 from unnest(p_ids) a where a is null)
    or (p_approve and (p_method is null or p_method not in ('institutional_email','redacted_evidence','known_person')))
    or (not p_approve and p_method is not null)
    or (select count(distinct x) from unnest(p_ids) x) <> cardinality(p_ids)
    or (select count(*) from public.pro_military_requests where id=any(p_ids)) <> cardinality(p_ids)
    then raise invalid_parameter_value; end if;
  -- Bloqueo en el mismo orden que la emisión individual de códigos.
  for selected in select * from public.pro_military_requests where id=any(p_ids) order by user_id,id loop
    perform 1 from auth.users where id=selected.user_id for update;
    select * into selected from public.pro_military_requests where id=selected.id for update;
    if selected.status<>'pending' then continue; end if;
    promo_id:=null;
    if p_approve then
      -- La entrega se realiza en su cuenta: el código personal queda validado
      -- automáticamente, sin distribuir un secreto por correo.
      perform public.admin_issue_military_promotion(selected.user_id);
      update public.pro_military_codes set redeemed_at=now()
        where user_id=selected.user_id and revoked_at is null returning id into promo_id;
    end if;
    update public.pro_military_requests set status=case when p_approve then 'approved' else 'rejected' end,
      reviewed_by=auth.uid(),reviewed_at=now(),verification_method=p_method,
      verified_until=case when p_approve then now()+interval '1 year' end,promotion_id=promo_id
      where id=selected.id;
    changed:=changed+1;
  end loop;
  return changed;
end $$;

-- El canje temporal pertenece a la primera prueba. Los usuarios existentes
-- conservan su código de EntrenaOP y pueden contratar la tarifa recurrente.
create or replace function public.claim_military_apple_code() returns text
language plpgsql security definer set search_path='' as $$
begin
  perform public.check_military_promotion(false);
  if not public.has_military_promotion() then raise insufficient_privilege; end if;
  return null;
end $$;

-- El derecho Pro de una compra real del proveedor se conserva incluso si
-- después cambia la situación administrativa. Se identifica el producto propio.
alter table public.revenuecat_pro_state drop constraint revenuecat_pro_state_check;
alter table public.revenuecat_pro_state add constraint revenuecat_pro_state_check
  check (not active or (valid_until is not null and product_identifier is not null and store is not null and
    product_identifier in ('entrenaop_pro_monthly','entrenaop_pro_annual','entrenaop_pro_military_annual') and
    store in ('test_store','app_store','play_store')));
do $$
declare d text;
begin
  d:=pg_get_functiondef('public.apply_revenuecat_pro_snapshot(uuid,text,boolean,text,text,timestamptz,timestamptz,text,text)'::regprocedure);
  if position('''entrenaop_pro_monthly'',''entrenaop_pro_annual''' in d)=0 then
    raise exception 'Contrato de conciliación inesperado';
  end if;
  execute replace(d,'''entrenaop_pro_monthly'',''entrenaop_pro_annual''','''entrenaop_pro_monthly'',''entrenaop_pro_annual'',''entrenaop_pro_military_annual''');
end $$;
revoke all on function public.get_my_military_request(),public.submit_military_request(boolean),
  public.admin_list_military_requests(),public.admin_review_military_requests(uuid[],boolean,text) from public,anon;
grant execute on function public.get_my_military_request(),public.submit_military_request(boolean),
  public.admin_list_military_requests(),public.admin_review_military_requests(uuid[],boolean,text) to authenticated;
commit;
