begin;

-- Conserva el hash de las recetas de un solo deporte. Solo las híbridas
-- anotan el catálogo de fuerza a la vez que mantienen sus tramos de carrera.
create or replace function device_private.strength_snapshot(p_recipe jsonb) returns jsonb
language plpgsql security definer set search_path='' as $$
declare b jsonb; i jsonb; ex public.exercises; blocks jsonb:='[]'; items jsonb;
 author uuid; code text; has_running boolean; has_strength boolean;
begin
 select bool_or(x->>'format'='running'),
   bool_or(x->>'format' not in ('running','warm_up','cool_down'))
 into has_running,has_strength from jsonb_array_elements(p_recipe->'blocks') x;
 if has_running and not has_strength then return p_recipe; end if;
 if p_recipe->>'source'<>'coach' then raise exception 'unsupported_prescription' using errcode='22023'; end if;
 select owner_user_id into author from public.workout_templates
  where id=(p_recipe->>'template_id')::uuid and origin='coach';
 for b in select value from jsonb_array_elements(p_recipe->'blocks') loop
  if has_running and b->>'format' in ('running','warm_up','cool_down') then
   blocks:=blocks||jsonb_build_array(b);
   continue;
  end if;
  if not has_running and b->>'format'<>'straight_sets' then
   raise exception 'unsupported_prescription' using errcode='22023';
  end if;
  items:='[]';
  for i in select value from jsonb_array_elements(b->'items') loop
   select * into ex from public.exercises where id=(i->>'exercise_id')::uuid
    and (is_public or (origin='coach' and created_by=author));
   if not found then raise exception 'unsupported_prescription' using errcode='22023'; end if;
   code:=case when ex.is_public and ex.training_profile_version=1
     and ex.training_profile_code in ('bench_press_barbell','push_up_standard','pull_up_pronated')
     then ex.training_profile_code else null end;
   items:=items||jsonb_build_array(i||jsonb_build_object('exercise_code',code,'exercise_name',ex.name));
  end loop;
  blocks:=blocks||jsonb_build_array(b||jsonb_build_object('items',items));
 end loop;
 return p_recipe||jsonb_build_object('sport',case when has_running then 'hybrid' else 'strength' end,'blocks',blocks);
end $$;

-- Los resultados multideporte requieren índices de sesión y vuelta del FIT.
-- Nunca se puede vincular el resultado parcial de un deporte al híbrido.
do $$
declare definition text; anchor text;
begin
 definition:=pg_get_functiondef('device_private.activity_source(uuid,uuid,uuid)'::regprocedure);
 anchor:='recipe:=device_private.strength_snapshot(recipe);';
 if strpos(definition,anchor)=0 then raise exception 'Revisar la fuente de resultados de reloj'; end if;
 execute replace(definition,anchor,anchor||
  ' if recipe->>''sport''=''hybrid'' then raise exception ''unsupported_activity'' using errcode=''22023''; end if;');

 definition:=pg_get_functiondef('device_private.garmin_activity_received_v1(text,uuid,uuid,jsonb)'::regprocedure);
 anchor:='and device_private.device_training_template(sw.template_id)';
 if strpos(definition,anchor)=0 then raise exception 'Revisar el catálogo de resultados Garmin'; end if;
 execute replace(definition,anchor,anchor||$filter$
    and not (exists(select 1 from public.workout_blocks b where b.template_id=sw.template_id and b.format='running')
      and exists(select 1 from public.workout_blocks b where b.template_id=sw.template_id and b.format not in ('running','warm_up','cool_down')))
 $filter$);
end $$;

-- WorkoutKit sigue admitiendo solo carrera. Se comprueba antes de reservar
-- una entrega y al formar el listado de sesiones Apple.
do $$
declare definition text; list_anchor text; preview_anchor text;
begin
 definition:=pg_get_functiondef('device_private.apple_training_command(uuid,text,jsonb)'::regprocedure);
 list_anchor:='and exists(select 1 from public.workout_blocks where template_id=scheduled_workouts.template_id and format=''running'')';
 preview_anchor:='if not exists(select 1 from public.workout_blocks where template_id=s.template_id and format=''running'') then';
 if strpos(definition,list_anchor)=0 or strpos(definition,preview_anchor)=0 then
  raise exception 'Revisar el filtro de carrera de WorkoutKit';
 end if;
 definition:=replace(definition,list_anchor,list_anchor||
  ' and not exists(select 1 from public.workout_blocks where template_id=scheduled_workouts.template_id and format not in (''running'',''warm_up'',''cool_down''))');
 definition:=replace(definition,preview_anchor,
  'if coalesce(src->''snapshot''->>''sport'',''running'')<>''running'' or not exists(select 1 from public.workout_blocks where template_id=s.template_id and format=''running'') then');
 execute definition;
end $$;

commit;
