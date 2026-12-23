begin;
-- La suscripción de Stripe puede seguir existiendo sin cobertura pagada.
-- La presentación recibe ambos hechos desde el servidor y conserva el portal.
do $migration$
declare definition text;
  previous text:=$fragment$'checked_at',o.checked_at)$fragment$;
  updated text:=$fragment$'checked_at',o.checked_at,'payment_refunded',exists(
    select 1 from commerce_private.refunded_charges c
    join commerce_private.receipts r on r.invoice_id=c.invoice_id and r.order_id=c.order_id
    where c.order_id=o.id and c.fully_refunded_at is not null
      and c.billing_reason in ('subscription_create','subscription_cycle')
      and o.paid_until<=r.period_end and o.paid_until<=statement_timestamp()))$fragment$;
begin
  definition:=pg_get_functiondef('commerce_private.status(uuid)'::regprocedure);
  if strpos(definition,previous)=0 then raise exception 'Revisar el estado de contratación de Trainer';end if;
  execute replace(definition,previous,updated);
end $migration$;
commit;
