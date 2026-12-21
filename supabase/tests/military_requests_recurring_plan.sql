-- Lote, límites, privacidad y derecho Pro verificado exclusivamente por proveedor.
begin;
do $$
declare a uuid:=gen_random_uuid(); u uuid:=gen_random_uuid(); v uuid:=gen_random_uuid(); w uuid:=gen_random_uuid();
begin
 insert into auth.users(id,email) values(a,'military-review-admin@example.invalid'),
   (u,'military-review-user@example.invalid'),(v,'military-review-other@example.invalid'),(w,'military-review-rejected@example.invalid');
 insert into public.admin_permissions(user_id,reason) values(a,'Administrador ensayo solicitudes');
 update public.commercial_access_settings set account_manager_user_id=a;
 update public.revenuecat_access_settings set environment='SANDBOX';
 perform set_config('military.review.admin',a::text,true);
 perform set_config('military.review.user',u::text,true);
 perform set_config('military.review.other',v::text,true);
 perform set_config('military.review.rejected',w::text,true);
 perform set_config('request.jwt.claim.sub',u::text,true);
end $$;
set local role authenticated;
do $$
declare one uuid; two uuid; rejected uuid;
begin
 begin perform public.submit_military_request(false); raise exception 'Solicitud sin declaración'; exception when invalid_parameter_value then null;end;
 one:=(public.submit_military_request(true)->>'id')::uuid;
 if public.submit_military_request(true)->>'id'<>one::text or public.has_military_promotion() then
   raise exception 'Solicitud duplicada o elegibilidad prematura';end if;
 begin perform public.admin_review_military_requests(array[one],true,'institutional_email');raise exception 'Autoaprobación';exception when insufficient_privilege then null;end;
 begin perform public.admin_authorize_military_account(current_setting('military.review.user')::uuid,'known_person');raise exception 'Autorización directa sin permiso';exception when insufficient_privilege then null;end;
 begin perform public.admin_list_military_requests();raise exception 'Listado expuesto';exception when insufficient_privilege then null;end;
 perform set_config('request.jwt.claim.sub',current_setting('military.review.other'),true);
 two:=(public.submit_military_request(true)->>'id')::uuid;
 if two=one then raise exception 'Solicitud cruzada';end if;
 perform set_config('request.jwt.claim.sub',current_setting('military.review.rejected'),true);
 rejected:=(public.submit_military_request(true)->>'id')::uuid;
 perform set_config('request.jwt.claim.sub',current_setting('military.review.admin'),true);
 if not exists(select 1 from jsonb_array_elements(public.admin_list_military_requests()->'requests') x where x->>'id'=one::text) then raise exception 'Sin solicitud';end if;
 begin perform public.admin_review_military_requests(array[one,two],true,null);raise exception 'Aprobación sin método';exception when invalid_parameter_value then null;end;
 if public.admin_review_military_requests(array[one,two],true,'institutional_email')<>2
   or public.admin_review_military_requests(array[one,two],true,'institutional_email')<>0
   then raise exception 'Lote no idempotente';end if;
 if public.admin_review_military_requests(array[rejected],false,null)<>1 then raise exception 'Rechazo fallido';end if;
 perform set_config('request.jwt.claim.sub',current_setting('military.review.user'),true);
 if not public.has_military_promotion() or public.get_my_military_request()->>'status'<>'approved'
   or public.get_my_pro_access()->>'tier'<>'free' then raise exception 'Aprobación incorrecta';end if;
 if public.claim_military_apple_code() is not null then raise exception 'Oferta temporal todavía disponible';end if;
 perform set_config('request.jwt.claim.sub',current_setting('military.review.rejected'),true);
 if public.has_military_promotion() or public.get_my_military_request()->>'status'<>'rejected' then raise exception 'Rechazo incorrecto';end if;
 begin perform 1 from public.pro_military_requests;raise exception 'Lectura directa';exception when insufficient_privilege then null;end;
 perform set_config('request.jwt.claim.sub',current_setting('military.review.admin'),true);
 perform public.admin_authorize_military_account(current_setting('military.review.rejected')::uuid,'known_person');
 perform public.admin_authorize_military_account(current_setting('military.review.rejected')::uuid,'known_person');
 perform set_config('request.jwt.claim.sub',current_setting('military.review.rejected'),true);
 if not public.has_military_promotion() or public.get_my_pro_access()->>'tier'<>'free' then raise exception 'Autorización directa incorrecta';end if;
end $$;
reset role;
-- Tras los 30 días del código, una verificación anual aún habilita la tarifa.
update public.pro_military_codes set expires_at=now()-interval '1 second'
 where user_id=current_setting('military.review.user')::uuid;
set local role authenticated;
select set_config('request.jwt.claim.sub',current_setting('military.review.user'),true);
do $$ begin if not public.has_military_promotion() then raise exception 'Verificación anual perdida';end if;end $$;
reset role;
select public.apply_revenuecat_pro_snapshot(current_setting('military.review.user')::uuid,'SANDBOX',true,
 'entrenaop_pro_military_annual','app_store',now()+interval '1 day',now(),null,null);
set local role authenticated;
do $$ begin if public.get_my_pro_access()->>'tier'<>'pro' then raise exception 'Producto militar no reconocido';end if;end $$;
reset role;
do $$ begin
  begin
    perform public.apply_revenuecat_pro_snapshot(current_setting('military.review.user')::uuid,'SANDBOX',true,
      'entrenaop_pro_military_annual_apple','play_store',now()+interval '1 day',clock_timestamp(),null,null);
    raise exception 'Producto Apple aceptado en Google Play';
  exception when invalid_parameter_value then null;end;
end $$;
select public.apply_revenuecat_pro_snapshot(current_setting('military.review.user')::uuid,'SANDBOX',true,
 'entrenaop_pro_military_annual_apple','app_store',now()+interval '1 day',clock_timestamp(),null,null);
set local role authenticated;
do $$ begin
 if public.get_my_pro_access()->>'tier'<>'pro' or public.get_my_pro_access()->'subscription'->>'product_identifier'<>'entrenaop_pro_military_annual_apple'
 then raise exception 'Producto Apple del grupo especial no reconocido';end if;
end $$;
reset role;
update public.pro_military_requests set verified_until=now()-interval '1 second'
 where user_id=current_setting('military.review.user')::uuid;
set local role authenticated;
do $$ begin
 if public.has_military_promotion() or public.get_my_military_request()->>'status'<>'expired' then raise exception 'Verificación vencida aceptada';end if;
 if public.get_my_pro_access()->>'tier'<>'pro' then raise exception 'Se retira un periodo pagado';end if;
end $$;
reset role;
rollback;
