-- La elegibilidad no es un derecho Pro y no se comparte entre cuentas.
begin;
do $$
declare u uuid := gen_random_uuid(); a uuid := gen_random_uuid(); other_user uuid := gen_random_uuid();
begin
  insert into auth.users(id,email) values(u,'military-fixture@example.invalid'),
    (a,'military-admin-fixture@example.invalid'),(other_user,'military-other-fixture@example.invalid');
  insert into public.admin_permissions(user_id,reason) values(a,'Administrador ensayo militar');
  update public.commercial_access_settings set account_manager_user_id=a;
  update public.revenuecat_access_settings set environment='SANDBOX';
  perform set_config('military.user',u::text,true);
  perform set_config('military.admin',a::text,true);
  perform set_config('military.other',other_user::text,true);
  perform set_config('request.jwt.claim.sub',a::text,true);
end $$;
set local role authenticated;
do $$
declare secret text;
begin
  secret:=public.admin_issue_military_promotion(current_setting('military.user')::uuid);
  perform set_config('military.secret',secret,true);
  if public.admin_military_promotion_status(current_setting('military.user')::uuid)->>'status'<>'issued' then
    raise exception 'Código no emitido';
  end if;
  if public.admin_import_military_apple_codes(array['FIXTUREAPPLECODE'],now()+interval '20 days')<>1 then
    raise exception 'Importación incorrecta';
  end if;
  perform set_config('request.jwt.claim.sub',current_setting('military.other'),true);
  if public.redeem_military_promotion(secret) or public.has_military_promotion() then
    raise exception 'Canje cruzado';
  end if;
  begin
    perform public.admin_issue_military_promotion(auth.uid());
    raise exception 'Autorización administrativa incorrecta';
  exception when insufficient_privilege then null; end;
  begin
    perform code from public.pro_military_apple_codes;
    raise exception 'Lectura directa de códigos de Apple';
  exception when insufficient_privilege then null; end;
  perform set_config('request.jwt.claim.sub',current_setting('military.user'),true);
  if public.has_military_promotion() then raise exception 'Elegibilidad prematura'; end if;
  if not public.redeem_military_promotion(lower(secret)) or not public.has_military_promotion()
    then raise exception 'Canje fallido'; end if;
  if public.get_my_pro_access()->>'tier'<>'free' then raise exception 'El código concede Pro'; end if;
  if public.claim_military_apple_code() is distinct from 'FIXTUREAPPLECODE'
     or public.claim_military_apple_code() is distinct from 'FIXTUREAPPLECODE' then
    raise exception 'Asignación no idempotente';
  end if;
  perform set_config('request.jwt.claim.sub',current_setting('military.admin'),true);
  perform public.admin_revoke_military_promotion(current_setting('military.user')::uuid);
  perform set_config('request.jwt.claim.sub',current_setting('military.user'),true);
  if public.has_military_promotion() or public.redeem_military_promotion(secret) then
    raise exception 'Código invalidado aceptado';
  end if;
  begin
    perform public.claim_military_apple_code();
    raise exception 'Canje Apple sin autorización';
  exception when insufficient_privilege then null; end;
end $$;
reset role;
update public.revenuecat_access_settings set environment='PRODUCTION';
set local role authenticated;
do $$ begin
  begin
    perform public.has_military_promotion();
    raise exception 'Oferta de prueba habilitada en producción';
  exception when insufficient_privilege then null; end;
end $$;
reset role;
rollback;
