begin;
do $$
declare a uuid:=gen_random_uuid(); u uuid:=gen_random_uuid(); v uuid:=gen_random_uuid(); w uuid:=gen_random_uuid();
begin
  insert into auth.users(id,email) values(a,'campaign-admin@example.invalid'),(u,'campaign-ios@example.invalid'),
    (v,'campaign-android@example.invalid'),(w,'campaign-third@example.invalid');
  insert into public.admin_permissions(user_id,reason) values(a,'Campañas de prueba');
  update public.commercial_access_settings set account_manager_user_id=a;
  update public.revenuecat_access_settings set environment='SANDBOX';
  perform set_config('campaign.admin',a::text,true);
  perform set_config('campaign.ios',u::text,true);
  perform set_config('campaign.android',v::text,true);
  perform set_config('campaign.third',w::text,true);
end $$;
set local role authenticated;
do $$
declare c uuid; personal text; first jsonb; second jsonb;
begin
  perform set_config('request.jwt.claim.sub',current_setting('campaign.ios'),true);
  begin perform public.admin_list_pro_campaigns();raise exception 'Listado expuesto';exception when insufficient_privilege then null;end;
  begin perform public.admin_create_pro_campaign('No','NOACCESS',2,now(),now()+interval '1 day',2499,3999,'no-access','no-access');raise exception 'Creación no autorizada';exception when insufficient_privilege then null;end;
  begin perform 1 from public.pro_campaign_apple_codes;raise exception 'Stock expuesto';exception when insufficient_privilege then null;end;
  perform set_config('request.jwt.claim.sub',current_setting('campaign.admin'),true);
  c:=public.admin_create_pro_campaign('Lanzamiento','OPTEST200',2,now(),now()+interval '3 days',2499,3999,'qa-launch','qa-launch');
  perform set_config('campaign.id',c::text,true);
  personal:=(public.admin_issue_pro_campaign_codes(c,1))[1];
  perform set_config('campaign.personal',personal,true);
  perform set_config('request.jwt.claim.sub',current_setting('campaign.ios'),true);
  if public.redeem_pro_campaign('OPTEST200','apple')->>'status'<>'unavailable' then raise exception 'Campaña en borrador aceptada';end if;
  perform set_config('request.jwt.claim.sub',current_setting('campaign.admin'),true);
  perform public.admin_set_pro_campaign_enabled(c,true);
  perform set_config('request.jwt.claim.sub',current_setting('campaign.ios'),true);
  if public.redeem_pro_campaign('OPTEST200','apple')->>'status'<>'apple_unavailable' then raise exception 'Plaza sin código de tienda';end if;
  perform set_config('request.jwt.claim.sub',current_setting('campaign.admin'),true);
  if public.admin_import_pro_campaign_apple_codes(c,array['QACODE123','QACODE124'],now()+interval '2 days')<>2 then raise exception 'Stock incorrecto';end if;
  perform set_config('request.jwt.claim.sub',current_setting('campaign.ios'),true);
  first:=public.redeem_pro_campaign(' optest200 ','apple');
  if first->>'status'<>'assigned' or first->>'apple_code' is null or (first->>'first_price_cents')::integer<>2499 then raise exception 'Canje Apple incorrecto';end if;
  perform set_config('campaign.first',first->>'id',true);
  if public.redeem_pro_campaign('OPTEST200','google')->>'id'<>first->>'id' then raise exception 'Canje doble';end if;
  if public.get_my_pro_access()->>'tier'<>'free' then raise exception 'Se concedió Pro por código';end if;
  perform set_config('request.jwt.claim.sub',current_setting('campaign.android'),true);
  begin perform public.get_my_pro_campaign_purchase((first->>'id')::uuid,'apple');raise exception 'Código de otra cuenta';exception when insufficient_privilege then null;end;
  second:=public.redeem_pro_campaign(personal,'google');
  if second->>'status'<>'assigned' or second->>'apple_code' is not null then raise exception 'Canje Google incorrecto';end if;
  perform set_config('campaign.second',second->>'id',true);
  perform set_config('request.jwt.claim.sub',current_setting('campaign.third'),true);
  if public.redeem_pro_campaign(personal,'google')->>'status'<>'sold_out' or public.redeem_pro_campaign('OPTEST200','google')->>'status'<>'sold_out' then raise exception 'Cupo compartido superado';end if;
  if jsonb_array_length(public.get_my_pro_campaigns())<>0 then raise exception 'Asignación ajena';end if;
  perform set_config('request.jwt.claim.sub',current_setting('campaign.admin'),true);
  perform public.admin_set_pro_campaign_enabled(c,false);
  if not exists(select 1 from jsonb_array_elements(public.admin_list_pro_campaigns()) item where item->>'id'=c::text and item->>'assigned'='2' and item->>'confirmed'='0') then raise exception 'Contadores incorrectos';end if;
  perform set_config('request.jwt.claim.sub',current_setting('campaign.ios'),true);
  if jsonb_array_length(public.get_my_pro_campaigns())<>0
    or public.get_my_pro_campaign_purchase((first->>'id')::uuid,'apple')->>'status'<>'unavailable'
    or public.redeem_pro_campaign('OPTEST200','apple')->>'status'<>'unavailable'
    then raise exception 'Campaña detenida visible o contratable';end if;
  perform set_config('request.jwt.claim.sub',current_setting('campaign.android'),true);
  if jsonb_array_length(public.get_my_pro_campaigns())<>0
    or public.get_my_pro_campaign_purchase((second->>'id')::uuid,'google')->>'status'<>'unavailable'
    then raise exception 'Campaña detenida contratable en Google';end if;
  perform set_config('request.jwt.claim.sub',current_setting('campaign.admin'),true);
  perform public.admin_set_pro_campaign_enabled(c,true);
  perform set_config('request.jwt.claim.sub',current_setting('campaign.ios'),true);
  if public.get_my_pro_campaign_purchase((first->>'id')::uuid,'apple')->>'apple_code'<>first->>'apple_code'
    or public.redeem_pro_campaign('OPTEST200','apple')->>'id'<>first->>'id'
    then raise exception 'No se recupera la reserva al reactivar';end if;
  perform set_config('request.jwt.claim.sub',current_setting('campaign.admin'),true);
  perform public.admin_set_pro_campaign_enabled(c,false);
  perform set_config('request.jwt.claim.sub',current_setting('campaign.ios'),true);
  begin perform public.record_pro_campaign_purchase(current_setting('campaign.ios')::uuid,'fake','apple','entrenaop_pro_annual','qa-launch','fake',now());raise exception 'Confirmación cliente';exception when insufficient_privilege then null;end;
end $$;
reset role;
select public.apply_revenuecat_pro_snapshot(current_setting('campaign.ios')::uuid,'SANDBOX',true,
 'entrenaop_pro_annual','app_store',now()+interval '1 year',now(),'campaign-test-initial','INITIAL_PURCHASE');
select public.record_pro_campaign_purchase(current_setting('campaign.ios')::uuid,'campaign-test-initial','apple','entrenaop_pro_annual','wrong','qa-tx',now());
do $$ begin if exists(select 1 from public.pro_campaign_redemptions where id=current_setting('campaign.first')::uuid and confirmed_at is not null) then raise exception 'Oferta equivocada confirmada';end if;end $$;
select public.record_pro_campaign_purchase(current_setting('campaign.ios')::uuid,'campaign-test-initial','apple','entrenaop_pro_annual','qa-launch','qa-tx',now());
select public.record_pro_campaign_purchase(current_setting('campaign.ios')::uuid,'campaign-test-initial','apple','entrenaop_pro_annual','qa-launch','qa-tx',now());
do $$ begin if (select count(*) from public.pro_campaign_redemptions where campaign_id=current_setting('campaign.id')::uuid and confirmed_at is not null)<>1 then raise exception 'Confirmación no idempotente';end if;end $$;
rollback;
