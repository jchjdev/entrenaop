begin;

-- Los dos creadores conservan sus validaciones y permisos de catálogo. Los
-- escritores privados también pueden añadir bloques a la misma receta nueva.
do $migration$
declare
  mode text;
  signature text;
  source text;
  writer text;
  order_anchor text;
  order_value text;
  template_start constant text := 'insert into public.workout_templates (';
  template_end constant text := 'returning id into v_template_id;';
begin
  foreach mode in array array['running', 'strength'] loop
    signature := format('public.create_personal_%s_workout_template', mode);
    writer := format('workout_private.write_%s_workout_blocks', mode);
    source := pg_get_functiondef((signature || '(jsonb)')::regprocedure);
    order_anchor := case mode when 'running' then 'v_template_id, 0,'
      else 'block_order integer := 0;' end;
    order_value := case mode when 'running' then 'v_template_id, p_block_order,'
      else 'block_order integer := p_block_order;' end;
    if strpos(source, signature || '(p_payload jsonb)') = 0
       or strpos(source, template_start) = 0 or strpos(source, template_end) = 0
       or strpos(source, order_anchor) = 0 then
      raise exception 'Revisar el escritor de bloques de %', mode;
    end if;
    source := replace(source, signature || '(p_payload jsonb)',
      writer || '(p_payload jsonb, p_template_id uuid, p_block_order integer)');
    source := replace(source, template_start, 'if p_template_id is null then ' || template_start);
    source := replace(source, template_end,
      template_end || ' else v_template_id := p_template_id; end if;');
    execute replace(source, order_anchor, order_value);
    execute 'revoke all on function ' || writer || '(jsonb, uuid, integer) from public, anon, authenticated, service_role';
    execute 'create or replace function ' || signature || '(p_payload jsonb) returns uuid '
      || 'language sql security definer set search_path = '''' as '
      || quote_literal('select ' || writer || '(p_payload, null, 0)');
  end loop;
end;
$migration$;

create function workout_private.create_hybrid_workout_template(p_payload jsonb)
returns uuid language plpgsql security definer set search_path = '' as $$
declare
  result uuid;
  block jsonb;
  single_block_payload jsonb;
  position integer := 0;
  exercise_count integer := 0;
begin
  if jsonb_array_length(p_payload->'blocks') not between 2 and 40
     or coalesce((p_payload->>'is_private_warmup')::boolean, false) then
    raise invalid_parameter_value;
  end if;
  for block in select value from jsonb_array_elements(p_payload->'blocks') loop
    exercise_count := exercise_count + jsonb_array_length(block->'exercises');
    if exercise_count > 40 then raise invalid_parameter_value; end if;
    single_block_payload := jsonb_set(p_payload, '{blocks}', jsonb_build_array(block));
    if block->>'format' = 'running' then
      result := workout_private.write_running_workout_blocks(single_block_payload, result, position);
    else
      result := workout_private.write_strength_workout_blocks(single_block_payload, result, position);
    end if;
    position := position + 1;
  end loop;
  return result;
end;
$$;
revoke all on function workout_private.create_hybrid_workout_template(jsonb)
from public, anon, authenticated, service_role;

do $migration$
declare
  source text;
  route constant text := $route$if p_payload->'blocks'->0->>'format' = 'running' then$route$;
  snapshot_start constant text := $start$editor:=p_state->'editor';$start$;
  section_validation constant text := $code$
 if editor ? 'hybridSections' then
  if editor->'running' is distinct from 'false'::jsonb
    or jsonb_typeof(editor->'hybridSections') is distinct from 'array'
    or jsonb_array_length(editor->'hybridSections')>40 then raise invalid_parameter_value; end if;
  for section in select value from jsonb_array_elements(editor->'hybridSections') loop
   if jsonb_typeof(section) is distinct from 'object' or section ? 'hybridSections'
    or section ? 'warmupTemplateId' then raise invalid_parameter_value;end if;
   perform trainer_private.validate_session_work_state(jsonb_set(p_state, '{editor}', section));
  end loop;
  editor:=editor-'hybridSections';
 end if;
$code$;
begin
  source := pg_get_functiondef('public.create_personal_workout_template(jsonb)'::regprocedure);
  if strpos(source, route) = 0 then raise exception 'Revisar el guardado común de sesiones'; end if;
  execute replace(source, route, $replacement$
if jsonb_typeof(p_payload->'blocks') = 'array' and
    exists (select 1 from jsonb_array_elements(p_payload->'blocks') b where b->>'format' = 'running') and
    exists (select 1 from jsonb_array_elements(p_payload->'blocks') b where b->>'format' is distinct from 'running') then
    result := workout_private.create_hybrid_workout_template(p_payload);
  elsif p_payload->'blocks'->0->>'format' = 'running' then$replacement$);

  source := pg_get_functiondef('trainer_private.validate_session_work_state(jsonb)'::regprocedure);
  if strpos(source, snapshot_start) = 0 or strpos(source, 'editor jsonb;') = 0 then
    raise exception 'Revisar la validación del borrador de sesión';
  end if;
  source := replace(source, 'editor jsonb;', 'editor jsonb; section jsonb;');
  execute replace(source, snapshot_start, snapshot_start || section_validation);
end;
$migration$;

-- Una versión antigua del editor no puede convertir un híbrido en una receta
-- monodeporte y perder parte de lo que ya tenía el deportista.
create function workout_private.guard_hybrid_revision()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if new.previous_version_id is not null and new.previous_version_id is distinct from old.previous_version_id
    and exists (select 1 from public.workout_blocks where template_id = new.previous_version_id and format = 'running')
    and exists (select 1 from public.workout_blocks where template_id = new.previous_version_id and format not in ('running', 'warm_up', 'cool_down'))
    and (not exists (select 1 from public.workout_blocks where template_id = new.id and format = 'running')
      or not exists (select 1 from public.workout_blocks where template_id = new.id and format not in ('running', 'warm_up', 'cool_down'))) then
    raise exception 'Actualiza el creador para editar un entrenamiento híbrido.' using errcode = '22023';
  end if;
  return new;
end;
$$;
revoke all on function workout_private.guard_hybrid_revision() from public, anon, authenticated, service_role;
create trigger guard_hybrid_revision before update of previous_version_id on public.workout_templates
for each row execute function workout_private.guard_hybrid_revision();

commit;
