-- Los medios compartidos jamás se purgan. Para un medio privado se reutiliza
-- el trabajador de medios y se exige su confirmación. Solo metadatos ficticios.
begin;
set local statement_timeout='60s';
do $$
declare
  coach uuid:=gen_random_uuid(); pupil uuid:=gen_random_uuid(); private_owner uuid:=gen_random_uuid();
  coach_session uuid:=gen_random_uuid(); private_session uuid:=gen_random_uuid(); relation uuid:=gen_random_uuid();
  shared_path text; private_path text; exercise uuid; session_template uuid; scheduled uuid:=gen_random_uuid(); execution uuid;
  request_id uuid; private_request uuid; job uuid; lease uuid:=gen_random_uuid(); batch jsonb;
  empty_video uuid; empty_provider uuid:=gen_random_uuid(); video_job uuid;
  target text; source_id uuid; digest text:=repeat('a',64); outsider uuid:=gen_random_uuid();
  clip uuid; pupil_session uuid:=gen_random_uuid(); clip_request uuid; provider uuid:=gen_random_uuid();
begin
  update public.revenuecat_access_settings set environment='DISABLED' where singleton;
  insert into auth.users(id,email) values(coach,coach||'@media-history.invalid'),(pupil,pupil||'@media-history.invalid'),
    (private_owner,private_owner||'@media-history.invalid');
  insert into auth.sessions(id,user_id,aal) values(coach_session,coach,'aal2'),(private_session,private_owner,'aal2');
  insert into auth.mfa_factors(id,user_id,factor_type,status,created_at,updated_at) values
    (gen_random_uuid(),coach,'totp','verified',now(),now()),(gen_random_uuid(),private_owner,'totp','verified',now(),now());
  insert into public.trainer_access(trainer_id,enabled,client_limit,last_reason) values(coach,true,5,'Fixture compartido'),(private_owner,true,5,'Fixture privado');
  insert into public.trainer_client_relations(id,trainer_id,client_id) values(relation,coach,pupil);
  perform set_config('request.jwt.claim.sub',coach::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',coach,'role','authenticated','session_id',coach_session,'aal','aal2')::text,true);
  set local role authenticated;
  shared_path:=public.reserve_trainer_exercise_image(gen_random_uuid());
  reset role;
  insert into auth.users(id,email) values(outsider,outsider||'@media-history.invalid');
  insert into storage.objects(bucket_id,name,owner,owner_id,metadata) values('trainer-exercise-images',shared_path,coach,coach::text,
    '{"size":300,"mimetype":"image/jpeg"}') returning id into source_id;
  set local role authenticated;
  exercise:=public.save_trainer_exercise(gen_random_uuid(),jsonb_build_object('name','Ejercicio compartido','description','Control técnico',
    'muscle_groups',jsonb_build_array('espalda'),'equipment',jsonb_build_array('barra'),'difficulty','intermedio','exercise_type','repeticiones','image_path',shared_path));
  session_template:=public.save_trainer_workout(gen_random_uuid(),jsonb_build_object('name','Sesión con imagen histórica',
    'blocks',jsonb_build_array(jsonb_build_object('name','Bloque','format','straight_sets','rounds',1,'rest_after_seconds',0,
      'exercises',jsonb_build_array(jsonb_build_object('exercise_id',exercise,'sets',jsonb_build_array(jsonb_build_object('target_reps',8,'rest_after_seconds',60))))))));
  perform public.assign_trainer_workout(scheduled,relation,session_template,current_date,null);
  perform set_config('request.jwt.claim.sub',pupil::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',pupil,'role','authenticated','aal','aal1')::text,true);
  execution:=public.start_scheduled_workout(scheduled);
  clip:=public.reserve_exercise_video_upload('client_technique',gen_random_uuid(),42,'fixture.b-cdn.net',1000000,scheduled,execution,
    (select id from public.workout_execution_sets where execution_id=execution limit 1));
  reset role;
  perform public.claim_exercise_video_creation(clip,lease);
  perform public.complete_exercise_video_creation(clip,lease,provider);
  update public.exercise_video_assets set status='ready',duration_seconds=60,playback_bytes=1000000,provider_storage_bytes=2000000,
    creation_guard_until=clock_timestamp()-interval '10 minutes' where id=clip;
  set local role authenticated;
  perform public.complete_workout_set((select id from public.workout_execution_sets where execution_id=execution limit 1),p_actual_reps=>8);
  perform public.finish_workout_execution(execution,5,'Historial con fotografía',null,null,'manual');
  perform set_config('request.jwt.claim.sub',coach::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',coach,'role','authenticated','session_id',coach_session,'aal','aal2')::text,true);
  request_id:=(public.request_my_account_deletion(coach,'ELIMINAR')->>'id')::uuid;
  reset role;
  if account_deletion_private.process_request(request_id)<>'review' then raise exception 'Se elimina Auth antes de resolver la propiedad del archivo histórico'; end if;
  if not exists(select 1 from account_deletion_private.requests where id=request_id and review_reason='media')
    or exists(select 1 from trainer_private.media_cleanup_jobs where path=shared_path and state in ('queued','deleting','deleted'))
    or not exists(select 1 from storage.objects where name=shared_path and bucket_id='trainer-exercise-images')
    or not exists(select 1 from public.workout_execution_sets where execution_id=execution and exercise_image_path=shared_path) then
    raise exception 'Se programa o pierde una imagen que pertenece al historial del alumno'; end if;
  perform set_config('request.jwt.claim.sub',pupil::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',pupil,'role','authenticated','aal','aal1')::text,true);
  set local role authenticated;
  if not exists(select 1 from public.workout_executions where id=execution)
    or not exists(select 1 from storage.objects where name=shared_path and bucket_id='trainer-exercise-images') then raise exception 'El alumno pierde su acceso histórico'; end if;
  reset role;

  perform set_config('request.jwt.claims','{"role":"service_role"}',true);
  batch:=public.claim_account_deletion_external_job(lease);
  target:=batch->'image'->>'destination';
  if batch->>'kind' is distinct from 'history_image' or batch->'image'->>'path' is distinct from shared_path
    or target is null or target not like 'history/%' or batch->'files'<>'[]'::jsonb then
    raise exception 'La reserva protegida no llega al circuito histórico: %',batch; end if;
  perform set_config('storage.allow_delete_query','true',true);
  begin delete from storage.objects where id=source_id; raise exception 'El original se retira antes de comprobar la copia';
    exception when insufficient_privilege then null; end;
  begin
    insert into storage.objects(bucket_id,name,metadata) values('trainer-exercise-images',target,'{"size":299,"mimetype":"image/jpeg"}');
    perform public.verify_account_deletion_image(request_id,lease,source_id,digest); raise exception 'Acepta copia incompleta';
    exception when no_data_found then null; end;
  -- Metadato de respuesta del proveedor simulado para una copia válida.
  insert into storage.objects(bucket_id,name,metadata) values('trainer-exercise-images',target,'{"size":300,"mimetype":"image/jpeg"}');
  begin perform public.verify_account_deletion_image(request_id,gen_random_uuid(),source_id,digest); raise exception 'Acepta lease ajena';
    exception when insufficient_privilege then null; end;
  if not public.verify_account_deletion_image(request_id,lease,source_id,digest) then raise exception 'Fallo al confirmar copia'; end if;
  if public.verify_account_deletion_image(request_id,lease,source_id,repeat('b',64)) then raise exception 'Admite sustitución de bytes'; end if;
  -- Corte entre verificar y retirar. Una lease caducada no autoriza el DELETE
  -- y la siguiente reclamación debe reutilizar y verificar el mismo destino.
  update account_deletion_private.requests set external_lease_until=clock_timestamp()-interval '1 second' where id=request_id;
  begin delete from storage.objects where id=source_id; raise exception 'Permite retirar el original después de expirar la reserva';
    exception when insufficient_privilege then null; end;
  lease:=gen_random_uuid();
  batch:=public.claim_account_deletion_external_job(lease);
  if batch->'image'->>'destination' is distinct from target or batch->'image'->>'copied' is distinct from 'true'
    or not public.verify_account_deletion_image(request_id,lease,source_id,digest) then
    raise exception 'Una interrupción hace perder la reserva histórica'; end if;
  begin delete from storage.objects where name=target and bucket_id='trainer-exercise-images'; raise exception 'Permite borrar el archivo verificado';
    exception when insufficient_privilege then null; end;
  -- Simula la API autenticada después del acuse (todo revierte en ROLLBACK).
  delete from storage.objects where id=source_id;
  perform set_config('storage.allow_delete_query','false',true);
  if public.finish_account_deletion_external_job(request_id,lease)<>'completed' then
    raise exception 'No completa la retirada tras verificar la imagen: %',(select review_reason from account_deletion_private.requests where id=request_id); end if;
  if exists(select 1 from auth.users where id=coach) then raise exception 'El profesional conserva Auth'; end if;
  perform set_config('request.jwt.claim.sub',pupil::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',pupil,'role','authenticated','aal','aal1')::text,true);
  set local role authenticated;
  if public.resolve_trainer_history_images(array[shared_path])->>shared_path is distinct from target
    or not exists(select 1 from storage.objects where name=target and bucket_id='trainer-exercise-images')
    or not exists(select 1 from public.workout_execution_sets where execution_id=execution and exercise_image_path=shared_path) then
    raise exception 'La baja altera la ruta histórica o impide al alumno ver la foto'; end if;
  perform set_config('request.jwt.claim.sub',outsider::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',outsider,'role','authenticated','aal','aal1')::text,true);
  if public.resolve_trainer_history_images(array[shared_path])<>'{}'::jsonb
    or exists(select 1 from storage.objects where name=target and bucket_id='trainer-exercise-images') then
    raise exception 'Otro deportista puede descubrir o abrir la fotografía'; end if;
  reset role;

  if not exists(select 1 from public.exercise_video_assets where id=clip and created_by=pupil and cleanup_state='active')
    or exists(select 1 from trainer_private.media_cleanup_jobs where asset_id=clip) then
    raise exception 'La baja del preparador afecta al vídeo de técnica de otra persona'; end if;
  insert into auth.sessions(id,user_id,aal) values(pupil_session,pupil,'aal1');
  perform set_config('request.jwt.claim.sub',pupil::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',pupil,'role','authenticated','session_id',pupil_session,'aal','aal1')::text,true);
  set local role authenticated;
  if not public.can_read_exercise_video('https://fixture.b-cdn.net/'||provider||'/play_720p.mp4') then
    raise exception 'El alumno ha perdido su propio vídeo de técnica'; end if;
  clip_request:=(public.request_my_account_deletion(pupil,'ELIMINAR')->>'id')::uuid;
  reset role;
  if account_deletion_private.process_request(clip_request)<>'review'
    or not exists(select 1 from public.workout_executions where id=execution) then raise exception 'Se retira el resultado antes de confirmar el vídeo'; end if;
  update trainer_private.media_cleanup_settings set enabled=true where singleton;
  perform set_config('request.jwt.claims',jsonb_build_object('sub',pupil,'role','service_role')::text,true);
  set local role service_role;
  batch:=public.claim_exercise_media_cleanup(3,pupil,lease,'trainer');
  if jsonb_array_length(batch)<>1 or batch->0->>'asset_id' is distinct from clip::text or batch->0->>'provider_video_id' is distinct from provider::text then
    raise exception 'No se reclama el vídeo del deportista: %',batch; end if;
  job:=(batch->0->>'job_id')::uuid;
  perform public.finish_exercise_media_cleanup(job,lease,false,'provider_unavailable');
  reset role;
  if account_deletion_private.process_request(clip_request)<>'review' or not exists(select 1 from public.workout_executions where id=execution) then
    raise exception 'El fallo de Bunny retira el historial sin confirmar el clip'; end if;
  update trainer_private.media_cleanup_jobs set available_at=clock_timestamp()-interval '1 minute' where id=job;
  lease:=gen_random_uuid();
  set local role service_role;
  batch:=public.claim_exercise_media_cleanup(3,pupil,lease,'trainer');
  if batch->0->>'job_id' is distinct from job::text then raise exception 'Pierde el trabajo al reintentar'; end if;
  perform public.finish_exercise_media_cleanup(job,lease,true);
  reset role;
  if account_deletion_private.process_request(clip_request)<>'completed' then
    raise exception 'No completa la retirada tras confirmar el vídeo: %',(select review_reason from account_deletion_private.requests where id=clip_request); end if;
  if exists(select 1 from auth.users where id=pupil) or exists(select 1 from public.exercise_video_assets where id=clip) then
    raise exception 'Quedan Auth o el clip tras la confirmación'; end if;

  perform set_config('request.jwt.claim.sub',private_owner::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',private_owner,'role','authenticated','session_id',private_session,'aal','aal2')::text,true);
  set local role authenticated;
  private_path:=public.reserve_trainer_exercise_image(gen_random_uuid());
  -- Una reserva de Trainer puede tener GUID y firma de subida, aunque el
  -- preparador haya abandonado el formulario antes de enviar el archivo.
  empty_video:=public.reserve_exercise_video_upload('trainer_exercise',gen_random_uuid(),42,'fixture.b-cdn.net',1000);
  reset role;
  perform public.claim_exercise_video_creation(empty_video,lease);
  perform public.complete_exercise_video_creation(empty_video,lease,empty_provider);
  perform public.prepare_exercise_video_upload(empty_video,clock_timestamp()+interval '1 hour');
  insert into storage.objects(bucket_id,name,owner,owner_id) values('trainer-exercise-images',private_path,private_owner,private_owner::text);
  set local role authenticated;
  private_request:=(public.request_my_account_deletion(private_owner,'ELIMINAR')->>'id')::uuid;
  reset role;
  if account_deletion_private.process_request(private_request)<>'review' then raise exception 'Se elimina la cuenta antes del archivo privado'; end if;
  select id into strict job from trainer_private.media_cleanup_jobs where owner_id=private_owner and path=private_path and state='queued';
  update trainer_private.media_cleanup_settings set enabled=true where singleton;
  perform set_config('request.jwt.claims',jsonb_build_object('sub',private_owner,'role','service_role')::text,true);
  set local role service_role;
  batch:=public.claim_exercise_media_cleanup(3,private_owner,lease,'trainer');
  if jsonb_array_length(batch)<>1 or batch->0->>'job_id'<>job::text then raise exception 'No reclama precisamente el medio privado'; end if;
  begin perform public.finish_exercise_media_cleanup(job,lease,true); raise exception 'Confirma un archivo aún registrado';
    exception when invalid_parameter_value then null; end;
  -- Solo en la prueba: simula la confirmación de la API de Storage al retirar
  -- el metadato ficticio. El código de producto jamás ejecuta este DELETE.
  perform set_config('storage.allow_delete_query','true',true);
  delete from storage.objects where bucket_id='trainer-exercise-images' and name=private_path;
  perform set_config('storage.allow_delete_query','false',true);
  perform public.finish_exercise_media_cleanup(job,lease,true);
  reset role;
  if account_deletion_private.process_request(private_request)<>'review'
    or not exists(select 1 from auth.users where id=private_owner) then
    raise exception 'Se retira Auth cuando aún queda una subida privada pendiente'; end if;
  select j.id into strict video_job from trainer_private.media_cleanup_jobs j
    join public.exercise_video_assets a on a.id=j.asset_id
    where j.owner_id=private_owner and a.id=empty_video and j.state='queued'
      and j.available_at>=a.upload_lease_until and j.attempts=0;
  -- Avanza solo el reloj de la reserva sintética una vez protegida la subida.
  update public.exercise_video_assets set creation_guard_until=clock_timestamp()-interval '10 minutes',
    upload_lease_until=clock_timestamp()-interval '10 minutes' where id=empty_video;
  update trainer_private.media_cleanup_jobs set available_at=clock_timestamp()-interval '1 minute' where id=video_job;
  lease:=gen_random_uuid();
  set local role service_role;
  batch:=public.claim_exercise_media_cleanup(3,private_owner,lease,'trainer');
  if jsonb_array_length(batch)<>1 or batch->0->>'job_id' is distinct from video_job::text
      or batch->0->>'provider_video_id' is distinct from empty_provider::text then
    raise exception 'Se reclama una reserva de vídeo distinta'; end if;
  perform public.finish_exercise_media_cleanup(video_job,lease,true);
  reset role;
  if account_deletion_private.process_request(private_request)<>'completed' then
    raise exception 'No completa tras retirar el archivo privado: %',(select review_reason from account_deletion_private.requests where id=private_request); end if;
  if exists(select 1 from auth.users where id=private_owner) or exists(select 1 from public.profiles where id=private_owner)
    or exists(select 1 from public.exercise_video_assets where id=empty_video)
    or not exists(select 1 from storage.objects where bucket_id='trainer-exercise-images' and name=target) then
    raise exception 'No elimina al titular privado o afecta al archivo protegido'; end if;
end $$;

select 'Retirada privada y copia histórica verificada con acceso exclusivo del alumno: OK' as result;
rollback;
