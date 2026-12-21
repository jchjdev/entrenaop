begin;

-- La factura de prorrateo ya aplicada debe poder conciliarse de nuevo.
-- El alias de la consulta no puede coincidir con la variable local c.
do $migration$
declare
  definition text;
  previous text := $fragment$from commerce_private.plan_changes c
   where c.order_id=o.id and c.invoice_id=p_data->>'invoice_id' and c.kind='immediate'
    and ((c.state='applied' and c.offer_id=coalesce(o.current_offer_id,o.offer_id))
     or (c.state='canceled' and c.from_offer_id=coalesce(o.current_offer_id,o.offer_id)))$fragment$;
  corrected text := $fragment$from commerce_private.plan_changes evidence
   where evidence.order_id=o.id and evidence.invoice_id=p_data->>'invoice_id' and evidence.kind='immediate'
    and ((evidence.state='applied' and evidence.offer_id=coalesce(o.current_offer_id,o.offer_id))
     or (evidence.state='canceled' and evidence.from_offer_id=coalesce(o.current_offer_id,o.offer_id)))$fragment$;
begin
  definition := pg_get_functiondef('commerce_private.server(text,jsonb)'::regprocedure);
  if strpos(definition,previous)=0 then
    raise exception 'Revisar la conciliación de facturas de cambio de plan';
  end if;
  execute replace(definition,previous,corrected);
end $migration$;

commit;
