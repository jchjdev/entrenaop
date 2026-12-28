-- La confirmación del trabajador ya verifica la suscripción en Stripe.
-- Conservar el pedido y su periodo pagado aunque el webhook llegue tarde.
create or replace function public.record_account_deletion_stripe_check(p_id uuid,p_lease uuid,p_order uuid)
returns boolean language plpgsql security definer set search_path='' as $$
declare checked_owner uuid;
begin
  update account_deletion_private.requests r set stripe_renewal_checked_at=clock_timestamp(),stripe_checked_order=p_order
    where r.id=p_id and r.external_lease=p_lease and r.external_lease_until>clock_timestamp()
      and r.review_reason='billing'
    returning r.owner_id into checked_owner;
  if not found then raise exception 'account_deletion_stale_lease' using errcode='40001'; end if;

  -- Un checkout sin suscripción identificada sigue sujeto a conciliación.
  update commerce_private.orders o
    set state=case when o.subscription_id is not null then 'canceled' else o.state end,
        cancel_at_period_end=case when o.subscription_id is not null then false else o.cancel_at_period_end end
    where o.id=p_order and o.owner_id=checked_owner and o.lease=p_lease and o.lease_until>clock_timestamp();
  if not found then raise exception 'account_deletion_stale_lease' using errcode='40001'; end if;
  return true;
end $$;
