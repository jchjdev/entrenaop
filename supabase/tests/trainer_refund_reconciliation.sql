begin;
do $$
declare trainer uuid:=gen_random_uuid(); pupil uuid:=gen_random_uuid();
  gifted uuid:=gen_random_uuid(); order_id uuid:=gen_random_uuid(); offer uuid;
  paid_end timestamptz:=now()+interval '30 days'; next_end timestamptz:=now()+interval '60 days';
  token uuid; refund jsonb;
begin
  insert into auth.users(id,email,email_confirmed_at) values
    (trainer,trainer||'@refund.invalid',now()),(pupil,pupil||'@refund.invalid',now()),
    (gifted,gifted||'@refund.invalid',now());
  select id into strict offer from commerce_private.offers
    where active and plan_key='complete' and capacity=5;
  insert into commerce_private.customers(owner_id,customer_id) values(trainer,'cus_RefundFixture');
  insert into commerce_private.orders(id,owner_id,offer_id,state,subscription_id)
    values(order_id,trainer,offer,'open','sub_RefundFixture');
  perform commerce_private.refresh_access(trainer);
  insert into public.trainer_client_relations(trainer_id,client_id,accepted_at)
    values(trainer,pupil,now()),(trainer,gifted,now());
  insert into public.pro_gift_grants(user_id,reason) values(gifted,'Regalo independiente');
  set local role service_role;
  token:=(public.trainer_commerce_server('claim',jsonb_build_object('id',order_id))->>'lease')::uuid;
  perform public.trainer_commerce_server('apply',jsonb_build_object('id',order_id,'lease',token,
    'subscription_id','sub_RefundFixture','state','past_due'));
  reset role;
  if public.has_pro_access(trainer) or public.has_pro_access(pupil) then raise exception 'Impago inicial concede Pro';end if;
  set local role service_role;
  perform public.trainer_commerce_server('apply',jsonb_build_object('id',order_id,'lease',token,
    'subscription_id','sub_RefundFixture','state','active','invoice_id','in_PreviousPeriod','paid_until',now()+interval '10 days'));
  perform public.trainer_commerce_server('apply',jsonb_build_object('id',order_id,'lease',token,
    'subscription_id','sub_RefundFixture','state','past_due'));
  perform public.trainer_commerce_server('release',jsonb_build_object('id',order_id,'lease',token));
  reset role;
  if not public.has_pro_access(trainer) or not public.has_pro_access(pupil) then raise exception 'Impago retira el periodo ya pagado';end if;
  -- Simula que transcurre el periodo anterior sin alterar el reloj de Dev.
  update commerce_private.orders set paid_until=now()-interval '1 second' where id=order_id;
  perform commerce_private.refresh_access(trainer);
  if public.has_pro_access(trainer) or public.has_pro_access(pupil) then raise exception 'Impago tras vencer conserva la cobertura';end if;
  set local role service_role;
  token:=(public.trainer_commerce_server('claim',jsonb_build_object('id',order_id))->>'lease')::uuid;
  perform public.trainer_commerce_server('apply',jsonb_build_object('id',order_id,'lease',token,
    'subscription_id','sub_RefundFixture','state','active','invoice_id','in_RefundFixture','paid_until',paid_end));
  perform public.trainer_commerce_server('release',jsonb_build_object('id',order_id,'lease',token));
  reset role;
  if not public.has_pro_access(trainer) or not public.has_pro_access(pupil) then raise exception 'Pago recuperado no restablece Pro';end if;
  refund:=jsonb_build_object('subscription_id','sub_RefundFixture','customer_id','cus_RefundFixture',
    'charge_id','ch_RefundFixture','invoice_id','in_RefundFixture','amount',2490,'refunded_amount',500,
    'billing_reason','subscription_create');
  set local role service_role;
  perform public.trainer_commerce_server('refund',refund);
  reset role;
  if not public.has_pro_access(pupil) then raise exception 'Devolución parcial retira cobertura completa';end if;
  set local role service_role;
  perform public.trainer_commerce_server('refund',refund||jsonb_build_object('refunded_amount',2490));
  perform public.trainer_commerce_server('refund',refund);
  reset role;
  if public.has_pro_access(trainer) or public.has_pro_access(pupil) or not public.has_pro_access(gifted) then
    raise exception 'La devolución completa no respeta las fuentes independientes';end if;
  perform set_config('request.jwt.claim.sub',trainer::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',trainer,'role','authenticated','aal','aal1')::text,true);
  set local role authenticated;
  if public.get_my_trainer_subscription(trainer)->'subscription'->>'payment_refunded' is distinct from 'true' then
    raise exception 'La cuenta no distingue la cobertura devuelta';end if;
  reset role;
  if not exists(select 1 from commerce_private.receipts where invoice_id='in_RefundFixture' and period_end=paid_end) then
    raise exception 'Se pierde el recibo histórico';end if;
  set local role service_role;
  token:=(public.trainer_commerce_server('claim',jsonb_build_object('id',order_id))->>'lease')::uuid;
  perform public.trainer_commerce_server('apply',jsonb_build_object('id',order_id,'lease',token,
    'subscription_id','sub_RefundFixture','state','active','invoice_id','in_RefundFixture','paid_until',paid_end));
  reset role;
  if public.has_pro_access(trainer) or public.has_pro_access(pupil) then raise exception 'Un evento antiguo recupera cobertura devuelta';end if;
  set local role service_role;
  perform public.trainer_commerce_server('apply',jsonb_build_object('id',order_id,'lease',token,
    'subscription_id','sub_RefundFixture','state','active','invoice_id','in_NewPeriod','paid_until',next_end));
  perform public.trainer_commerce_server('apply',jsonb_build_object('id',order_id,'lease',token,
    'subscription_id','sub_RefundFixture','state','active','invoice_id','in_UpgradeFixture','paid_until',next_end));
  perform public.trainer_commerce_server('release',jsonb_build_object('id',order_id,'lease',token));
  perform public.trainer_commerce_server('refund',refund||jsonb_build_object('refunded_amount',2490));
  perform public.trainer_commerce_server('refund',refund||jsonb_build_object('charge_id','ch_UpgradeFixture',
    'invoice_id','in_UpgradeFixture','amount',500,'refunded_amount',500,'billing_reason','subscription_update'));
  reset role;
  if not public.has_pro_access(trainer) or not public.has_pro_access(pupil) then raise exception 'Una devolución histórica revoca el periodo nuevo';end if;
  set local role authenticated;
  if public.get_my_trainer_subscription(trainer)->'subscription'->>'payment_refunded' is distinct from 'false' then
    raise exception 'La devolución histórica sigue figurando como vigente';end if;
  reset role;
  if not exists(select 1 from public.trainer_client_relations where trainer_id=trainer and client_id=pupil and ended_at is null) then
    raise exception 'Se pierde el vínculo del alumno';end if;
  set local role authenticated;
  begin perform public.trainer_commerce_server('refund',refund);raise exception 'El cliente puede devolver';
    exception when insufficient_privilege then null;end;
  reset role;
end $$;
rollback;
