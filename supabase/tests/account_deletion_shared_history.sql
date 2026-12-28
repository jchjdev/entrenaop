-- Cierre de una cuenta de alumno y después de su preparador con resultados
-- reales de las RPC. Los identificadores y datos son sintéticos y se revierten.
begin;
set local statement_timeout='60s';
do $$
declare
  coach uuid:=gen_random_uuid(); first_student uuid:=gen_random_uuid(); survivor uuid:=gen_random_uuid(); isolated uuid:=gen_random_uuid();
  coach_session uuid:=gen_random_uuid(); first_session uuid:=gen_random_uuid(); survivor_session uuid:=gen_random_uuid();
  first_relation uuid:=gen_random_uuid(); survivor_relation uuid:=gen_random_uuid();
  first_schedule uuid:=gen_random_uuid(); survivor_schedule uuid; future_schedule uuid:=gen_random_uuid();
  first_execution uuid; survivor_execution uuid; execution_set uuid; isolated_template uuid;
  exercise uuid; unused_exercise uuid; old_template uuid; current_template uuid; private_template uuid; program uuid; unused_program uuid;
  program_delivery uuid:=gen_random_uuid(); form uuid; unused_form uuid; first_form uuid:=gen_random_uuid(); survivor_form uuid:=gen_random_uuid();
  assessment uuid; survivor_assessment uuid:=gen_random_uuid(); student_message uuid:=gen_random_uuid(); coach_message uuid:=gen_random_uuid();
  request_id uuid; snapshot_execution jsonb; snapshot_sets jsonb; snapshot_assignment jsonb; snapshot_delivery jsonb;
  snapshot_form jsonb; snapshot_assessment jsonb; workout_payload jsonb; form_payload jsonb; assessment_payload jsonb; program_payload jsonb;
  exercise_payload jsonb; first_result text; coach_result text;
  historic_image text;
  personal_clip uuid; retained_clip uuid; ticket uuid:=gen_random_uuid(); personal_cleanup uuid;
  retained_provider uuid:=gen_random_uuid(); clips jsonb; snapshot_clip jsonb; snapshot_comment jsonb;
