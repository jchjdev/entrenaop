begin;
set local statement_timeout = '45s';

do $$
declare
  pupil uuid := gen_random_uuid();
  other uuid := gen_random_uuid();
  coach_a uuid := gen_random_uuid();
  coach_b uuid := gen_random_uuid();
  rel_a uuid := gen_random_uuid();
  rel_b uuid := gen_random_uuid();
  rel_other uuid := gen_random_uuid();
  badge jsonb;
  notice_group uuid;
begin
  insert into auth.users(id, email)
    select id, id || '@conversation-badge.invalid'
    from unnest(array[pupil, other, coach_a, coach_b]) as id;
  insert into public.trainer_client_relations(id, trainer_id, client_id)
    values (rel_a, coach_a, pupil), (rel_b, coach_b, pupil), (rel_other, coach_a, other);

  insert into trainer_private.messages(id, relation_id, sender_id, body)
    values (gen_random_uuid(), rel_a, coach_a, 'Primero'),
      (gen_random_uuid(), rel_a, coach_a, 'Segundo'),
      (gen_random_uuid(), rel_b, coach_b, 'Tercero'),
      (gen_random_uuid(), rel_a, pupil, 'Respuesta propia'),
      (gen_random_uuid(), rel_other, coach_a, 'Mensaje de otra cuenta');
  select id into strict notice_group from trainer_private.notice_groups
    where owner_id = pupil and relation_id = rel_a and kind = 'message';
  insert into trainer_private.student_notices(owner_id, relation_id, kind, source_id)
    values (pupil, rel_a, 'form', gen_random_uuid());

  perform set_config('request.jwt.claim.sub', pupil::text, true);
  perform set_config('request.jwt.claims', jsonb_build_object('sub', pupil, 'role', 'authenticated')::text, true);
  set local role authenticated;

  badge := public.get_my_trainer_notice_groups_v2(pupil, now() - interval '1 day',
    gen_random_uuid(), 'assessment')->'resources'->'unread_messages_by_conversation';
  if badge is distinct from jsonb_build_object(rel_a::text, 2, rel_b::text, 1) then
    raise exception 'El contador filtra, pagina o mezcla avisos de otra conversación: %', badge;
  end if;
  perform public.ack_my_trainer_notice_group(pupil, notice_group, 1);
  badge := public.get_my_trainer_notice_groups(pupil)->'resources'->'unread_messages_by_conversation';
  if badge is distinct from jsonb_build_object(rel_a::text, 1, rel_b::text, 1) then
    raise exception 'La lectura de una generación consume avisos de otra.';
  end if;
  perform public.ack_my_trainer_notice_group(pupil, notice_group, 2);
  if public.get_my_trainer_notices(pupil)->'resources'->'unread_messages_by_conversation'
     is distinct from jsonb_build_object(rel_b::text, 1) then
    raise exception 'La conversación leída conserva un contador o afecta a otra conversación.';
  end if;
  begin
    perform public.get_my_trainer_notice_groups_v2(other);
    raise exception 'Una cuenta pudo consultar el contador de otra.';
  exception when insufficient_privilege then null;
  end;
  reset role;
end
$$;

select 'student_conversation_unread_badges: OK' as result;
rollback;
