begin;

-- Conserva los recibos anteriores y admite el producto Apple del grupo propio.
alter table public.revenuecat_pro_state drop constraint revenuecat_pro_state_check;
alter table public.revenuecat_pro_state add constraint revenuecat_pro_state_check
  check (
    (product_identifier is distinct from 'entrenaop_pro_military_annual_apple'
      or store is not distinct from 'app_store')
    and (not active or (valid_until is not null and product_identifier is not null and store is not null and
      product_identifier in ('entrenaop_pro_monthly','entrenaop_pro_annual','entrenaop_pro_military_annual','entrenaop_pro_military_annual_apple') and
      store in ('test_store','app_store','play_store')))
  );

do $$
declare definition text;
  allowed_products text := '''entrenaop_pro_monthly'',''entrenaop_pro_annual'',''entrenaop_pro_military_annual''';
  store_guard text := '(p_environment = ''PRODUCTION'' and p_store = ''test_store'')';
begin
  definition := pg_get_functiondef('public.apply_revenuecat_pro_snapshot(uuid,text,boolean,text,text,timestamptz,timestamptz,text,text)'::regprocedure);
  if position(allowed_products in definition) = 0 or position(store_guard in definition) = 0 then
    raise exception 'Contrato de conciliación inesperado';
  end if;
  definition := replace(definition, allowed_products, allowed_products || ',''entrenaop_pro_military_annual_apple''');
  definition := replace(definition, store_guard, store_guard || ' or (p_product_identifier = ''entrenaop_pro_military_annual_apple'' and p_store is distinct from ''app_store'')');
  execute definition;
end $$;

commit;
