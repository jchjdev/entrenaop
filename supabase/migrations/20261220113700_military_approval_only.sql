begin;
-- Los códigos de la primera prueba no son una acreditación militar.
create or replace function public.has_military_promotion() returns boolean
language plpgsql security definer set search_path='' as $$
begin
  perform public.check_military_promotion(false);
  return exists(select 1 from public.pro_military_requests r
    join public.pro_military_codes c on c.id=r.promotion_id and c.user_id=r.user_id
    where r.user_id=auth.uid() and r.status='approved' and r.verified_until>now()
      and c.revoked_at is null and c.redeemed_at is not null);
end $$;

create or replace function public.redeem_military_promotion(p_code text) returns boolean
language plpgsql security definer set search_path='' as $$
begin
  perform public.check_military_promotion(false);
  return false;
end $$;

create or replace function public.admin_military_promotion_status(p_user_id uuid) returns jsonb
language plpgsql security definer set search_path='' as $$
declare status text:='none'; expiry timestamptz;
begin
  perform public.check_military_promotion(true);
  select case when c.revoked_at is not null or c.id is null then 'revoked'
    when r.verified_until<=now() then 'expired' else 'approved' end,r.verified_until into status,expiry
    from public.pro_military_requests r left join public.pro_military_codes c on c.id=r.promotion_id
    where r.user_id=p_user_id and r.status='approved' order by r.reviewed_at desc,r.id desc limit 1;
  return jsonb_build_object('status',coalesce(status,'none'),'expires_at',expiry,'apple_available',0);
end $$;
commit;
