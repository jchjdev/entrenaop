begin;

create table commerce_private.payment_disputes (
  dispute_id text primary key check (dispute_id ~ '^du_[A-Za-z0-9]+$'),
  charge_id text not null check (charge_id ~ '^ch_[A-Za-z0-9]+$'),
  invoice_id text not null check (invoice_id ~ '^in_[A-Za-z0-9]+$'),
  order_id uuid not null references commerce_private.orders(id) on delete restrict,
  amount integer not null check (amount>0),
  disputed_amount integer not null check (disputed_amount between 1 and amount),
  billing_reason text not null,
  status text not null check (status in ('warning_needs_response','warning_under_review','warning_closed',
    'needs_response','under_review','appeal_needs_response','appeal_under_review','won','lost','prevented')),
  observed_at timestamptz not null,
  checked_at timestamptz not null default clock_timestamp()
);
create index payment_disputes_order on commerce_private.payment_disputes(order_id);
-- Conserva el periodo pagado para poder recuperarlo si se gana la disputa.
create table commerce_private.dispute_holds (
  order_id uuid primary key references commerce_private.orders(id) on delete restrict,
  period_end timestamptz not null,
  cutoff timestamptz not null check (cutoff<period_end)
);
alter table commerce_private.payment_disputes enable row level security;
alter table commerce_private.dispute_holds enable row level security;
revoke all on commerce_private.payment_disputes,commerce_private.dispute_holds from public,anon,authenticated,service_role;

create function commerce_private.project_dispute(p_order uuid) returns void
language plpgsql security definer set search_path='' as $$
declare o commerce_private.orders; h commerce_private.dispute_holds; blocked boolean;
begin
  select * into strict o from commerce_private.orders where id=p_order for update;
  select * into h from commerce_private.dispute_holds where order_id=p_order;
  if found then
    -- Se recupera exclusivamente el horizonte retenido, y se reaplica una
    -- eventual devolución. Una factura posterior conserva su propio horizonte.
    if o.paid_until=h.cutoff and h.period_end>statement_timestamp() then
      update commerce_private.orders set paid_until=h.period_end where id=p_order;
    end if;
    delete from commerce_private.dispute_holds where order_id=p_order;
    perform commerce_private.project_refund(p_order);
    select * into strict o from commerce_private.orders where id=p_order;
  end if;
  select exists(select 1 from commerce_private.payment_disputes d
    join commerce_private.receipts r on r.invoice_id=d.invoice_id and r.order_id=d.order_id
    where d.order_id=p_order and d.disputed_amount=d.amount
      and d.billing_reason in ('subscription_create','subscription_cycle')
      and d.status in ('needs_response','under_review','appeal_needs_response','appeal_under_review','lost')
      and r.period_end=o.paid_until and r.period_end>statement_timestamp()) into blocked;
  if blocked then
    insert into commerce_private.dispute_holds(order_id,period_end,cutoff)
      values(p_order,o.paid_until,statement_timestamp());
    update commerce_private.orders set paid_until=statement_timestamp() where id=p_order;
  end if;
  perform commerce_private.refresh_access(o.owner_id);
end $$;
revoke all on function commerce_private.project_dispute(uuid) from public,anon,authenticated,service_role;

alter function commerce_private.server(text,jsonb) rename to server_before_disputes;
revoke all on function commerce_private.server_before_disputes(text,jsonb) from public,anon,authenticated,service_role;
create function commerce_private.server(p_action text,p_data jsonb) returns jsonb
language plpgsql security definer set search_path='' as $$
declare o commerce_private.orders; result jsonb; observed timestamptz;
begin
  if p_action='dispute' then
    observed:=(p_data->>'observed_at')::timestamptz;
    if observed is null or observed>clock_timestamp()+interval '1 minute' then raise invalid_parameter_value;end if;
    select t.* into o from commerce_private.orders t
      join commerce_private.customers c on c.owner_id=t.owner_id
      where t.subscription_id=p_data->>'subscription_id' and c.customer_id=p_data->>'customer_id'
      for update of t;
    if not found then
      if exists(select 1 from commerce_private.customers where customer_id=p_data->>'customer_id') then
        raise serialization_failure;
      end if;
      return jsonb_build_object('recorded',false);
    end if;
    if o.lease_until>clock_timestamp() then raise serialization_failure;end if;
    insert into commerce_private.payment_disputes as existing
      (dispute_id,charge_id,invoice_id,order_id,amount,disputed_amount,billing_reason,status,observed_at)
    values(p_data->>'dispute_id',p_data->>'charge_id',p_data->>'invoice_id',o.id,(p_data->>'amount')::integer,
      (p_data->>'disputed_amount')::integer,p_data->>'billing_reason',p_data->>'status',observed)
    on conflict(dispute_id) do update set
      status=case when excluded.observed_at>=existing.observed_at then excluded.status else existing.status end,
      disputed_amount=case when excluded.observed_at>=existing.observed_at then excluded.disputed_amount else existing.disputed_amount end,
      observed_at=greatest(existing.observed_at,excluded.observed_at),checked_at=clock_timestamp()
    where existing.order_id=excluded.order_id and existing.invoice_id=excluded.invoice_id
      and existing.charge_id=excluded.charge_id and existing.amount=excluded.amount
      and existing.billing_reason=excluded.billing_reason;
    if not found then raise serialization_failure;end if;
    perform commerce_private.project_dispute(o.id);
    return jsonb_build_object('recorded',true);
  end if;
  result:=commerce_private.server_before_disputes(p_action,p_data);
  if p_action in ('apply','change_apply') then
    perform commerce_private.project_dispute((p_data->>'id')::uuid);
    select * into strict o from commerce_private.orders where id=(p_data->>'id')::uuid;
    result:=result||jsonb_build_object('effective_paid_until',o.paid_until);
  elsif p_action='refund' and result->>'recorded'='true' then
    select id into strict o.id from commerce_private.orders where subscription_id=p_data->>'subscription_id';
    if exists(select 1 from commerce_private.dispute_holds where order_id=o.id) then
      perform commerce_private.project_dispute(o.id);
    end if;
  end if;
  return result;
end $$;
revoke all on function commerce_private.server(text,jsonb) from public,anon,authenticated,service_role;
grant execute on function commerce_private.server(text,jsonb) to service_role;
create or replace function public.trainer_commerce_server(p_action text,p_data jsonb) returns jsonb
language sql security invoker set search_path='' as $$select commerce_private.server(p_action,p_data)$$;

do $migration$
declare definition text;
  previous text:=$fragment$'checked_at',o.checked_at,$fragment$;
  updated text:=$fragment$'checked_at',o.checked_at,'payment_disputed',exists(
    select 1 from commerce_private.dispute_holds h where h.order_id=o.id),$fragment$;
begin
  definition:=pg_get_functiondef('commerce_private.status(uuid)'::regprocedure);
  if strpos(definition,previous)=0 then raise exception 'Revisar el estado de contratación de Trainer';end if;
  execute replace(definition,previous,updated);
end $migration$;
commit;
