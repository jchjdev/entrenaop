begin;

create function trainer_private.group_snapshot_v3(
  p_expected_owner uuid, p_before_at timestamptz, p_before_id uuid,
  p_kind text, p_unread_only boolean
) returns jsonb
language plpgsql stable security definer set search_path='' as $$
declare resources jsonb; result jsonb;
begin
  perform trainer_private.require_student_notice_owner(p_expected_owner);
  if (p_before_at is null)<>(p_before_id is null)
     or (p_kind is not null and p_kind not in ('message','assignment','form','assessment','techniqueFeedback','appointment'))
  then raise invalid_parameter_value; end if;

  resources := trainer_private.student_notice_snapshot(p_expected_owner)->'resources';
  resources := resources || jsonb_build_object('has_appointments', exists(
    select 1 from trainer_private.appointments c
    join public.trainer_client_relations r on r.id=c.relation_id
    where r.client_id=p_expected_owner
  ));

  with pending as (
    select kind, count(distinct group_id) as total
    from trainer_private.student_notices
    where owner_id=p_expected_owner and read_at is null
    group by kind
  ), page as (
    select g.id,g.kind,g.generation as group_generation,g.last_at as created_at,n.source_revision,
      (select coalesce(nullif(btrim(p.full_name),''),'Tu preparador')
       from public.trainer_client_relations r join public.profiles p on p.id=r.trainer_id
       where r.id=g.relation_id) as trainer_name,
      (select count(*) from trainer_private.student_notices m where m.group_id=g.id) as event_count,
      (select count(*) from trainer_private.student_notices m where m.group_id=g.id and m.read_at is null) as new_count,
      case when not exists(select 1 from trainer_private.student_notices m where m.group_id=g.id and m.read_at is null)
        then (select max(read_at) from trainer_private.student_notices m where m.group_id=g.id)
      end as read_at
    from trainer_private.notice_groups g
    join trainer_private.student_notices n on n.group_id=g.id and n.group_generation=g.generation
    where g.owner_id=p_expected_owner and (p_kind is null or g.kind=p_kind)
      and (p_before_at is null or (g.last_at,g.id)<(p_before_at,p_before_id))
      and (not coalesce(p_unread_only,false) or exists(
        select 1 from trainer_private.student_notices m where m.group_id=g.id and m.read_at is null
      ))
    order by g.last_at desc,g.id desc limit 51
  ), visible as (
    select * from page order by created_at desc,id desc limit 50
  )
  select jsonb_build_object(
    'items', coalesce((select jsonb_agg(to_jsonb(v) order by created_at desc,id desc) from visible v),'[]'),
    'has_more', (select count(*)>50 from page),
    'resources', resources,
    'unread_count', (select coalesce(sum(total),0) from pending),
    'unread_by_kind', (select coalesce(jsonb_object_agg(kind,total),'{}') from pending)
  ) into result;
  return result;
end $$;

-- Las apps anteriores conservan el historial y el cursor del mismo contrato.
create or replace function trainer_private.group_snapshot_v2(
  p_expected_owner uuid, p_before_at timestamptz default null,
  p_before_id uuid default null, p_kind text default null
) returns jsonb
language sql stable security invoker set search_path='' as $$
  select trainer_private.group_snapshot_v3(p_expected_owner,p_before_at,p_before_id,p_kind,false)
$$;

create function public.get_my_trainer_notice_groups_v3(
  p_expected_owner uuid, p_before_at timestamptz default null,
  p_before_id uuid default null, p_kind text default null, p_unread_only boolean default false
) returns jsonb
language sql stable security invoker set search_path='' as $$
  select trainer_private.group_snapshot_v3(p_expected_owner,p_before_at,p_before_id,p_kind,p_unread_only)
$$;

revoke all on function trainer_private.group_snapshot_v3(uuid,timestamptz,uuid,text,boolean) from public,anon,authenticated;
revoke all on function public.get_my_trainer_notice_groups_v3(uuid,timestamptz,uuid,text,boolean) from public,anon,authenticated;
grant execute on function trainer_private.group_snapshot_v3(uuid,timestamptz,uuid,text,boolean) to authenticated;
grant execute on function public.get_my_trainer_notice_groups_v3(uuid,timestamptz,uuid,text,boolean) to authenticated;

-- Las revisiones repetidas de una misma sesión siguen identificando un solo destino.
do $migration$
declare
  definition text;
  old_condition constant text := $old$or q.kind='assignment' and (count(*)=1$old$;
  new_condition constant text := $new$or q.kind='other' and count(distinct (n.kind,n.source_id))=1
     or q.kind='assignment' and (count(distinct n.source_id)=1$new$;
  unread_guard constant text := 'and n.read_at is null and n.created_at>statement_timestamp()-interval ''24 hours''';
begin
  definition := pg_get_functiondef('push_private.prepare_notice_job(uuid,uuid,bigint,uuid)'::regprocedure);
  if strpos(definition,old_condition)=0 or strpos(definition,unread_guard)=0 then
    raise exception 'Revisar el contrato de referencias de avisos antes de actualizar la entrega';
  end if;
  execute replace(replace(definition,old_condition,new_condition),unread_guard,
    $appointments$and (n.kind<>'appointment' or (
      trainer_private.appointment_notice_pushable(n.id) and exists(
        select 1 from push_private.installations d
        where d.id=q.installation_id and d.appointment_binding=d.binding_id
      )
    ))
    $appointments$ || unread_guard);
end $migration$;

commit;