begin
  update public.revenuecat_access_settings set environment='DISABLED' where singleton;
  insert into auth.users(id,email) values(coach,coach||'@history.invalid'),(first_student,first_student||'@history.invalid'),
    (survivor,survivor||'@history.invalid'),(isolated,isolated||'@history.invalid');
  update public.profiles set full_name='Preparador ficticio',peso_kg=72,avatar_url='https://example.invalid/photo' where id=coach;
  update public.profiles set full_name='Alumno ficticio' where id=first_student;
  insert into auth.sessions(id,user_id,aal) values(coach_session,coach,'aal2'),(first_session,first_student,'aal1'),(survivor_session,survivor,'aal1');
  insert into auth.mfa_factors(id,user_id,factor_type,status,created_at,updated_at) values(gen_random_uuid(),coach,'totp','verified',now(),now());
  insert into public.trainer_access(trainer_id,enabled,client_limit,last_reason) values(coach,true,5,'Fixture historial compartido');
  insert into public.trainer_client_relations(id,trainer_id,client_id) values(first_relation,coach,first_student),(survivor_relation,coach,survivor);
  insert into public.workout_templates(name,origin,owner_user_id,visibility,status) values('Aislada','user',isolated,'private','published') returning id into isolated_template;

  exercise_payload:='{"name":"Ejercicio del seguimiento","description":"Pauta técnica","muscle_groups":["espalda"],"equipment":["barra"],"difficulty":"intermedio","exercise_type":"repeticiones"}'::jsonb;
  form_payload:='{"title":"Seguimiento","description":null,"questions":[{"id":"number","position":0,"prompt":"Minutos","type":"number","required":true,"options":[],"minimum":0,"maximum":1000}]}'::jsonb;
  assessment_payload:='{"title":"Simulacro privado","tests":[{"id":"run","source":"custom","name":"Recorrido privado","unit":"seconds","direction":"lower","resolution":0.01,"instructions":"Recorre el trazado indicado y registra la marca real.","max_attempts":2,"retry_policy":"invalid_only"}]}'::jsonb;
  perform set_config('request.jwt.claim.sub',coach::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',coach,'role','authenticated','session_id',coach_session,'aal','aal2')::text,true);
  set local role authenticated;
  historic_image:=public.reserve_trainer_exercise_image(gen_random_uuid());
  -- Metadato de imagen sintético, como un objeto copiado por servicio sin
  -- titular Auth. No se sube ni se borra un fichero del bucket real.
  insert into storage.objects(bucket_id,name) values('trainer-exercise-images',historic_image);
  exercise_payload:=exercise_payload||jsonb_build_object('image_path',historic_image);
  exercise:=public.save_trainer_exercise(gen_random_uuid(),exercise_payload);
  unused_exercise:=public.save_trainer_exercise(gen_random_uuid(),jsonb_set(exercise_payload-'image_path','{name}','"Ejercicio sin compartir"'));
  workout_payload:=jsonb_build_object('name','Sesión histórica','blocks',jsonb_build_array(jsonb_build_object(
    'name','Fuerza','format','straight_sets','rounds',1,'rest_after_seconds',0,
    'exercises',jsonb_build_array(jsonb_build_object('exercise_id',exercise,'sets',jsonb_build_array(jsonb_build_object('target_reps',10,'rest_after_seconds',60)))))));
  old_template:=public.save_trainer_workout(gen_random_uuid(),workout_payload);
  perform public.assign_trainer_workout(first_schedule,first_relation,old_template,current_date,null);
  current_template:=public.save_trainer_workout(gen_random_uuid(),jsonb_set(workout_payload,'{name}','"Versión entregada"'),old_template);
  private_template:=public.save_trainer_workout(gen_random_uuid(),jsonb_set(workout_payload,'{name}','"Sesión sin compartir"'));
  program_payload:=jsonb_build_object('name','Programa entregado','mode','phased','phases',jsonb_build_array(jsonb_build_object(
    'name','Base','duration_weeks',1,'instructions','Controla el esfuerzo','sessions',jsonb_build_array(jsonb_build_object('template_id',current_template,'name','Día A')))));
  program:=public.save_trainer_program(gen_random_uuid(),program_payload);
  unused_program:=public.save_trainer_program(gen_random_uuid(),jsonb_set(program_payload,'{name}','"Programa privado sin entregar"'));
  perform public.assign_trainer_program(program_delivery,survivor_relation,program,jsonb_build_array(jsonb_build_object('phase',0,'session',0,'date',current_date)),null);
  perform public.assign_trainer_workout(future_schedule,survivor_relation,current_template,current_date+1,null);
  form:=public.save_trainer_form(gen_random_uuid(),form_payload);
  unused_form:=public.save_trainer_form(gen_random_uuid(),jsonb_set(form_payload,'{title}','"Formulario sin entregar"'));
  perform public.assign_trainer_form(first_form,first_relation,form,current_date);
  perform public.assign_trainer_form(survivor_form,survivor_relation,form,current_date);
  assessment:=public.save_trainer_assessment(gen_random_uuid(),assessment_payload);
  perform public.assign_trainer_assessment(survivor_assessment,survivor_relation,assessment,current_date);
  perform public.send_trainer_message(coach_message,survivor_relation,'Texto personal del preparador');
  reset role;
  select scheduled_id into strict survivor_schedule from public.trainer_assignments where program_delivery_id=program_delivery;

  perform set_config('request.jwt.claim.sub',first_student::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',first_student,'role','authenticated','session_id',first_session,'aal','aal1')::text,true);
  set local role authenticated;
  first_execution:=public.start_scheduled_workout(first_schedule);
  select id into execution_set from public.workout_execution_sets where execution_id=first_execution;
  personal_clip:=public.reserve_exercise_video_upload('client_technique',gen_random_uuid(),42,'fixture.b-cdn.net',1000000,
    first_schedule,first_execution,execution_set);
  reset role;
  perform public.claim_exercise_video_creation(personal_clip,ticket);
  perform public.complete_exercise_video_creation(personal_clip,ticket,gen_random_uuid());
  update public.exercise_video_assets set status='ready',duration_seconds=60,playback_bytes=1000000,provider_storage_bytes=2000000,
    creation_guard_until=clock_timestamp()-interval '10 minutes' where id=personal_clip;
  set local role authenticated;
  perform public.set_client_technique_shared(gen_random_uuid(),personal_clip,true);
  perform public.complete_workout_set(execution_set,p_actual_reps=>7,p_actual_load_kg=>15);
  perform public.finish_workout_execution(first_execution,6,'Resultado personal del alumno eliminado',null,null,'manual');
  perform public.submit_trainer_form(gen_random_uuid(),first_form,'{"number":22}'::jsonb);
  reset role;

  perform set_config('request.jwt.claim.sub',survivor::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',survivor,'role','authenticated','session_id',survivor_session,'aal','aal1')::text,true);
  set local role authenticated;
  survivor_execution:=public.start_scheduled_workout(survivor_schedule);
  select id into execution_set from public.workout_execution_sets where execution_id=survivor_execution;
  retained_clip:=public.reserve_exercise_video_upload('client_technique',gen_random_uuid(),42,'fixture.b-cdn.net',1000000,
    survivor_schedule,survivor_execution,execution_set);
  reset role;
  perform public.claim_exercise_video_creation(retained_clip,ticket);
  perform public.complete_exercise_video_creation(retained_clip,ticket,retained_provider);
  update public.exercise_video_assets set status='ready',duration_seconds=60,playback_bytes=1000000,provider_storage_bytes=2000000,
    creation_guard_until=clock_timestamp()-interval '10 minutes' where id=retained_clip;
  set local role authenticated;
  perform public.set_client_technique_shared(gen_random_uuid(),retained_clip,true);
  perform public.complete_workout_set(execution_set,p_actual_reps=>9,p_actual_load_kg=>27);
  perform public.finish_workout_execution(survivor_execution,7,'Resultado que debe sobrevivir',null,null,'manual');
  perform public.submit_trainer_form(gen_random_uuid(),survivor_form,'{"number":47}'::jsonb);
  perform public.write_trainer_assessment(gen_random_uuid(),survivor_assessment,0,'start','{"protocols_confirmed":true}');
  perform public.write_trainer_assessment(gen_random_uuid(),survivor_assessment,1,'finish','{"run":[{"valid":true,"value":100}]}'::jsonb);
  perform public.send_trainer_message(student_message,survivor_relation,'Mensaje propio que debe sobrevivir');
  reset role;
  perform set_config('request.jwt.claim.sub',coach::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',coach,'role','authenticated','session_id',coach_session,'aal','aal2')::text,true);
  set local role authenticated;
  perform public.add_trainer_video_feedback(gen_random_uuid(),personal_clip,8,'Corrección privada del primer alumno');
  perform public.add_trainer_video_feedback(gen_random_uuid(),retained_clip,9,'Corrección histórica del segundo alumno');
  reset role;
  select to_jsonb(v) into strict snapshot_clip from public.exercise_video_assets v where id=retained_clip;
  select to_jsonb(f) into strict snapshot_comment from trainer_private.video_feedback f where asset_id=retained_clip;
  select to_jsonb(e) into snapshot_execution from public.workout_executions e where id=survivor_execution;
  select jsonb_agg(to_jsonb(s) order by s.id) into snapshot_sets from public.workout_execution_sets s where execution_id=survivor_execution;
  select to_jsonb(a) into snapshot_assignment from public.trainer_assignments a where scheduled_id=survivor_schedule;
  select to_jsonb(d) into snapshot_delivery from trainer_private.program_deliveries d where id=program_delivery;
  select to_jsonb(f) into snapshot_form from trainer_private.form_assignments f where id=survivor_form;
  select to_jsonb(a) into snapshot_assessment from trainer_private.assessment_deliveries a where id=survivor_assessment;

  perform set_config('request.jwt.claim.sub',first_student::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',first_student,'role','authenticated','session_id',first_session,'aal','aal1')::text,true);
  set local role authenticated;
  request_id:=(public.request_my_account_deletion(first_student,'ELIMINAR')->>'id')::uuid;
  reset role;
  update trainer_private.media_cleanup_settings set enabled=true where singleton;
  if account_deletion_private.process_request(request_id)<>'review' then raise exception 'Se salta el proveedor de vídeo'; end if;
  perform set_config('request.jwt.claims','{"role":"service_role"}',true);
  set local role service_role;
  clips:=public.claim_exercise_media_cleanup(3,first_student,ticket,'trainer');
  if jsonb_array_length(clips)<>1 or clips->0->>'asset_id' is distinct from personal_clip::text then
    raise exception 'Se confunden los vídeos de alumnos del mismo preparador: %',clips; end if;
  personal_cleanup:=(clips->0->>'job_id')::uuid;
  perform public.finish_exercise_media_cleanup(personal_cleanup,ticket,true);
  reset role;
  first_result:=account_deletion_private.process_request(request_id);
  if exists(select 1 from public.exercise_video_assets where id=personal_clip)
    or exists(select 1 from trainer_private.video_feedback where asset_id=personal_clip)
    or (select to_jsonb(v) from public.exercise_video_assets v where id=retained_clip) is distinct from snapshot_clip
    or (select to_jsonb(f) from trainer_private.video_feedback f where asset_id=retained_clip) is distinct from snapshot_comment then
    raise exception 'La baja del primer alumno mezcla los vídeos o las correcciones'; end if;
  if first_result<>'completed' then raise exception 'El alumno no se elimina: %',(select review_reason from account_deletion_private.requests where id=request_id); end if;
  if exists(select 1 from auth.users where id=first_student) or exists(select 1 from public.workout_executions where id=first_execution)
    or exists(select 1 from public.scheduled_workouts where id=first_schedule) or exists(select 1 from trainer_private.form_assignments where id=first_form) then
    raise exception 'Quedan datos de actividad del alumno eliminado'; end if;
  if not exists(select 1 from public.trainer_clients where client_id=first_student and trainer_id=coach and display_name='Cuenta eliminada')
    or not exists(select 1 from public.trainer_client_relations where id=survivor_relation and ended_at is null)
    or not exists(select 1 from public.trainer_access where trainer_id=coach and enabled) then raise exception 'Afecta al deportista superviviente o al servicio de su preparador'; end if;
  if (select to_jsonb(a) from public.trainer_assignments a where scheduled_id=survivor_schedule) is distinct from snapshot_assignment then
    raise exception 'Cambia la asignación del otro alumno'; end if;

  perform set_config('request.jwt.claim.sub',coach::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',coach,'role','authenticated','session_id',coach_session,'aal','aal2')::text,true);
  set local role authenticated;
  request_id:=(public.request_my_account_deletion(coach,'ELIMINAR')->>'id')::uuid;
  reset role;
  coach_result:=account_deletion_private.process_request(request_id);
  if coach_result<>'completed' then raise exception 'El preparador no se elimina: %',(select review_reason from account_deletion_private.requests where id=request_id); end if;
  if exists(select 1 from auth.users where id=coach) or exists(select 1 from auth.sessions where user_id=coach)
    or not exists(select 1 from public.profiles where id=coach and full_name='Cuenta eliminada' and avatar_url is null and peso_kg is null and auth_owner_id is null and retired_at is not null)
    or exists(select 1 from public.workout_templates where id=private_template) or exists(select 1 from public.exercises where id=unused_exercise)
    or exists(select 1 from trainer_private.programs where id=unused_program) or exists(select 1 from trainer_private.forms where id=unused_form)
    or exists(select 1 from trainer_private.workout_writes where trainer_id=coach) then raise exception 'Quedan cuenta, biblioteca privada o reintentos del preparador'; end if;
  if not exists(select 1 from public.trainer_client_relations where id=survivor_relation and ended_at is not null)
    or not exists(select 1 from public.scheduled_workouts where id=future_schedule and status='cancelled') then raise exception 'No finaliza el servicio futuro'; end if;
  if (select to_jsonb(v) from public.exercise_video_assets v where id=retained_clip) is distinct from snapshot_clip
    or (select to_jsonb(f) from trainer_private.video_feedback f where asset_id=retained_clip) is distinct from snapshot_comment
    or exists(select 1 from trainer_private.media_cleanup_jobs where asset_id=retained_clip) then
    raise exception 'La baja del preparador altera el vídeo de otro alumno o la corrección que recibió'; end if;
  if (select to_jsonb(e) from public.workout_executions e where id=survivor_execution) is distinct from snapshot_execution
    or (select jsonb_agg(to_jsonb(s) order by s.id) from public.workout_execution_sets s where execution_id=survivor_execution) is distinct from snapshot_sets
    or (select to_jsonb(a) from public.trainer_assignments a where scheduled_id=survivor_schedule) is distinct from snapshot_assignment
    or (select to_jsonb(d) from trainer_private.program_deliveries d where id=program_delivery) is distinct from snapshot_delivery
    or (select to_jsonb(f) from trainer_private.form_assignments f where id=survivor_form) is distinct from snapshot_form
    or (select to_jsonb(a) from trainer_private.assessment_deliveries a where id=survivor_assessment) is distinct from snapshot_assessment then
      raise exception 'Se ha alterado el contenido histórico del otro usuario'; end if;
  if not exists(select 1 from public.workout_templates where id=old_template)
    or not exists(select 1 from public.workout_templates where id=current_template and previous_version_id=old_template)
    or not exists(select 1 from public.exercises where id=exercise)
    or not exists(select 1 from storage.objects where bucket_id='trainer-exercise-images' and name=historic_image)
    or not exists(select 1 from trainer_private.messages where id=student_message and body='Mensaje propio que debe sobrevivir')
    or not exists(select 1 from trainer_private.messages where id=coach_message and body='Texto personal del preparador')
    or not exists(select 1 from public.workout_templates where id=isolated_template and owner_user_id=isolated) then
      raise exception 'Se pierde la versión compartida, la conversación o la cuenta aislada'; end if;

  perform set_config('request.jwt.claim.sub',survivor::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',survivor,'role','authenticated','session_id',survivor_session,'aal','aal1')::text,true);
  set local role authenticated;
  if not exists(select 1 from public.workout_executions where id=survivor_execution and notes='Resultado que debe sobrevivir') then
    raise exception 'El alumno no puede consultar su resultado'; end if;
  if not exists(select 1 from public.workout_templates where id=current_template) then raise exception 'El alumno no puede consultar la sesión'; end if;
  if not exists(select 1 from storage.objects where bucket_id='trainer-exercise-images' and name=historic_image) then
    raise exception 'El alumno pierde acceso a la imagen histórica'; end if;
  if public.get_trainer_form_submission(survivor_form)->'answers' is distinct from snapshot_form->'answers' then
    raise exception 'El alumno no puede consultar sus respuestas de formulario'; end if;
  if public.get_trainer_assessment_delivery(survivor_assessment)->'answers' is distinct from snapshot_assessment->'answers' then
    raise exception 'El alumno no puede consultar sus resultados de simulacro'; end if;
  reset role;
  perform set_config('request.jwt.claim.sub',coach::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',coach,'role','authenticated','session_id',coach_session,'aal','aal2')::text,true);
  set local role authenticated;
  if public.account_deletion_identity_available() or exists(select 1 from public.workout_templates where id=current_template) then
    raise exception 'El token antiguo del preparador sigue pudiendo consultar la sesión'; end if;
  reset role;
end $$;

select 'Eliminación real de alumno y preparador con sesiones, respuestas, versiones y conversaciones de otro alumno intactas: OK' as result;
rollback;
