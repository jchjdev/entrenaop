-- La ficha reutiliza el acuse que ya retira el aviso de la bandeja profesional.
create or replace function trainer_private.list_technique_videos(p_assignment_id uuid)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
begin
  if not exists (
    select 1 from public.trainer_assignments t
    where t.scheduled_id = p_assignment_id
      and (t.client_id = auth.uid()
        or (t.trainer_id = auth.uid() and trainer_private.has_trainer_mfa()))
  ) then raise insufficient_privilege; end if;

  return (
    select coalesce(jsonb_agg(
      to_jsonb(a) - 'creation_claim' || jsonb_build_object(
        'can_feedback', trainer_private.can_feedback_video(a.id),
        'seen_by_coach', case
          when a.trainer_id = auth.uid() and trainer_private.has_trainer_mfa()
          then exists (
            select 1 from push_private.coach_video_reads as seen
            where seen.asset_id = a.id and seen.owner_id = auth.uid()
          )
        end,
        'feedback_limit', coalesce((
          select feedback_limit from trainer_private.video_limits
          where trainer_id = a.trainer_id and scope = 'client_technique'
        ), 100),
        'feedback_count', (
          select count(*) from trainer_private.video_feedback where asset_id = a.id
        ),
        'feedback', (
          select coalesce(jsonb_agg(to_jsonb(f) order by created_at, id), '[]')
          from trainer_private.video_feedback f where f.asset_id = a.id
        )
      ) order by a.created_at, a.id
    ), '[]')
    from public.exercise_video_assets a
    where a.assignment_id = p_assignment_id and a.scope = 'client_technique'
      and trainer_private.can_read_video(a.id)
  );
end
$$;
