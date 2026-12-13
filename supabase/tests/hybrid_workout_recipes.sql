-- Recetas y personas sintéticas. La prueba no deja datos.
begin;
set local statement_timeout = '60s';
do $$
declare
  athlete uuid := gen_random_uuid();
  coach uuid := gen_random_uuid();
  exercise uuid;
  template uuid;
  execution uuid;
  running jsonb;
  strength jsonb;
  recipe jsonb;
  section jsonb;
  draft jsonb;
  device_recipe jsonb;
  projected jsonb;
  squat_profile text;
begin
  insert into auth.users(id, email) values
    (athlete, athlete || '@hybrid-test.invalid'), (coach, coach || '@hybrid-test.invalid');
  insert into public.admin_permissions(user_id) values (coach);
  insert into auth.mfa_factors(id,user_id,factor_type,status,created_at,updated_at)
    values (gen_random_uuid(),coach,'totp','verified',now(),now());
  insert into public.trainer_access(trainer_id,enabled,client_limit,last_reason)
    values (coach,true,2,'Fixture híbrido');
  select id into strict exercise from public.exercises
    where is_public is true and id <> '20000000-0000-4000-8000-000000000004'
    order by id limit 1;

  running := '{"name":"Serie de carrera","format":"running","exercises":[{"exercise_id":"20000000-0000-4000-8000-000000000004","sets":[{"target_distance_meters":600,"running_step":{"schema_version":2,"kind":"run","completion":"distance"},"target_pace_min_seconds_per_km":260,"target_pace_max_seconds_per_km":270,"recovery_type":"passive","recovery_duration_seconds":20}]}]}';
  strength := jsonb_build_object('name','Estaciones','format','amrap','time_cap_seconds',240,
    'exercises',jsonb_build_array(jsonb_build_object('exercise_id',exercise,'sets','[{"target_reps":25}]'::jsonb)));
  recipe := jsonb_build_object('name','Rondas híbridas de prueba', 'blocks',
    jsonb_build_array(running,strength,running,strength));
  perform set_config('request.jwt.claim.sub',athlete::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',athlete,'role','authenticated','aal','aal1')::text,true);
  template := public.create_personal_workout_template(recipe);
  if (select array_agg(format::text order by order_index) from public.workout_blocks where template_id=template)
    is distinct from array['running','amrap','running','amrap'] then
    raise exception 'La receta pierde el orden de las rondas';
  end if;
  execution := public.start_workout_execution(template);
  if (select session_type from public.workout_executions where id=execution) is distinct from 'mixed'
    or (select count(*) from public.workout_execution_sets where execution_id=execution
      and target_distance_meters=600 and target_pace_min_seconds_per_km=260 and recovery_duration_seconds=20) <> 2
    or (select count(*) from public.workout_execution_sets where execution_id=execution and target_reps=25) <> 2 then
    raise exception 'La ejecución pierde la pauta de carrera o fuerza';
  end if;

  perform set_config('request.jwt.claim.sub',coach::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',coach,'role','authenticated','aal','aal2')::text,true);
  perform trainer_private.save_trainer_workout(gen_random_uuid(),recipe);
  perform public.create_admin_workout_draft(null,recipe);

  device_recipe := jsonb_build_object('source','coach','blocks',jsonb_build_array(
    jsonb_build_object('format','running','items',running->'exercises'),
    jsonb_build_object('format','straight_sets','items',strength->'exercises'),
    jsonb_build_object('format','running','items',running->'exercises')));
  projected := device_private.strength_snapshot(device_recipe);
  if projected->>'sport' is distinct from 'hybrid'
    or projected#>'{blocks,0}' is distinct from device_recipe#>'{blocks,0}'
    or projected#>'{blocks,2}' is distinct from device_recipe#>'{blocks,2}'
    or projected#>>'{blocks,1,items,0,exercise_name}' is distinct from (select name from public.exercises where id=exercise)
    or not (projected#>'{blocks,1,items,0}' ? 'exercise_code') then
    raise exception 'La proyección nativa pierde carrera o la identidad de la estación';
  end if;
  foreach squat_profile in array array['squat_bodyweight','goblet_squat','back_squat','front_squat'] loop
    select id into exercise from public.exercises
     where is_public and training_profile_code=squat_profile and training_profile_version=1
     order by id limit 1;
    if exercise is null then raise exception 'Falta el ejercicio de catálogo %',squat_profile; end if;
    projected := device_private.strength_snapshot(jsonb_set(
      device_recipe,'{blocks,1,items,0,exercise_id}',to_jsonb(exercise)));
    if projected#>>'{blocks,1,items,0,exercise_code}' is distinct from squat_profile then
      raise exception 'Garmin pierde la equivalencia específica %',squat_profile;
    end if;
  end loop;
  device_recipe := jsonb_set(device_recipe,'{blocks}',jsonb_build_array(device_recipe#>'{blocks,0}'));
  if device_private.strength_snapshot(device_recipe) is distinct from device_recipe then
    raise exception 'Cambió la receta Garmin de carrera que ya se enviaba';
  end if;

  section := '{"schema":1,"running":true,"nameText":"Carrera","descriptionText":"","durationText":"","segments":[],"blocks":[]}';
  draft := jsonb_build_object('schema',1,'context','{}'::jsonb,'editor',
    jsonb_set(section,'{running}','false') || jsonb_build_object('hybridSections',jsonb_build_array(section)));
  perform trainer_private.validate_session_work_state(draft);
  begin
    perform trainer_private.validate_session_work_state(jsonb_set(draft,'{editor,hybridSections,0,hybridSections}','[]'));
    raise exception 'El validador admite secciones híbridas anidadas';
  exception when invalid_parameter_value then null;
  end;
  if has_function_privilege('authenticated','workout_private.write_running_workout_blocks(jsonb,uuid,integer)','EXECUTE')
    or has_function_privilege('authenticated','workout_private.write_strength_workout_blocks(jsonb,uuid,integer)','EXECUTE') then
    raise exception 'Un cliente puede modificar bloques de una receta existente';
  end if;
end;
$$;
rollback;
