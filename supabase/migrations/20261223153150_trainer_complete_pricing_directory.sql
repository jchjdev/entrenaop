begin;
-- La prestación ya existe en Completo. Las nuevas ofertas deben heredarla
-- explícitamente, igual que las ofertas v3 y la de cinco plazas.
do $$
declare updated integer;
begin
  update commerce_private.offers set directory_enabled=true
  where plan_key='complete' and version=4 and capacity between 6 and 100;
  get diagnostics updated=row_count;
  if updated<>95 then raise exception 'Catálogo Completo v4 incompleto';end if;
end $$;
commit;
