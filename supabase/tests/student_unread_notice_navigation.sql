begin;
set local statement_timeout='45s';
do $$
declare
  coach uuid := gen_random_uuid();
  pupil uuid := gen_random_uuid();
  other uuid := gen_random_uuid();
  relation uuid := gen_random_uuid();
  appointment uuid := gen_random_uuid();
  snapshot jsonb;
  pending jsonb;
begin
  insert into auth.users(id,email) values
    (coach,coach||'@unread-navigation.invalid'),
    (pupil,pupil||'@unread-navigation.invalid'),
    (other,other||'@unread-navigation.invalid');
  insert into public.trainer_access(trainer_id,enabled,client_limit,last_reason)
    values(coach,true,5,'Fixture de pendientes');
  insert into public.trainer_client_relations(id,trainer_id,client_id)
    values(relation,coach,pupil);
  insert into trainer_private.student_notices(owner_id,relation_id,kind,source_id,source_revision,created_at)
    values(pupil,relation,'appointment',appointment,2,now()-interval '2 days'),
          (pupil,relation,'appointment',appointment,4,now()-interval '1 day');
  insert into trainer_private.student_notices(owner_id,relation_id,kind,source_id,created_at,read_at)
    select pupil,relation,'form',gen_random_uuid(),now(),now()
    from generate_series(1,51);

  perform set_config('request.jwt.claim.sub',pupil::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',pupil,'role','authenticated','aal','aal1')::text,true);
  set local role authenticated;
  snapshot := public.get_my_trainer_notice_groups_v3(pupil,p_kind=>'form');
  if jsonb_array_length(snapshot->'items')<>50 or snapshot->'has_more'<>'true'::jsonb
     or snapshot->'unread_by_kind' is distinct from '{"appointment":1}'::jsonb
     or snapshot->>'unread_count' is distinct from '1' then
    raise exception 'El filtro o la paginación alteran los contadores de categorías';
  end if;
  snapshot := public.get_my_trainer_notice_groups_v3(pupil,p_unread_only=>true);
  pending := snapshot->'items'->0;
  if jsonb_array_length(snapshot->'items')<>1 or snapshot->'has_more'<>'false'::jsonb
     or pending->>'kind' is distinct from 'appointment'
     or pending->>'new_count' is distinct from '2' then
    raise exception 'El aviso antiguo debe aparecer en la primera página de pendientes';
  end if;
  begin
    perform public.get_my_trainer_notice_groups_v3(other,p_unread_only=>true);
    raise exception 'Acepta consultar una identidad ajena';
  exception when insufficient_privilege then null;
  end;
  perform public.ack_my_trainer_notice_group(pupil,(pending->>'id')::uuid,(pending->>'group_generation')::bigint);
  snapshot := public.get_my_trainer_notice_groups_v3(pupil,p_unread_only=>true);
  if snapshot->'items'<>'[]'::jsonb or snapshot->>'unread_count'<>'0'
     or snapshot->'unread_by_kind'<>'{}'::jsonb then
    raise exception 'La lectura debe retirar el aviso y sus contadores';
  end if;
  snapshot := public.get_my_trainer_notice_groups_v2(pupil,p_kind=>'appointment');
  if jsonb_array_length(snapshot->'items')<>1 or snapshot->'items'->0->>'read_at' is null then
    raise exception 'El aviso leído sigue disponible en el historial compatible';
  end if;
  reset role;
  if has_function_privilege('anon','public.get_my_trainer_notice_groups_v3(uuid,timestamptz,uuid,text,boolean)','execute') then
    raise exception 'La bandeja de pendientes es accesible sin cuenta';
  end if;
end $$;
select 'student_unread_notice_navigation: OK' as result;
rollback;
