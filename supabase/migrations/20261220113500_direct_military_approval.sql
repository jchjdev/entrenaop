begin;

-- Una cuenta conocida también puede acreditarse desde su propia ficha.
create function public.admin_authorize_military_account(p_user_id uuid, p_method text)
returns void language plpgsql security definer set search_path='' as $$
declare request_id uuid;
begin
  perform public.check_military_promotion(true);
  if p_method is null or p_method not in ('institutional_email','redacted_evidence','known_person') then
    raise invalid_parameter_value;
  end if;
  perform 1 from auth.users where id=p_user_id for update;
  if not found then raise invalid_parameter_value; end if;
  if public.admin_military_promotion_status(p_user_id)->>'status' = 'approved' then return; end if;
  insert into public.pro_military_requests(user_id) values(p_user_id)
    on conflict(user_id) where status='pending' do nothing;
  select id into request_id from public.pro_military_requests
    where user_id=p_user_id and status='pending';
  perform public.admin_review_military_requests(array[request_id],true,p_method);
end $$;

revoke all on function public.admin_authorize_military_account(uuid,text) from public,anon;
grant execute on function public.admin_authorize_military_account(uuid,text) to authenticated;
commit;
