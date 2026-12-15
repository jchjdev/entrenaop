-- La lectura de un resultado conserva una sola revisión por pauta.
create table trainer_private.assignment_result_reads (
  assignment_id uuid primary key references public.trainer_assignments(scheduled_id) on delete cascade,
  result_revision bigint not null check (result_revision >= 0)
);
alter table trainer_private.assignment_result_reads enable row level security;
revoke all on trainer_private.assignment_result_reads from public, anon, authenticated;

create function trainer_private.read_assignment_result(p_expected_owner uuid, p_id uuid, p_seen_revision bigint)
returns void language plpgsql security definer set search_path = '' as $$
declare current_revision bigint;
begin
  perform trainer_private.program_work_identity(p_expected_owner);
  select a.result_revision into current_revision
  from public.trainer_assignments a
  join public.scheduled_workouts s on s.id = a.scheduled_id
  join public.workout_executions e on e.id = s.execution_id
  where a.scheduled_id = p_id and a.trainer_id = auth.uid()
    and e.status in ('completed', 'abandoned');
  if not found then raise insufficient_privilege; end if;
  if p_seen_revision is null or p_seen_revision < 0 or p_seen_revision > current_revision then
    raise invalid_parameter_value;
  end if;
  insert into trainer_private.assignment_result_reads as seen (assignment_id, result_revision)
  values (p_id, p_seen_revision)
  on conflict (assignment_id) do update set result_revision = excluded.result_revision
  where seen.result_revision < excluded.result_revision;
end $$;

create function trainer_private.list_review_queue(p_before_at timestamptz, p_before_id uuid, p_unread_only boolean)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  if not trainer_private.has_trainer_mfa() then raise insufficient_privilege; end if;
  if (p_before_at is null) <> (p_before_id is null) then raise invalid_parameter_value; end if;
  return (select coalesce(jsonb_agg(to_jsonb(x) order by result_changed_at desc, id desc), '[]'::jsonb) from (
    select s.id, a.client_id, c.display_name as client_name, s.template_name, s.template_id,
      s.template_version, s.scheduled_date, s.status, s.execution_id, a.note, a.created_at,
      a.planning_revision, a.result_revision, a.result_changed_at, e.completed_at, e.final_rpe
    from public.trainer_assignments a
    join public.scheduled_workouts s on s.id = a.scheduled_id
    join public.workout_executions e on e.id = s.execution_id
    join public.trainer_clients c on c.trainer_id = a.trainer_id and c.client_id = a.client_id
    left join trainer_private.assignment_reviews r on r.assignment_id = a.scheduled_id
    where a.trainer_id = auth.uid() and e.status in ('completed', 'abandoned')
      and r.result_revision is distinct from a.result_revision
      and (not p_unread_only or not exists (
        select 1 from trainer_private.assignment_result_reads seen
        where seen.assignment_id = a.scheduled_id and seen.result_revision = a.result_revision
      ))
      and (p_before_at is null or (a.result_changed_at, a.scheduled_id) < (p_before_at, p_before_id))
    order by a.result_changed_at desc, a.scheduled_id desc limit 100
  ) x);
end $$;

create or replace function trainer_private.list_review_queue(p_before_at timestamptz default null, p_before_id uuid default null)
returns jsonb language sql stable security definer set search_path = '' as $$
  select trainer_private.list_review_queue(p_before_at, p_before_id, false)
$$;

create function trainer_private.technique_inbox(p_expected_owner uuid, p_before_at timestamptz, p_before_id uuid, p_unread_only boolean)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  perform trainer_private.program_work_identity(p_expected_owner);
  if (p_before_at is null) <> (p_before_id is null) then raise invalid_parameter_value; end if;
  return (select coalesce(jsonb_agg(to_jsonb(x) order by created_at desc, id desc), '[]'::jsonb) from (
    select a.id, a.created_at, a.assignment_id, t.client_id, c.display_name as client_name, s.template_name
    from public.exercise_video_assets a
    join public.trainer_assignments t on t.scheduled_id = a.assignment_id and t.trainer_id = a.trainer_id
    join public.scheduled_workouts s on s.id = t.scheduled_id
    join public.trainer_clients c on c.trainer_id = t.trainer_id and c.client_id = t.client_id
    where a.trainer_id = auth.uid() and a.scope = 'client_technique' and a.shared and a.status = 'ready'
      and trainer_private.can_feedback_video(a.id)
      and not exists (select 1 from trainer_private.video_feedback f where f.asset_id = a.id)
      and (not p_unread_only or not exists (
        select 1 from push_private.coach_video_reads seen
        where seen.owner_id = a.trainer_id and seen.asset_id = a.id
      ))
      and (p_before_at is null or (a.created_at, a.id) < (p_before_at, p_before_id))
    order by a.created_at desc, a.id desc limit 50
  ) x);
end $$;

create or replace function trainer_private.technique_inbox(p_expected_owner uuid, p_before_at timestamptz default null, p_before_id uuid default null)
returns jsonb language sql stable security definer set search_path = '' as $$
  select trainer_private.technique_inbox(p_expected_owner, p_before_at, p_before_id, false)
$$;

create function trainer_private.follow_up_alerts(p_expected_owner uuid)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  perform trainer_private.program_work_identity(p_expected_owner);
  return jsonb_build_object(
    'reviews', trainer_private.list_review_queue(null, null, true),
    'videos', trainer_private.technique_inbox(p_expected_owner, null, null, true)
  );
end $$;

create function public.get_trainer_follow_up_alerts(p_expected_owner uuid)
returns jsonb language sql stable security invoker set search_path = '' as $$
  select trainer_private.follow_up_alerts(p_expected_owner)
$$;

create function public.read_trainer_assignment_result(p_expected_owner uuid, p_id uuid, p_seen_revision bigint)
returns void language sql security invoker set search_path = '' as $$
  select trainer_private.read_assignment_result(p_expected_owner, p_id, p_seen_revision)
$$;

revoke all on function trainer_private.list_review_queue(timestamptz, uuid, boolean),
  trainer_private.technique_inbox(uuid, timestamptz, uuid, boolean),
  trainer_private.follow_up_alerts(uuid), trainer_private.read_assignment_result(uuid, uuid, bigint),
  public.get_trainer_follow_up_alerts(uuid), public.read_trainer_assignment_result(uuid, uuid, bigint)
  from public, anon, authenticated;
grant execute on function trainer_private.follow_up_alerts(uuid), trainer_private.read_assignment_result(uuid, uuid, bigint),
  public.get_trainer_follow_up_alerts(uuid), public.read_trainer_assignment_result(uuid, uuid, bigint)
  to authenticated;
