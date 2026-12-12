begin;

create or replace function push_private.prepare_notice_job(p_id uuid,p_claim uuid,p_generation bigint,p_binding uuid) returns jsonb
language plpgsql stable security definer set search_path='' as $$
declare
 q push_private.notice_jobs;
 p push_private.preferences;
 notice_ref uuid;
 pending_count bigint;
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
  -- Solo se elige un destino cuando todo el lote identifica el mismo recurso.
  select count(*), case
   when q.kind='message' and count(distinct n.relation_id)=1
     or q.kind='assignment' and (count(*)=1
       or (count(a.program_delivery_id)=count(*) and count(distinct a.program_delivery_id)=1))
   then (array_agg(n.id order by j.generation desc))[1]
  end into pending_count,notice_ref
  from push_private.job_notices j join trainer_private.student_notices n on n.id=j.notice_id
   left join public.trainer_assignments a on n.kind='assignment'
    and a.scheduled_id=n.source_id and a.client_id=n.owner_id and a.relation_id=n.relation_id
   join public.trainer_client_relations r on r.id=n.relation_id join public.trainer_access access on access.trainer_id=r.trainer_id
   where j.job_id=q.id and j.generation>q.delivered_generation and j.generation<=p_generation and n.owner_id=q.owner_id
    and (n.kind<>'assignment' or exists(select 1 from public.scheduled_workouts s where s.id=n.source_id and s.user_id=n.owner_id and s.status<>'cancelled'))
    and n.read_at is null and n.created_at>statement_timestamp()-interval '24 hours' and r.client_id=q.owner_id and r.ended_at is null
    and access.enabled and (access.valid_until is null or access.valid_until>statement_timestamp());
  if pending_count=0 then return null;end if;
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
 end || case when notice_ref is null then '{}'::jsonb
   else jsonb_build_object('notice_ref', notice_ref) end;
end $$;

do $migration$
declare
 definition text;
 anchor constant text := $old$jsonb_build_object('kind','workout','target_id',s.id,'scheduled_date',s.scheduled_date)$old$;
begin
 definition := pg_get_functiondef('trainer_private.student_notice_target(uuid)'::regprocedure);
 if strpos(definition,anchor)=0 then raise exception 'Revisar el acceso a la sesión antes de enlazar el programa';end if;
 execute replace(definition,anchor,$new$jsonb_build_object(
   'kind','workout','target_id',s.id,'scheduled_date',s.scheduled_date,
   'program_delivery_id', case when t.program_delivery_id is not null and exists (
     select 1 from trainer_private.student_program_schedules p
     where p.delivery_id=t.program_delivery_id and p.id=s.id
   ) then t.program_delivery_id end
  )$new$);
end
$migration$;

commit;
