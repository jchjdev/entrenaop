begin;
do $$
declare
  admin_id uuid:=gen_random_uuid();
  category_id uuid;
  exercise_id uuid;
  workout_id uuid;
  original_id uuid;
  published_id uuid;
  draft_id uuid;
  payload jsonb;
  result jsonb;
  marker text := left(gen_random_uuid()::text,8);
begin
  if has_table_privilege('anon','public.guided_programs','SELECT')
    or has_table_privilege('anon','public.guided_program_follows','SELECT')
    or has_table_privilege('anon','public.guided_program_runs','SELECT')
    or has_function_privilege('anon','public.follow_guided_program(uuid)','EXECUTE')
    or has_function_privilege('anon','public.start_guided_program_session(uuid,integer,integer,uuid,boolean,integer)','EXECUTE') then
    raise exception 'La lectura pública amplió acceso a tablas u operaciones de cuenta.';
  end if;
  select id into strict exercise_id from public.exercises where is_public limit 1;
  insert into auth.users(id,email,email_confirmed_at)
    values(admin_id,admin_id||'@guest-catalog.invalid',now());
  insert into public.admin_permissions(user_id,reason)
    values(admin_id,'Prueba transaccional del catálogo de invitado');
  perform set_config('request.jwt.claim.sub',admin_id::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',admin_id,'role','authenticated','aal','aal2')::text,true);
  set local role authenticated;
  category_id:=public.save_guided_program_category('Fuerza invitado '||marker);
  workout_id:=public.create_admin_workout_draft(null,jsonb_build_object(
    'name','Sesión invitado '||marker,
    'blocks',jsonb_build_array(jsonb_build_object('name','Trabajo','format','straight_sets',
      'rounds',1,'rest_after_seconds',0,'exercises',jsonb_build_array(jsonb_build_object(
        'exercise_id',exercise_id,'sets',jsonb_build_array(jsonb_build_object(
          'target_reps',8,'rest_after_seconds',90))
      ))
    ))
  ));
  perform public.publish_admin_workout_draft(workout_id);
  payload:=jsonb_build_object(
    'name','Programa de invitado '||marker,
    'description','Fuerza de glúteo',
    'mode','guide',
    'private_marker','solo editorial',
    'phases',jsonb_build_array(jsonb_build_object(
      'name','Trabajo','sessions',jsonb_build_array(jsonb_build_object(
        'template_id',workout_id,'name','Sesión publicada','rest','{}'::jsonb
      ))
    ))
  );
  original_id:=public.save_guided_program(payload,null,array[category_id],category_id);
  perform public.set_guided_program_status(original_id,'published');
  published_id:=public.save_guided_program(payload,original_id);
  perform public.set_guided_program_status(published_id,'published');
  draft_id:=public.save_guided_program(payload,published_id);

  perform set_config('request.jwt.claim.sub','',true);
  perform set_config('request.jwt.claims','{}',true);
  set local role anon;
  select content into strict result from public.get_published_guided_programs(
    p_query=>'GLUTEO '||marker,p_category_id=>category_id
  );
  if result #>> '{phases,0,sessions,0,template_id}' is distinct from workout_id::text
      or result #>> '{phases,0,sessions,0,name}' is distinct from 'Sesión publicada'
      or result ? 'private_marker'
      or (select id from public.get_published_guided_programs(p_id=>published_id)) is distinct from published_id
      or exists(select 1 from public.get_published_guided_programs(p_id=>draft_id))
      or exists(select 1 from public.get_published_guided_programs(p_id=>original_id))
      or not exists(select 1 from public.get_published_guided_program_categories() where id=category_id) then
    raise exception 'El catálogo de invitado no respeta la revisión vigente ni su proyección.';
  end if;
end $$;
rollback;
