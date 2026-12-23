begin;

-- Hechos de Stripe separados del recibo original. Solo se acorta la cobertura
-- cuando se devuelve íntegramente una factura ordinaria del periodo vigente.
create table commerce_private.refunded_charges (
  charge_id text primary key check (charge_id ~ '^ch_[A-Za-z0-9]+$'),
  invoice_id text not null check (invoice_id ~ '^in_[A-Za-z0-9]+$'),
  order_id uuid not null references commerce_private.orders(id) on delete restrict,
  amount integer not null check (amount > 0),
  refunded_amount integer not null check (refunded_amount between 0 and amount),
  billing_reason text not null,
  fully_refunded_at timestamptz,
  checked_at timestamptz not null default statement_timestamp(),
  check ((refunded_amount = amount) = (fully_refunded_at is not null))
);
create index refunded_charges_order on commerce_private.refunded_charges(order_id);
alter table commerce_private.refunded_charges enable row level security;
revoke all on commerce_private.refunded_charges from public, anon, authenticated, service_role;

create function commerce_private.project_refund(p_order uuid) returns void
language plpgsql security definer set search_path='' as $$
declare refunded_period timestamptz; refunded_at timestamptz; o commerce_private.orders;
begin
  select * into strict o from commerce_private.orders where id=p_order for update;
  select r.period_end, min(c.fully_refunded_at) into refunded_period, refunded_at
  from commerce_private.refunded_charges c
  join commerce_private.receipts r on r.invoice_id=c.invoice_id and r.order_id=c.order_id
  where c.order_id=o.id and c.fully_refunded_at is not null
    and c.billing_reason in ('subscription_create','subscription_cycle')
  group by r.period_end order by r.period_end desc limit 1;
  if o.paid_until<=refunded_period and o.paid_until>refunded_at then
    update commerce_private.orders set paid_until=refunded_at where id=o.id;
    perform commerce_private.refresh_access(o.owner_id);
  end if;
end $$;
revoke all on function commerce_private.project_refund(uuid) from public, anon, authenticated, service_role;

alter function commerce_private.server(text,jsonb) rename to server_before_refunds;
revoke all on function commerce_private.server_before_refunds(text,jsonb) from public, anon, authenticated, service_role;

create function commerce_private.server(p_action text,p_data jsonb) returns jsonb
language plpgsql security definer set search_path='' as $$
declare o commerce_private.orders; result jsonb; total integer; returned integer; reason text;
begin
  if p_action='refund' then
    total:=(p_data->>'amount')::integer;
    returned:=(p_data->>'refunded_amount')::integer;
    reason:=coalesce(p_data->>'billing_reason','unknown');
    if total is null or total<=0 or returned is null or returned not between 0 and total then
      raise invalid_parameter_value;
    end if;
    select t.* into o from commerce_private.orders t
    join commerce_private.customers c on c.owner_id=t.owner_id
    where t.subscription_id=p_data->>'subscription_id' and c.customer_id=p_data->>'customer_id'
    for update of t;
    if not found then
      -- Una compra propia todavía sin conciliar debe reintentarse; las
      -- suscripciones ajenas al catálogo no afectan a nuestro acceso.
      if exists(select 1 from commerce_private.customers where customer_id=p_data->>'customer_id') then
        raise serialization_failure;
      end if;
      return jsonb_build_object('recorded',false);
    end if;
    if o.lease_until>clock_timestamp() then raise serialization_failure;end if;
    insert into commerce_private.refunded_charges as existing
      (charge_id,invoice_id,order_id,amount,refunded_amount,billing_reason,fully_refunded_at)
    values(p_data->>'charge_id',p_data->>'invoice_id',o.id,total,returned,reason,
      case when returned=total then statement_timestamp() end)
    on conflict(charge_id) do update set
      refunded_amount=greatest(existing.refunded_amount,excluded.refunded_amount),
      fully_refunded_at=coalesce(existing.fully_refunded_at,excluded.fully_refunded_at),
      checked_at=statement_timestamp()
    where existing.order_id=excluded.order_id and existing.invoice_id=excluded.invoice_id
      and existing.amount=excluded.amount and existing.billing_reason=excluded.billing_reason;
    if not found then raise serialization_failure;end if;
    perform commerce_private.project_refund(o.id);
    return jsonb_build_object('recorded',true);
  end if;
  result:=commerce_private.server_before_refunds(p_action,p_data);
  if p_action in ('apply','change_apply') then
    -- Un evento antiguo o un refresco de una factura devuelta no puede
    -- recuperar la cobertura. Un recibo posterior mantiene su propio periodo.
    perform commerce_private.project_refund((p_data->>'id')::uuid);
    select * into strict o from commerce_private.orders where id=(p_data->>'id')::uuid;
    result:=result||jsonb_build_object('effective_paid_until',o.paid_until);
  end if;
  return result;
end $$;
revoke all on function commerce_private.server(text,jsonb) from public, anon, authenticated, service_role;
grant execute on function commerce_private.server(text,jsonb) to service_role;
create or replace function public.trainer_commerce_server(p_action text,p_data jsonb) returns jsonb
language sql security invoker set search_path='' as $$select commerce_private.server(p_action,p_data)$$;

commit;
