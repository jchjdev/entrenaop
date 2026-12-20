-- El importe informativo solo acompaña la compra conciliada y no concede Pro.
begin;
do $$ declare u uuid:=gen_random_uuid(); o uuid:=gen_random_uuid(); begin
  insert into auth.users(id,email) values(u,'billing-price-fixture@example.invalid'),(o,'billing-price-other@example.invalid');
  perform set_config('test.price_user',u::text,true);
  perform set_config('test.price_other',o::text,true);
  perform set_config('request.jwt.claim.sub',u::text,true);
end $$;

set local role authenticated;
do $$ begin
  begin
    perform public.apply_revenuecat_pro_snapshot_with_price(auth.uid(),'SANDBOX',true,
      'entrenaop_pro_military_annual','app_store',now()+interval '1 hour',now(),34.95,'EUR');
    raise exception 'Un usuario puede alterar el precio o concederse Pro';
  exception when insufficient_privilege then null; end;
end $$;
reset role;

update public.revenuecat_access_settings set environment='SANDBOX';
set local role service_role;
do $$ declare u uuid:=current_setting('test.price_user')::uuid;
  o uuid:=current_setting('test.price_other')::uuid;
  observed timestamptz:=clock_timestamp(); expiry timestamptz; result jsonb;
begin
  expiry:=observed+interval '1 hour';
  result:=public.apply_revenuecat_pro_snapshot_with_price(u,'SANDBOX',true,
    'entrenaop_pro_military_annual','app_store',expiry,observed,34.95,'EUR','price-first','RENEWAL');
  if result->>'tier'<>'pro' or result->'subscription'->>'product_identifier'<>'entrenaop_pro_military_annual'
    or (result->'subscription'->>'last_price_amount')::numeric is distinct from 34.95
    or result->'subscription'->>'last_price_currency'<>'EUR' then
    raise exception 'No se conserva el importe confirmado: %', result;
  end if;

  -- Un recibo desfasado o un webhook repetido no cambia el precio visible.
  result:=public.apply_revenuecat_pro_snapshot_with_price(u,'SANDBOX',true,
    'entrenaop_pro_military_annual','app_store',expiry,observed-interval '1 second',39.99,'EUR','price-old','RENEWAL');
  if (result->'subscription'->>'last_price_amount')::numeric is distinct from 34.95 then
    raise exception 'Una observación anterior sustituye el importe'; end if;
  result:=public.apply_revenuecat_pro_snapshot_with_price(u,'SANDBOX',true,
    'entrenaop_pro_military_annual','app_store',expiry,observed+interval '1 second',39.99,'EUR','price-first','RENEWAL');
  if (result->'subscription'->>'last_price_amount')::numeric is distinct from 34.95 then
    raise exception 'Un evento repetido sustituye el importe'; end if;

  -- Otra cuenta conserva su independencia y el contrato antiguo no reutiliza un precio viejo.
  perform public.apply_revenuecat_pro_snapshot_with_price(o,'SANDBOX',true,
    'entrenaop_pro_monthly','app_store',expiry,observed,3.99,'EUR');
  result:=public.apply_revenuecat_pro_snapshot(u,'SANDBOX',true,
    'entrenaop_pro_monthly','app_store',expiry,observed+interval '2 seconds');
  if result->'subscription'->>'product_identifier'<>'entrenaop_pro_monthly' or
    result->'subscription'->>'last_price_amount' is not null then
    raise exception 'Se muestra un precio antiguo para otra compra'; end if;

  result:=public.apply_revenuecat_pro_snapshot_with_price(u,'SANDBOX',true,
    'entrenaop_pro_monthly','app_store',expiry,observed+interval '3 seconds',3.99,'EUR');
  if (result->'subscription'->>'last_price_amount')::numeric is distinct from 3.99 then
    raise exception 'No se actualiza el precio del producto nuevo'; end if;
end $$;
reset role;

set local role authenticated;
do $$ declare result jsonb; begin
  if (select count(*) from public.revenuecat_pro_state)<>1 then
    raise exception 'Una cuenta puede consultar las compras de otras'; end if;
  result:=public.get_my_pro_access();
  if (result->'subscription'->>'last_price_amount')::numeric is distinct from 3.99 then
    raise exception 'Falta el precio en la consulta del deportista'; end if;
end $$;
reset role;

do $$ declare u uuid:=current_setting('test.price_user')::uuid; result jsonb; begin
  insert into public.pro_gift_grants(user_id,reason) values(u,'Regalo de prueba independiente');
  result:=public.pro_access_snapshot(u);
  if result->>'source'<>'administrative_gift' or (result->'subscription'->>'last_price_amount')::numeric is distinct from 3.99 then
    raise exception 'Un regalo oculta una compra vigente'; end if;

  result:=public.apply_revenuecat_pro_snapshot_with_price(u,'SANDBOX',false,
    null,null,null,clock_timestamp()+interval '4 seconds',null,null);
  if result->>'tier'<>'pro' or result->'subscription' is distinct from 'null'::jsonb then
    raise exception 'Una compra caducada mantiene detalles visibles o retira un regalo'; end if;
end $$;
rollback;
