begin;

create or replace function push_private.prepare_notice_job(p_id uuid,p_claim uuid,p_generation bigint,p_binding uuid) returns jsonb
language plpgsql stable security definer set search_path='' as $$
declare q push_private.notice_jobs;p push_private.preferences;
begin
 select j.* into q from push_private.notice_jobs j join push_private.installations d on d.id=j.installation_id
 where j.id=p_id and j.claim_id=p_claim and j.lease_generation=p_generation and j.lease_until>statement_timestamp()
  and d.binding_id=p_binding and d.owner_id=j.owner_id and d.active;
 if not found or not exists(select 1 from push_private.settings where singleton and enabled) then return null;end if;
 if push_private.next_allowed(q.owner_id,statement_timestamp())>statement_timestamp() then return jsonb_build_object('kind','defer');end if;
 if q.kind in ('coachMessage','coachVideo') then
  if not exists(select 1 from push_private.coach_job_events j where j.job_id=q.id and j.generation>q.delivered_generation and j.generation<=p_generation
    and push_private.coach_event_pending(j.event_id,q.owner_id)) then return null;end if;
 elsif not exists(select 1 from push_private.installations where id=q.installation_id and owner_id=q.owner_id and personal_enabled) then return null;
 elsif q.kind='reminder' then
  select * into p from push_private.preferences where owner_id=q.owner_id;
  if not found or p.reminder_mode='off' or p.revision<>q.reminder_revision or q.expires_at<=statement_timestamp()
   or not push_private.has_training(q.owner_id,q.reminder_date) then return null;end if;
 else
  if not exists(select 1 from push_private.job_notices j join trainer_private.student_notices n on n.id=j.notice_id
   join public.trainer_client_relations r on r.id=n.relation_id join public.trainer_access a on a.trainer_id=r.trainer_id
   where j.job_id=q.id and j.generation>q.delivered_generation and j.generation<=p_generation and n.owner_id=q.owner_id
    and (n.kind<>'assignment' or exists(select 1 from public.scheduled_workouts s where s.id=n.source_id and s.user_id=n.owner_id and s.status<>'cancelled'))
    and n.read_at is null and n.created_at>statement_timestamp()-interval '24 hours' and r.client_id=q.owner_id and r.ended_at is null
    and a.enabled and (a.valid_until is null or a.valid_until>statement_timestamp())) then return null;end if;
 end if;
 return jsonb_build_object(
   'kind', q.kind,
   'previous_day', q.kind = 'reminder' and p.reminder_mode = 'previousDay'
 ) || case when q.kind in ('coachMessage', 'coachVideo') then '{}'::jsonb
   else jsonb_build_object('unread_count', (
     -- La bandeja v2 cuenta grupos, incluidos los avisos de citas.
     select count(distinct n.group_id)
     from trainer_private.student_notices n
     where n.owner_id = q.owner_id and n.read_at is null
   ))
 end;
end $$;

create function trainer_private.read_student_conversation_messages(
  p_expected_owner uuid, p_relation_id uuid, p_message_ids uuid[]
) returns boolean language plpgsql security definer set search_path = '' as $$
begin
  perform trainer_private.require_student_notice_owner(p_expected_owner);
  if coalesce(cardinality(p_message_ids), 0) not between 1 and 50 then
    raise invalid_parameter_value;
  end if;
  update trainer_private.student_notices n
  set read_at = clock_timestamp()
  where n.owner_id = auth.uid()
    and n.relation_id = p_relation_id
    and n.kind = 'message'
    and n.source_id = any(p_message_ids)
    and n.read_at is null;
  return found;
end $$;

create function public.read_my_trainer_conversation_messages(
  p_expected_owner uuid, p_relation_id uuid, p_message_ids uuid[]
) returns boolean language sql security invoker set search_path = '' as $$
  select trainer_private.read_student_conversation_messages(
    p_expected_owner, p_relation_id, p_message_ids
  )
$$;

revoke all on function trainer_private.read_student_conversation_messages(uuid, uuid, uuid[]),
  public.read_my_trainer_conversation_messages(uuid, uuid, uuid[]) from public, anon, authenticated;
grant execute on function trainer_private.read_student_conversation_messages(uuid, uuid, uuid[]),
  public.read_my_trainer_conversation_messages(uuid, uuid, uuid[]) to authenticated;

commit;
