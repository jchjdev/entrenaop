-- Prestaciones por cobertura pagada, independientes de compras y regalos.
begin;
do $$
declare trainer uuid:=gen_random_uuid(); pupil uuid:=gen_random_uuid();
  another uuid:=gen_random_uuid(); order_id uuid:=gen_random_uuid();
  basic uuid; professional uuid; complete uuid; relation_id uuid; snapshot jsonb;
  paid_end timestamptz:=now()+interval '30 days';
begin
  insert into auth.users(id,email,email_confirmed_at) values
    (trainer,trainer||'@plan-pro.invalid',now()),(pupil,pupil||'@plan-pro.invalid',now()),
    (another,another||'@plan-pro.invalid',now());
  select id into basic from commerce_private.offers where active and plan_key='basic' and not directory_option and capacity=5;
  select id into professional from commerce_private.offers where active and plan_key='professional' and capacity=5;
  select id into complete from commerce_private.offers where active and plan_key='complete' and capacity=5;
  insert into commerce_private.customers(owner_id,customer_id) values(trainer,'cus_PlanProFixture');
  insert into commerce_private.orders(id,owner_id,offer_id,state) values(order_id,trainer,basic,'prepared');
  perform commerce_private.refresh_access(trainer);
  insert into public.trainer_client_relations(trainer_id,client_id,accepted_at) values(trainer,pupil,now()) returning id into relation_id;

  if public.has_pro_access(trainer) or public.has_pro_access(pupil) then raise exception 'Checkout sin pagar concede Pro'; end if;
  update commerce_private.orders set state='active',paid_until=paid_end where id=order_id;
  perform commerce_private.refresh_access(trainer);
  if public.has_pro_access(trainer) or public.has_pro_access(pupil) then raise exception 'Básico concede Pro'; end if;
  update commerce_private.orders set current_offer_id=professional where id=order_id;
  if not public.has_pro_access(trainer) or public.has_pro_access(pupil) then raise exception 'Profesional no separa sus prestaciones'; end if;
  update commerce_private.orders set current_offer_id=complete where id=order_id;
  insert into public.trainer_client_relations(trainer_id,client_id,accepted_at) values(trainer,trainer,now());
  if not public.has_pro_access(trainer) or not public.has_pro_access(pupil) or public.has_pro_access(another)
    then raise exception 'Completo concede derechos incorrectos'; end if;
  snapshot:=public.pro_access_snapshot(pupil);
  if snapshot->>'source' is distinct from 'trainer_client_plan' or snapshot->>'tier' is distinct from 'pro'
    or (snapshot->>'trainer_pro_valid_until')::timestamptz is distinct from paid_end
    or snapshot->>'exercise_limit' is not null then raise exception 'Instantánea de Completo incorrecta'; end if;
  if public.pro_access_snapshot(trainer)->>'source' is distinct from 'trainer_plan' then
    raise exception 'No identifica el acceso propio del preparador'; end if;
  if commerce_private.active_external_clients(trainer)<>1 or commerce_private.contracted_client_limit(trainer)<>5 then
    raise exception 'El espacio propio ocupa cupo o no se limita Completo';end if;

  update commerce_private.orders set cancel_at_period_end=true where id=order_id;
  if not public.has_pro_access(pupil) then raise exception 'Cancelar renovación retira periodo pagado'; end if;
  update public.trainer_access set suspended=true,suspended_at=clock_timestamp(),suspension_reason='Ensayo plan Pro' where trainer_id=trainer;
  if public.has_pro_access(trainer) or public.has_pro_access(pupil) then raise exception 'Suspensión conserva derecho profesional'; end if;
  update public.trainer_access set suspended=false,suspended_at=null,suspension_reason=null where trainer_id=trainer;
  perform commerce_private.refresh_access(trainer);
  if not public.has_pro_access(pupil) then raise exception 'Levantamiento de suspensión no recupera derecho pagado'; end if;

  insert into public.pro_gift_grants(user_id,reason) values(pupil,'Regalo independiente');
  update public.trainer_client_relations set ended_at=clock_timestamp(),ended_by=pupil where id=relation_id;
  snapshot:=public.pro_access_snapshot(pupil);
  if snapshot->>'source' is distinct from 'administrative_gift' or snapshot->>'trainer_pro_source' is not null
    then raise exception 'Fin del vínculo modifica un regalo o conserva Pro incluido'; end if;
  insert into public.trainer_client_relations(trainer_id,client_id,accepted_at) values(trainer,pupil,now());
  snapshot:=public.pro_access_snapshot(pupil);
  if snapshot->>'trainer_pro_source' is distinct from 'trainer_client_plan' then raise exception 'Fuente simultánea oculta'; end if;
  update public.revenuecat_access_settings set environment='SANDBOX';
  set local role service_role;
  perform public.apply_revenuecat_pro_snapshot(pupil,'SANDBOX',true,'entrenaop_pro_monthly','app_store',paid_end,now());
  reset role;
  snapshot:=public.pro_access_snapshot(pupil);
  if snapshot->'subscription'->>'product_identifier' is distinct from 'entrenaop_pro_monthly'
    or snapshot->>'trainer_pro_source' is distinct from 'trainer_client_plan'
    then raise exception 'Compra personal ocultada por Pro incluido'; end if;
  update commerce_private.orders set current_offer_id=professional where id=order_id;
  if not public.has_pro_access(trainer) or not public.has_pro_access(pupil)
    or exists(select 1 from commerce_private.included_pro_sources(pupil))
    then raise exception 'Reducción a Profesional altera derechos independientes'; end if;
  update commerce_private.orders set current_offer_id=complete,paid_until=now()-interval '1 second' where id=order_id;
  if public.has_pro_access(trainer) or exists(select 1 from commerce_private.included_pro_sources(pupil))
    then raise exception 'Cobertura caducada concede Pro'; end if;

  perform set_config('request.jwt.claim.sub',pupil::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',pupil,'role','authenticated','aal','aal1')::text,true);
  set local role authenticated;
  if public.get_my_pro_access()->>'source' is distinct from 'administrative_gift' then raise exception 'RPC propia falla'; end if;
  begin perform commerce_private.included_pro_sources(trainer);raise exception 'Consulta privada permitida';
    exception when insufficient_privilege then null;end;
  begin perform public.pro_access_snapshot(trainer);raise exception 'Consulta ajena permitida';
    exception when insufficient_privilege then null;end;
  reset role;
end $$;

-- Un cambio confirmado reserva el futuro cupo hasta la renovación.
do $$
declare trainer uuid:=gen_random_uuid(); pupil uuid; change_id uuid; order_id uuid:=gen_random_uuid();
  complete10 uuid; complete5 uuid; professional5 uuid; i integer;
begin
  insert into auth.users(id,email,email_confirmed_at) values(trainer,trainer||'@plan-capacity.invalid',now());
  insert into auth.mfa_factors(id,user_id,factor_type,status,created_at,updated_at)
    values(gen_random_uuid(),trainer,'totp','verified',now(),now());
  select id into complete10 from commerce_private.offers where active and plan_key='complete' and capacity=10;
  select id into complete5 from commerce_private.offers where active and plan_key='complete' and capacity=5;
  select id into professional5 from commerce_private.offers where active and plan_key='professional' and capacity=5;
  insert into commerce_private.customers(owner_id,customer_id) values(trainer,'cus_PlanCapacityFixture');
  insert into commerce_private.orders(id,owner_id,offer_id,state,paid_until,subscription_id)
    values(order_id,trainer,complete10,'active',now()+interval '30 days','sub_PlanCapacityFixture');
  perform commerce_private.refresh_access(trainer);
  for i in 1..6 loop
    pupil:=gen_random_uuid();
    insert into auth.users(id,email,email_confirmed_at) values(pupil,pupil||'@plan-capacity.invalid',now());
    insert into public.trainer_client_relations(trainer_id,client_id,accepted_at) values(trainer,pupil,now());
  end loop;
  update commerce_private.settings set enabled=true;
  perform set_config('request.jwt.claim.sub',trainer::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',trainer,'role','authenticated','aal','aal2')::text,true);
  set local role authenticated;
  begin perform public.prepare_trainer_plan_change(trainer,complete5);raise exception 'Completo queda por debajo de alumnos activos';
    exception when check_violation then null;end;
  begin perform public.prepare_trainer_plan_change(trainer,professional5);raise exception 'Profesional queda por debajo de alumnos activos';
    exception when check_violation then null;end;
  reset role;
  -- La reducción requiere liberar plazas y conserva los vínculos históricos.
  update public.trainer_client_relations set ended_at=clock_timestamp(),ended_by=pupil where trainer_id=trainer and client_id=pupil;
  set local role authenticated;
  change_id:=(public.prepare_trainer_plan_change(trainer,complete5)->>'change_id')::uuid;
  if (public.get_my_trainer_subscription(trainer)->>'active_clients')::integer<>5 then raise exception 'Recuento comercial incorrecto';end if;
  reset role;
  if commerce_private.contracted_client_limit(trainer)<>10 then raise exception 'Una vista previa limita incorporaciones';end if;
  update commerce_private.plan_changes set state='scheduled' where id=change_id;
  if commerce_private.contracted_client_limit(trainer)<>5 then raise exception 'No reserva cupo confirmado';end if;
  set local role authenticated;
  perform public.create_trainer_invitation(gen_random_uuid(),repeat('c',64));
  perform set_config('request.jwt.claim.sub',pupil::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',pupil,'role','authenticated','aal','aal1')::text,true);
  begin perform public.accept_trainer_invitation(repeat('c',64));raise exception 'Acepta alumno por encima del cupo programado';
    exception when check_violation then null;end;
  reset role;
  update commerce_private.plan_changes set state='canceled' where id=change_id;
  if commerce_private.contracted_client_limit(trainer)<>10 then raise exception 'Una anulación no libera el cupo';end if;
  set local role authenticated;
  perform public.accept_trainer_invitation(repeat('c',64));
  reset role;
  if commerce_private.active_external_clients(trainer)<>6 then raise exception 'No recupera la capacidad de incorporar alumnos';end if;
end $$;
rollback;
