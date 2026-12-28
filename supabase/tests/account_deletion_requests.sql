begin;
do $$
declare athlete uuid:=gen_random_uuid(); other_user uuid:=gen_random_uuid();
  trainer uuid:=gen_random_uuid(); manager uuid:=gen_random_uuid();
  billed uuid:=gen_random_uuid();
  media_owner uuid:=gen_random_uuid(); media_session uuid:=gen_random_uuid();
  media_id uuid; media_request uuid; lease uuid:=gen_random_uuid();
  garmin_owner uuid:=gen_random_uuid(); garmin_session uuid:=gen_random_uuid(); garmin_request uuid;
  device_lease uuid:=gen_random_uuid();
  solo_trainer uuid:=gen_random_uuid(); solo_session uuid:=gen_random_uuid(); solo_request uuid;
  solo_template uuid; solo_revision uuid; catalog_exercise uuid; payload jsonb;
  ticket text:=rpad('T',43,'T');
  empty_client uuid:=gen_random_uuid(); empty_session uuid:=gen_random_uuid(); empty_relation uuid:=gen_random_uuid(); empty_request uuid;
  active_relation uuid:=gen_random_uuid(); student_history uuid; trainer_template uuid;
  initial_membership bigint;
  athlete_session uuid:=gen_random_uuid(); other_session uuid:=gen_random_uuid();
  trainer_session uuid:=gen_random_uuid(); billed_session uuid:=gen_random_uuid();
  request_id uuid; trainer_request uuid; billed_request uuid;
  billed_order uuid; billed_offer uuid;
  store_owner uuid:=gen_random_uuid(); store_session uuid:=gen_random_uuid(); store_request uuid;
  exercise_id uuid; template_id uuid; block_id uuid; item_id uuid; schedule_id uuid;
  old_routine uuid; result jsonb;
