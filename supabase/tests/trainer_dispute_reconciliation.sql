begin;
do $$
declare trainer uuid:=gen_random_uuid(); pupil uuid:=gen_random_uuid(); gifted uuid:=gen_random_uuid();
  order_id uuid:=gen_random_uuid(); offer uuid; paid_end timestamptz:=now()+interval '30 days'; token uuid;
  dispute jsonb; observed timestamptz:=now();
begin
  insert into auth.users(id,email,email_confirmed_at) values
    (trainer,trainer||'@dispute.invalid',now()),(pupil,pupil||'@dispute.invalid',now()),
    (gifted,gifted||'@dispute.invalid',now());
  select id into strict offer from commerce_private.offers where active and plan_key='complete' and capacity=5;
  insert into commerce_private.customers(owner_id,customer_id) values(trainer,'cus_DisputeFixture');
  insert into commerce_private.orders(id,owner_id,offer_id,state,subscription_id)
    values(order_id,trainer,offer,'active','sub_DisputeFixture');
  perform commerce_private.refresh_access(trainer);
  insert into public.trainer_client_relations(trainer_id,client_id,accepted_at)
    values(trainer,pupil,now()),(trainer,gifted,now());
  insert into public.pro_gift_grants(user_id,reason) values(gifted,'Regalo independiente');
  set local role service_role;
  token:=(public.trainer_commerce_server('claim',jsonb_build_object('id',order_id))->>'lease')::uuid;
  perform public.trainer_commerce_server('apply',jsonb_build_object('id',order_id,'lease',token,
    'subscription_id','sub_DisputeFixture','state','active','invoice_id','in_DisputeFixture','paid_until',paid_end));
  perform public.trainer_commerce_server('release',jsonb_build_object('id',order_id,'lease',token));
  reset role;
  dispute:=jsonb_build_object('subscription_id','sub_DisputeFixture','customer_id','cus_DisputeFixture',
    'dispute_id','du_DisputeFixture','charge_id','ch_DisputeFixture','invoice_id','in_DisputeFixture',
    'amount',2490,'disputed_amount',2490,'billing_reason','subscription_create','status','warning_needs_response',
    'observed_at',observed);
  set local role service_role;
  perform public.trainer_commerce_server('dispute',dispute);
  reset role;
  if not public.has_pro_access(trainer) or not public.has_pro_access(pupil) then raise exception 'La advertencia suspende acceso';end if;
  set local role service_role;
  perform public.trainer_commerce_server('dispute',dispute||jsonb_build_object('status','needs_response','disputed_amount',500,'observed_at',observed+interval '1 second'));
  reset role;
  if not public.has_pro_access(pupil) then raise exception 'La disputa parcial suspende acceso';end if;
  set local role service_role;
  perform public.trainer_commerce_server('dispute',dispute||jsonb_build_object('status','needs_response','observed_at',observed+interval '2 seconds'));
  reset role;
  if public.has_pro_access(trainer) or public.has_pro_access(pupil) or not public.has_pro_access(gifted) then raise exception 'Suspensión o regalo incorrectos';end if;
  perform set_config('request.jwt.claim.sub',trainer::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',trainer,'role','authenticated','aal','aal1')::text,true);
  set local role authenticated;
  if public.get_my_trainer_subscription(trainer)->'subscription'->>'payment_disputed' is distinct from 'true' then raise exception 'No aparece suspensión';end if;
  begin perform public.trainer_commerce_server('dispute',dispute);raise exception 'El cliente puede disputar';
    exception when insufficient_privilege then null;end;
  reset role;
  set local role service_role;
  token:=(public.trainer_commerce_server('claim',jsonb_build_object('id',order_id))->>'lease')::uuid;
  perform public.trainer_commerce_server('apply',jsonb_build_object('id',order_id,'lease',token,
    'subscription_id','sub_DisputeFixture','state','active','invoice_id','in_DisputeFixture','paid_until',paid_end));
  perform public.trainer_commerce_server('release',jsonb_build_object('id',order_id,'lease',token));
  reset role;
  if public.has_pro_access(pupil) then raise exception 'Un refresco restaura acceso en disputa';end if;
  set local role service_role;
  perform public.trainer_commerce_server('dispute',dispute||jsonb_build_object('status','won','observed_at',observed+interval '3 seconds'));
  perform public.trainer_commerce_server('dispute',dispute||jsonb_build_object('status','needs_response','observed_at',observed+interval '2 seconds'));
  reset role;
  if not public.has_pro_access(trainer) or not public.has_pro_access(pupil) then raise exception 'Disputa ganada no recupera acceso';end if;
  if (select paid_until from commerce_private.orders where id=order_id)<>paid_end then raise exception 'Se altera vigencia original';end if;
  set local role service_role;
  perform public.trainer_commerce_server('dispute',dispute||jsonb_build_object('dispute_id','du_SecondFixture','status','lost','observed_at',observed+interval '4 seconds'));
  reset role;
  if public.has_pro_access(pupil) then raise exception 'La disputa perdida conserva acceso';end if;
  set local role service_role;
  perform public.trainer_commerce_server('refund',dispute||jsonb_build_object('refunded_amount',2490));
  perform public.trainer_commerce_server('dispute',dispute||jsonb_build_object('dispute_id','du_SecondFixture','status','won','observed_at',observed+interval '5 seconds'));
  reset role;
  if public.has_pro_access(pupil) then raise exception 'Ganar la disputa recupera una devolución';end if;
  set local role service_role;
  token:=(public.trainer_commerce_server('claim',jsonb_build_object('id',order_id))->>'lease')::uuid;
  perform public.trainer_commerce_server('apply',jsonb_build_object('id',order_id,'lease',token,
    'subscription_id','sub_DisputeFixture','state','active','invoice_id','in_NewPeriod','paid_until',paid_end+interval '30 days'));
  perform public.trainer_commerce_server('release',jsonb_build_object('id',order_id,'lease',token));
  perform public.trainer_commerce_server('dispute',dispute||jsonb_build_object('dispute_id','du_HistoricalFixture','status','lost','observed_at',observed+interval '6 seconds'));
  reset role;
  if not public.has_pro_access(pupil) then raise exception 'La disputa histórica afecta otro periodo';end if;
  if not exists(select 1 from public.trainer_client_relations where trainer_id=trainer and client_id=pupil and ended_at is null) then raise exception 'Vínculo eliminado';end if;
end $$;
rollback;