begin
  -- Se activa explícitamente el proveedor cuando se prueba la limpieza de
  -- tienda. Los otros recorridos no dependen de infraestructura externa.
  update public.revenuecat_access_settings set environment='DISABLED' where singleton;
  insert into auth.users(id,email) values
    (athlete,athlete||'@deletion.invalid'),(other_user,other_user||'@deletion.invalid'),
    (trainer,trainer||'@deletion.invalid'),(manager,manager||'@deletion.invalid'),(billed,billed||'@deletion.invalid'),
    (media_owner,media_owner||'@deletion.invalid'),(garmin_owner,garmin_owner||'@deletion.invalid'),(solo_trainer,solo_trainer||'@deletion.invalid'),
    (empty_client,empty_client||'@deletion.invalid');
  insert into auth.sessions(id,user_id,aal) values
    (athlete_session,athlete,'aal1'),(other_session,other_user,'aal1'),
    (trainer_session,trainer,'aal1'),(billed_session,billed,'aal1'),(media_session,media_owner,'aal1'),(garmin_session,garmin_owner,'aal1'),(solo_session,solo_trainer,'aal2'),(empty_session,empty_client,'aal1');
  insert into auth.mfa_factors(id,user_id,factor_type,status,created_at,updated_at)
    values(gen_random_uuid(),trainer,'totp','verified',now(),now()),(gen_random_uuid(),solo_trainer,'totp','verified',now(),now());
  insert into public.admin_permissions(user_id,reason) values(manager,'Prueba solicitudes');
  update public.commercial_access_settings set account_manager_user_id=manager;
  insert into public.exercises(name,created_by,origin,is_public,muscle_groups,equipment,difficulty,exercise_type)
    values('Prueba eliminación',athlete,'user',false,array['core'],'{}','inicial','repeticiones') returning id into exercise_id;
  insert into public.workout_templates(name,origin,owner_user_id,visibility,status)
    values('Prueba eliminación','user',athlete,'private','published') returning id into template_id;
  insert into public.workout_blocks(template_id,order_index,name,format) values(template_id,0,'Bloque','straight_sets') returning id into block_id;
  insert into public.workout_items(block_id,exercise_id,order_index) values(block_id,exercise_id,0) returning id into item_id;
  insert into public.workout_sets(item_id,order_index,target_reps,rest_after_seconds) values(item_id,0,8,0);
  insert into public.scheduled_workouts(user_id,template_id,template_name,template_version,scheduled_date,source)
    values(athlete,template_id,'Prueba eliminación',1,current_date,'user') returning id into schedule_id;
  insert into public.routines(name,created_by,is_public) values('Prueba legado',athlete,false) returning id into old_routine;
  insert into public.session_logs(user_id,routine_id) values(athlete,old_routine);
  insert into public.revenuecat_pro_state(user_id,environment,active,observed_at)
    values(athlete,'SANDBOX',false,now());
  insert into public.trainer_clients(trainer_id,client_id,display_name,created_at,updated_at)
    values(trainer,other_user,'Alumno de prueba',now(),now());
  insert into public.trainer_access(trainer_id,enabled,client_limit,last_reason) values(trainer,true,5,'Fixture relación sin historia');
  insert into public.trainer_client_relations(id,trainer_id,client_id,accepted_at) values(empty_relation,trainer,empty_client,now());
  insert into public.trainer_client_relations(id,trainer_id,client_id,accepted_at) values(active_relation,trainer,other_user,now());
  insert into public.workout_templates(name,origin,owner_user_id,visibility,status)
    values('Historial del alumno','user',trainer,'private','published') returning id into trainer_template;
  insert into public.scheduled_workouts(user_id,template_id,template_name,template_version,scheduled_date,source)
    values(other_user,trainer_template,'Historial del alumno',1,current_date-1,'coach') returning id into student_history;
  select membership_version into initial_membership from public.trainer_access where trainer_id=trainer;
  insert into commerce_private.customers(owner_id,customer_id) values(billed,'cus_DeletionFixture');
  select id into billed_offer from commerce_private.offers order by id limit 1;
  insert into commerce_private.orders(owner_id,offer_id,subscription_id,state)
    values(billed,billed_offer,'sub_DeletionFixture','active') returning id into billed_order;
  -- Metadato de un archivo ficticio, sin subir un objeto ni dejar residuos.
  insert into storage.objects(bucket_id,name,owner_id) values('profile-photos',media_owner||'/fixture.jpg',media_owner::text) returning id into media_id;
  insert into device_private.garmin_connections(owner_id,generation,status,garmin_user_id,tokens_cipher,access_expires_at,refresh_expires_at,can_read,can_send)
    values(garmin_owner,1,'connected','deletion-fixture-'||garmin_owner,'fixture-cipher',now()+interval '1 hour',now()+interval '1 day',true,true);
  insert into public.trainer_access(trainer_id,enabled,client_limit,last_reason) values(solo_trainer,true,5,'Fixture eliminación');
  select id into catalog_exercise from public.exercises where is_public and id<>'20000000-0000-4000-8000-000000000004' order by id limit 1;
  payload:=jsonb_build_object('name','Sesión de preparador sin alumnos','blocks',jsonb_build_array(jsonb_build_object(
    'name','Fuerza','format','straight_sets','rounds',1,'rest_after_seconds',0,
    'exercises',jsonb_build_array(jsonb_build_object('exercise_id',catalog_exercise,'sets',jsonb_build_array(jsonb_build_object('target_reps',10,'rest_after_seconds',60)))))));
  perform set_config('request.jwt.claim.sub',solo_trainer::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',solo_trainer,'session_id',solo_session,'aal','aal2')::text,true);
  set local role authenticated;
  solo_template:=public.save_trainer_workout(gen_random_uuid(),payload);
  solo_revision:=public.save_trainer_workout(gen_random_uuid(),jsonb_set(payload,'{name}','"Versión nueva"'),solo_template);
  solo_request:=(public.request_my_account_deletion(solo_trainer,'ELIMINAR')->>'id')::uuid;
  reset role;
  if public.consume_account_deletion_dispatch_ticket(ticket) then raise exception 'Trabajador habilitado por defecto'; end if;
  update account_deletion_private.worker_settings set enabled=true,ticket_hash=encode(sha256(convert_to(ticket,'UTF8')),'hex'),
    ticket_expires_at=clock_timestamp()+interval '30 seconds',ticket_used=false;
  if public.consume_account_deletion_dispatch_ticket(rpad('X',43,'X')) then raise exception 'Ticket arbitrario aceptado'; end if;
  if not public.consume_account_deletion_dispatch_ticket(ticket) then raise exception 'Ticket de un uso rechazado'; end if;
  if public.consume_account_deletion_dispatch_ticket(ticket) then raise exception 'Ticket reutilizado'; end if;

  perform set_config('request.jwt.claim.sub',athlete::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',athlete,'session_id',athlete_session,'aal','aal1')::text,true);
  set local role authenticated;
  if public.get_my_account_deletion(athlete) is not null then raise exception 'Se inventa solicitud'; end if;
  begin perform public.request_my_account_deletion(other_user,'ELIMINAR'); raise exception 'Borrado ajeno permitido';
    exception when insufficient_privilege then null; end;
  begin perform public.request_my_account_deletion(athlete,'NO'); raise exception 'Sin confirmación';
    exception when invalid_parameter_value then null; end;
  begin perform public.admin_list_account_deletion_requests(); raise exception 'Deportista lee solicitudes ajenas';
    exception when insufficient_privilege then null; end;
  result:=public.request_my_account_deletion(athlete,'ELIMINAR');
  request_id:=(result->>'id')::uuid;
  if result->>'state'<>'requested' or public.request_my_account_deletion(athlete,'ELIMINAR')->>'id'<>request_id::text then
    raise exception 'Solicitud no idempotente'; end if;
  if public.get_my_account_deletion(athlete)->>'id'<>request_id::text then raise exception 'Estado incorrecto'; end if;
  reset role;

  perform set_config('request.jwt.claim.sub',media_owner::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',media_owner,'session_id',media_session,'aal','aal1')::text,true);
  set local role authenticated;
  media_request:=(public.request_my_account_deletion(media_owner,'ELIMINAR')->>'id')::uuid;
  begin perform public.claim_account_deletion_external_job(lease); raise exception 'Un cliente reclama archivos';
    exception when insufficient_privilege then null; end;
  reset role;

  perform set_config('request.jwt.claim.sub',other_user::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',other_user,'session_id',athlete_session,'aal','aal1')::text,true);
  set local role authenticated;
  begin perform public.request_my_account_deletion(other_user,'ELIMINAR'); raise exception 'Sesión ajena aceptada';
    exception when insufficient_privilege then null; end;
  reset role;

  perform set_config('request.jwt.claim.sub',trainer::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',trainer,'session_id',trainer_session,'aal','aal1')::text,true);
  set local role authenticated;
  begin perform public.request_my_account_deletion(trainer,'ELIMINAR'); raise exception 'MFA omitido';
    exception when insufficient_privilege then null; end;
  reset role;
  update auth.sessions set aal='aal2' where id=trainer_session;
  perform set_config('request.jwt.claims',jsonb_build_object('sub',trainer,'session_id',trainer_session,'aal','aal2')::text,true);
  set local role authenticated;
  trainer_request:=(public.request_my_account_deletion(trainer,'ELIMINAR')->>'id')::uuid;
  reset role;

  perform set_config('request.jwt.claim.sub',billed::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',billed,'session_id',billed_session,'aal','aal1')::text,true);
  set local role authenticated;
  billed_request:=(public.request_my_account_deletion(billed,'ELIMINAR')->>'id')::uuid;
  reset role;

  if account_deletion_private.process_request(request_id)<>'review' then
    raise exception 'La cuenta personal no se elimina: %',(select review_reason from account_deletion_private.requests where id=request_id);
  end if;
  if exists(select 1 from auth.users where id=athlete) or exists(select 1 from public.profiles where id=athlete)
    or exists(select 1 from public.exercises where id=exercise_id) or exists(select 1 from public.workout_templates where id=template_id)
    or exists(select 1 from public.scheduled_workouts where id=schedule_id) or exists(select 1 from public.routines where id=old_routine)
    or exists(select 1 from auth.sessions where user_id=athlete) then raise exception 'Quedan datos de cuenta personal'; end if;
  result:=public.claim_account_deletion_external_job(lease);
  if result->>'id'<>request_id::text or result->>'kind'<>'store_billing' then raise exception 'Falta la comprobación de cuenta Free en RevenueCat'; end if;
  perform public.record_account_deletion_store_check(request_id,lease,'removed');
  if public.finish_account_deletion_external_job(request_id,lease)<>'completed' then raise exception 'No finaliza tras la confirmación de tienda'; end if;
  if not exists(select 1 from account_deletion_private.requests where id=request_id and owner_id is null and state='completed')
    or account_deletion_private.process_request(request_id)<>'completed' then raise exception 'Recibo de eliminación incorrecto'; end if;
  set local role anon;
  result:=public.get_account_deletion_receipt(request_id);
  if result->>'state'<>'completed' or result->>'account_removed'<>'true' or (select count(*) from jsonb_object_keys(result))<>3 then raise exception 'Justificante incorrecto o con datos personales'; end if;
  if public.get_account_deletion_receipt(gen_random_uuid()) is not null then raise exception 'Se inventa un justificante'; end if;
  begin perform public.request_my_account_deletion(other_user,'ELIMINAR'); raise exception 'Solicitud anónima aceptada';
    exception when insufficient_privilege then null; end;
  reset role;
  if account_deletion_private.process_request(solo_request)<>'completed' then
    raise exception 'No elimina preparador sin alumnos: %',(select review_reason from account_deletion_private.requests where id=solo_request); end if;
  if exists(select 1 from public.workout_templates where id in (solo_template,solo_revision))
    or not exists(select 1 from public.exercises where id=catalog_exercise) then raise exception 'Elimina recurso de otro propietario'; end if;
  perform set_config('request.jwt.claim.sub',empty_client::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',empty_client,'session_id',empty_session,'aal','aal1')::text,true);
  set local role authenticated;
  empty_request:=(public.request_my_account_deletion(empty_client,'ELIMINAR')->>'id')::uuid;
  reset role;
  if account_deletion_private.process_request(empty_request)<>'completed' then
    raise exception 'No elimina alumno sin historial: %',(select review_reason from account_deletion_private.requests where id=empty_request); end if;
  if exists(select 1 from public.trainer_client_relations where id=empty_relation)
    or not exists(select 1 from public.trainer_clients where trainer_id=trainer and client_id=other_user)
    or not exists(select 1 from public.trainer_access where trainer_id=trainer and membership_version=initial_membership+1) then
    raise exception 'No conserva al preparador o su cupo tras eliminar el alumno'; end if;

  if account_deletion_private.process_request(trainer_request)<>'completed' then
    raise exception 'No se elimina la cuenta profesional: %',(select review_reason from account_deletion_private.requests where id=trainer_request); end if;
  if not exists(select 1 from public.trainer_clients where trainer_id=trainer and client_id=other_user)
    or not exists(select 1 from auth.users where id=other_user)
    or not exists(select 1 from public.scheduled_workouts where id=student_history and user_id=other_user)
    or not exists(select 1 from public.workout_templates where id=trainer_template)
    or not exists(select 1 from public.trainer_client_relations where id=active_relation and ended_at is not null)
    or exists(select 1 from public.trainer_access where trainer_id=trainer and enabled)
    or exists(select 1 from auth.users where id=trainer)
    or not exists(select 1 from public.profiles where id=trainer and retired_at is not null and auth_owner_id is null and full_name='Cuenta eliminada') then
    raise exception 'No cierra el servicio preservando historia y plaza del alumno'; end if;
  perform set_config('request.jwt.claim.sub',other_user::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',other_user,'session_id',other_session,'aal','aal1')::text,true);
  set local role authenticated;
  if not exists(select 1 from public.scheduled_workouts where id=student_history) then raise exception 'El alumno pierde su historial'; end if;
  reset role;
  perform set_config('request.jwt.claim.sub',trainer::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',trainer,'session_id',trainer_session,'aal','aal2')::text,true);
  set local role authenticated;
  begin perform public.account_deletion_assert_identity_available(); raise exception 'JWT antiguo puede usar la API';
    exception when insufficient_privilege then null; end;
  if exists(select 1 from public.profiles where id=trainer) or exists(select 1 from public.workout_templates where id=trainer_template) then
    raise exception 'JWT antiguo puede consultar el historial conservado'; end if;
  reset role;
  begin insert into public.trainer_client_relations(trainer_id,client_id) values(trainer,other_user);
    raise exception 'Reabre una relación de la cuenta que se elimina'; exception when insufficient_privilege then null; end;
  if account_deletion_private.process_request(billed_request)<>'review'
    or not exists(select 1 from commerce_private.customers where owner_id=billed) then raise exception 'Se elimina evidencia comercial'; end if;
  update account_deletion_private.requests set next_external_attempt=clock_timestamp()+interval '1 day' where id=billed_request;

  if account_deletion_private.process_request(media_request)<>'review' then raise exception 'Borrado sin confirmar archivo'; end if;
  result:=public.claim_account_deletion_external_job(lease);
  if result->>'id'<>media_request::text or result->>'owner_id'<>media_owner::text or result->'files'->0->>'path'<>media_owner||'/fixture.jpg' then
    raise exception 'El destino sellado de Storage no coincide: %',result;
  end if;
  begin perform public.finish_account_deletion_external_job(media_request,gen_random_uuid()); raise exception 'Se acepta lease ajeno';
    exception when serialization_failure then null; end;
  if public.finish_account_deletion_external_job(media_request,lease)<>'review' then raise exception 'Se completa con archivos pendientes'; end if;
  if not exists(select 1 from storage.objects where id=media_id) then raise exception 'Se elimina metadato de Storage por SQL'; end if;

  perform set_config('request.jwt.claim.sub',garmin_owner::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',garmin_owner,'session_id',garmin_session,'aal','aal1')::text,true);
  set local role authenticated;
  garmin_request:=(public.request_my_account_deletion(garmin_owner,'ELIMINAR')->>'id')::uuid;
  reset role;
  if not exists(select 1 from device_private.garmin_connections where owner_id=garmin_owner and status='disconnecting' and not can_read and not can_send) then
    raise exception 'No se inicia la revocación del dispositivo'; end if;
  if account_deletion_private.process_request(garmin_request)<>'review' then raise exception 'Se elimina antes de desconectar Garmin'; end if;
  result:=public.claim_account_deletion_external_job(lease);
  if result->>'id'<>garmin_request::text or result->>'kind'<>'device_connection' then raise exception 'Trabajo Garmin incorrecto'; end if;
  result:=device_private.garmin_account_command('claim_revoke',garmin_owner,null,jsonb_build_object('lease_id',device_lease));
  if result->>'tokens_cipher'<>'fixture-cipher' then raise exception 'El trabajo de revocación no corresponde al propietario'; end if;
  -- Un dispositivo distinto o una caída del proveedor nunca acreditan la baja.
  begin
    perform device_private.garmin_account_command('identify_revoke',garmin_owner,null,
      jsonb_build_object('lease_id',device_lease,'generation',1,'garmin_user_id','otra-identidad'));
    raise exception 'Se autoriza desconectar otra identidad Garmin';
  exception when invalid_parameter_value then null; end;
  perform device_private.garmin_account_command('fail_revoke',garmin_owner,null,
    jsonb_build_object('lease_id',device_lease,'generation',1));
  if public.finish_account_deletion_external_job(garmin_request,lease)<>'review'
    or not exists(select 1 from auth.users where id=garmin_owner)
    or not exists(select 1 from device_private.garmin_connections where owner_id=garmin_owner
      and status='revocation_pending' and not can_read and not can_send and tokens_cipher='fixture-cipher') then
    raise exception 'La desconexión fallida pierde el reintento o deja permisos activos'; end if;
  update account_deletion_private.requests set next_external_attempt=clock_timestamp() where id=garmin_request;
  lease:=gen_random_uuid();
  result:=public.claim_account_deletion_external_job(lease);
  if result->>'id' is distinct from garmin_request::text then raise exception 'Se pierde el reintento de Garmin'; end if;
  device_lease:=gen_random_uuid();
  result:=device_private.garmin_account_command('claim_revoke',garmin_owner,null,jsonb_build_object('lease_id',device_lease));
  if result->>'tokens_cipher' is distinct from 'fixture-cipher' then raise exception 'La conexión no se puede recuperar'; end if;
  perform device_private.garmin_account_command('identify_revoke',garmin_owner,null,
    jsonb_build_object('lease_id',device_lease,'generation',1,'garmin_user_id','deletion-fixture-'||garmin_owner));
  perform device_private.garmin_account_command('finish_revoke',garmin_owner,null,jsonb_build_object('lease_id',device_lease,'generation',1));
  if public.finish_account_deletion_external_job(garmin_request,lease)<>'completed' then raise exception 'No completa tras revocar Garmin'; end if;

  begin insert into commerce_private.orders(owner_id,offer_id) values(billed,billed_offer);
    raise exception 'Permite nueva compra después de solicitar eliminación'; exception when insufficient_privilege then null; end;
  update account_deletion_private.requests set next_external_attempt=clock_timestamp() where id=billed_request;
  result:=public.claim_account_deletion_external_job(lease);
  if result->>'id'<>billed_request::text or result->>'kind'<>'billing'
    or result->'billing_order'->>'order_id'<>billed_order::text or result->'billing_order'->>'customer_id'<>'cus_DeletionFixture' then
    raise exception 'El trabajo de Stripe no corresponde a la solicitud'; end if;
  begin perform public.record_account_deletion_stripe_check(billed_request,gen_random_uuid(),billed_order);
    raise exception 'Acepta comprobación comercial fuera del lease'; exception when serialization_failure then null; end;
  if not exists(select 1 from commerce_private.orders where id=billed_order and state='active') then
    raise exception 'Se cancela sin comprobación válida de Stripe'; end if;
  perform public.record_account_deletion_stripe_check(billed_request,lease,billed_order);
  result:=to_jsonb(public.finish_account_deletion_external_job(billed_request,lease));
  if result#>>'{}'<>'completed'
    or not exists(select 1 from commerce_private.orders where id=billed_order and state='canceled'
      and not cancel_at_period_end and subscription_id='sub_DeletionFixture')
    or exists(select 1 from auth.users where id=billed)
    or not exists(select 1 from public.profiles where id=billed and retired_at is not null and auth_owner_id is null) then
    raise exception 'No consta la comprobación o se pierde el historial comercial: estado %, motivo %, orden %, auth %, referencia %',result,
      (select review_reason from account_deletion_private.requests where id=billed_request),
      exists(select 1 from commerce_private.orders where id=billed_order),exists(select 1 from auth.users where id=billed),
      exists(select 1 from public.profiles where id=billed and retired_at is not null and auth_owner_id is null); end if;

  insert into auth.users(id,email) values(store_owner,store_owner||'@deletion.invalid');
  insert into auth.sessions(id,user_id,aal) values(store_session,store_owner,'aal1');
  insert into public.revenuecat_pro_state(user_id,environment,active,product_identifier,store,valid_until,observed_at)
    values(store_owner,'SANDBOX',true,'entrenaop_pro_annual','app_store',now()+interval '1 day',now());
  insert into public.revenuecat_processed_events(event_id,user_id,event_type) values('fixture-deletion-event',store_owner,'INITIAL_PURCHASE');
  perform set_config('request.jwt.claim.sub',store_owner::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',store_owner,'session_id',store_session,'aal','aal1')::text,true);
  set local role authenticated;
  store_request:=(public.request_my_account_deletion(store_owner,'ELIMINAR')->>'id')::uuid;
  reset role;
  if account_deletion_private.process_request(store_request)<>'review' then raise exception 'Se omite la limpieza de tienda'; end if;
  if exists(select 1 from auth.users where id=store_owner) or public.has_pro_access(store_owner)
    or not exists(select 1 from account_deletion_private.store_purchase_archive a where a.request_id=store_request
      and not (a.purchase_snapshot ? 'user_id') and a.events->0->>'event_id'='fixture-deletion-event' and not (a.events->0 ? 'user_id')) then
    raise exception 'No retira la identidad o conserva incorrectamente la compra'; end if;
  result:=public.claim_account_deletion_external_job(lease);
  if result->>'id'<>store_request::text or result->>'kind'<>'store_billing' then raise exception 'Trabajo de tienda incorrecto'; end if;
  -- Si el proceso cae tras retirar Auth, el justificante no debe certificar
  -- una eliminación total hasta que se confirme la retirada del proveedor.
  set local role anon;
  result:=public.get_account_deletion_receipt(store_request);
  if result is distinct from jsonb_build_object('state','pending','account_removed',true,'completed_at',null)
    or public.get_account_deletion_receipt(store_owner) is not null then
    raise exception 'Se filtran datos o se da por terminada una limpieza de tienda pendiente';
  end if;
  reset role;
  if public.claim_account_deletion_external_job(gen_random_uuid()) is not null then
    raise exception 'Se entrega el trabajo a dos procesos a la vez';
  end if;
  update account_deletion_private.requests set external_lease_until=clock_timestamp()-interval '1 second'
    where id=store_request;
  begin
    perform public.record_account_deletion_store_check(store_request,lease,'removed');
    raise exception 'Se acepta una confirmación tras el vencimiento';
  exception when serialization_failure then null;
  end;
  lease:=gen_random_uuid();
  result:=public.claim_account_deletion_external_job(lease);
  if result->>'id' is distinct from store_request::text or result->>'kind' is distinct from 'store_billing' then
    raise exception 'Se pierde el trabajo del proceso interrumpido';
  end if;
  begin
    perform public.finish_account_deletion_external_job(store_request,gen_random_uuid());
    raise exception 'Otro proceso liberó el reintento';
  exception when serialization_failure then null;
  end;
  perform public.record_account_deletion_store_check(store_request,lease,'shared');
  if public.finish_account_deletion_external_job(store_request,lease)<>'review' then raise exception 'Se da por eliminada una identidad compartida en el proveedor'; end if;
  if not exists(select 1 from account_deletion_private.requests where id=store_request and review_reason='store_shared')
    or not exists(select 1 from auth.users where id=other_user) then raise exception 'No conserva la revisión del alias compartido'; end if;
  update public.revenuecat_access_settings set environment='SANDBOX' where singleton;
  if public.apply_revenuecat_pro_snapshot(store_owner,'SANDBOX',true,'entrenaop_pro_annual','app_store',now()+interval '1 day',now(),'fixture-late','RENEWAL') is not null
    or exists(select 1 from public.revenuecat_pro_state where user_id=store_owner) then raise exception 'Un aviso tardío recrea el acceso eliminado'; end if;

  perform set_config('request.jwt.claim.sub',manager::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',manager,'aal','aal1')::text,true);
  set local role authenticated;
  result:=public.admin_list_account_deletion_requests();
  if exists(select 1 from jsonb_array_elements(result) r where r->>'id'=trainer_request::text) then
    raise exception 'La solicitud finalizada sigue en la cola'; end if;
  if not exists(select 1 from jsonb_array_elements(result) r where r->>'id'=store_request::text and r->>'review_reason'='store_shared') then
    raise exception 'No aparece la limpieza compartida pendiente'; end if;
  if public.admin_retry_account_deletion(store_request)<>'review' then raise exception 'Reintento no conserva la comprobación externa'; end if;
  reset role;
  result:=public.claim_account_deletion_external_job(lease);
  if result->>'id'<>store_request::text or result->>'kind'<>'store_billing' then raise exception 'No se reencola limpieza de tienda'; end if;
  perform public.record_account_deletion_store_check(store_request,lease,'removed');
  if public.finish_account_deletion_external_job(store_request,lease)<>'completed' then raise exception 'No finaliza con confirmación de proveedor'; end if;
end $$;

select 'Solicitudes, autorización, idempotencia, borrado personal, revisión profesional y comercial: OK' as result;
rollback;
