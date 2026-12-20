begin;

-- La invitación directa pertenece al contacto autenticado y no revela su correo.
alter table public.trainer_invitations add column contact_id uuid
  references trainer_private.contact_threads(id) on delete set null;
create index trainer_invitation_contact on public.trainer_invitations(contact_id, created_at desc)
  where contact_id is not null;

create function trainer_private.invite_directory_contact(p_contact uuid) returns uuid
language plpgsql security definer set search_path='' as $$
declare t trainer_private.contact_threads; invitation_id uuid;
begin
  t:=trainer_private.contact_member(p_contact);
  if t.trainer_id<>auth.uid() then raise insufficient_privilege; end if;
  perform pg_advisory_xact_lock(hashtextextended('trainer-client:'||t.requester_id::text,0));
  perform trainer_private.require_authoring_access();
  select * into t from trainer_private.contact_threads where id=p_contact for update;
  if t.state<>'accepted' or t.relation_id is not null or
     (trainer_private.contact_json(t)->>'can_send')::boolean is not true then raise insufficient_privilege; end if;
  select i.id into invitation_id from public.trainer_invitations i
    where i.contact_id=t.id and i.accepted_at is null and i.revoked_at is null
      and i.expires_at>clock_timestamp() order by i.created_at desc limit 1;
  if found then return invitation_id; end if;
  -- No existe enlace portador: el hash aleatorio únicamente satisface el contrato histórico.
  insert into public.trainer_invitations(id,trainer_id,secret_hash,expires_at,contact_id)
    values(gen_random_uuid(),auth.uid(),extensions.gen_random_bytes(32),clock_timestamp()+interval '7 days',t.id)
    returning id into invitation_id;
  return invitation_id;
end $$;

-- Una sola implementación de aceptación para los dos modos de invitación.
create function trainer_private.accept_trainer_invitation_id(p_id uuid) returns uuid
language plpgsql security definer set search_path='' as $$
declare invite public.trainer_invitations; v public.trainer_access; relation uuid; used integer;
begin
  if auth.uid() is null or coalesce((auth.jwt()->>'is_anonymous')::boolean,false) then raise insufficient_privilege; end if;
  select * into invite from public.trainer_invitations where id=p_id;
  if not found then raise exception 'Invitación no disponible.' using errcode='22023'; end if;
  if invite.trainer_id=auth.uid() then raise exception 'No puedes ser tu propio preparador.' using errcode='22023'; end if;
  perform pg_advisory_xact_lock(hashtextextended('trainer-client:'||auth.uid()::text,0));
  select * into v from public.trainer_access where trainer_id=invite.trainer_id for update;
  select * into invite from public.trainer_invitations where id=p_id for update;
  if invite.accepted_at is null then
    if invite.contact_id is null then
      perform trainer_private.require_invitation_recipient(invite.id);
    elsif not directory_private.member() or not exists(
      select 1 from trainer_private.contact_threads t where t.id=invite.contact_id
      and t.requester_id=auth.uid() and t.trainer_id=invite.trainer_id
      and t.state='accepted' and t.relation_id is null
      and (trainer_private.contact_json(t)->>'can_send')::boolean is true
    ) then raise insufficient_privilege;
    end if;
  end if;
  if invite.accepted_at is not null then
    if invite.accepted_by=auth.uid() and exists(select 1 from public.trainer_client_relations
      where id=invite.relation_id and client_id=auth.uid() and ended_at is null) then return invite.relation_id; end if;
    raise exception 'Invitación no disponible.' using errcode='22023';
  end if;
  if v.trainer_id is null or not v.enabled or (v.valid_until is not null and v.valid_until<=clock_timestamp())
    or invite.revoked_at is not null or invite.expires_at<=clock_timestamp() then
    raise exception 'Invitación no disponible.' using errcode='22023'; end if;
  if exists(select 1 from public.trainer_client_relations where client_id=auth.uid() and trainer_id=invite.trainer_id and ended_at is null) then
    raise exception 'Ya estás vinculado a este preparador.' using errcode='23505'; end if;
  select count(*) into used from public.trainer_client_relations
    where trainer_id=invite.trainer_id and trainer_id<>client_id and ended_at is null;
  if used>=v.client_limit then raise exception 'El preparador ha completado su cupo.' using errcode='23514'; end if;
  update public.trainer_access set membership_version=membership_version+1 where trainer_id=invite.trainer_id;
  insert into public.trainer_client_relations(trainer_id,client_id)
    values(invite.trainer_id,auth.uid()) returning id into relation;
  update public.trainer_invitations set accepted_at=clock_timestamp(),accepted_by=auth.uid(),relation_id=relation
    where id=invite.id;
  return relation;
end $$;

create or replace function trainer_private.accept_trainer_invitation(p_secret text) returns uuid
language plpgsql security definer set search_path='' as $$
declare invitation_id uuid;
begin
  if p_secret is null or p_secret !~ '^[0-9a-f]{64}$' then raise invalid_parameter_value; end if;
  select id into invitation_id from public.trainer_invitations
    where secret_hash=extensions.digest(p_secret,'sha256') and contact_id is null;
  return trainer_private.accept_trainer_invitation_id(invitation_id);
end $$;

create function trainer_private.accept_directory_contact_invitation(p_contact uuid,p_invitation uuid) returns uuid
language plpgsql security definer set search_path='' as $$
declare t trainer_private.contact_threads;
begin
  t:=trainer_private.contact_member(p_contact);
  if t.requester_id<>auth.uid() or not exists(select 1 from public.trainer_invitations
    where id=p_invitation and contact_id=t.id and trainer_id=t.trainer_id) then raise insufficient_privilege; end if;
  return trainer_private.accept_trainer_invitation_id(p_invitation);
end $$;

create or replace function trainer_private.contact_json(t trainer_private.contact_threads) returns jsonb
language sql stable security definer set search_path='' as $$
 select jsonb_build_object('id',t.id,'profile_id',t.profile_id,'requester_id',t.requester_id,'relation_id',t.relation_id,
 'state',t.state,'is_trainer',t.trainer_id=auth.uid(),
 'name',case when auth.uid()=t.trainer_id then coalesce((select nullif(btrim(p.full_name),'') from public.profiles p
   where p.id=t.requester_id),'Contacto') else (select name from directory_private.profiles where id=t.profile_id) end,
 'can_send',t.state='accepted' and t.relation_id is null
   and exists(select 1 from public.trainer_access a where a.trainer_id=t.trainer_id and a.enabled
     and (a.valid_until is null or a.valid_until>statement_timestamp()))
   and exists(select 1 from directory_private.profiles p where p.id=t.profile_id and not p.suspended),
 'invitation_id',case when t.state='accepted' and t.relation_id is null then
   (select i.id from public.trainer_invitations i where i.contact_id=t.id and i.accepted_at is null
    and i.revoked_at is null and i.expires_at>statement_timestamp() order by i.created_at desc limit 1) end,
 'created_at',t.created_at,'updated_at',t.updated_at)
$$;

create function public.invite_directory_contact(p_contact uuid) returns uuid
language sql security invoker set search_path='' as $$select trainer_private.invite_directory_contact(p_contact)$$;
create function public.accept_directory_contact_invitation(p_contact uuid,p_invitation uuid) returns uuid
language sql security invoker set search_path='' as $$select trainer_private.accept_directory_contact_invitation(p_contact,p_invitation)$$;
revoke all on function trainer_private.accept_trainer_invitation_id(uuid),trainer_private.invite_directory_contact(uuid),
  trainer_private.accept_directory_contact_invitation(uuid,uuid),public.invite_directory_contact(uuid),
  public.accept_directory_contact_invitation(uuid,uuid) from public,anon,authenticated,service_role;
grant execute on function trainer_private.invite_directory_contact(uuid),trainer_private.accept_directory_contact_invitation(uuid,uuid),
  public.invite_directory_contact(uuid),public.accept_directory_contact_invitation(uuid,uuid) to authenticated;

-- Los primeros contactos utilizan el canal agrupado de notificaciones profesionales.
alter table push_private.coach_events alter column relation_id drop not null;
alter table push_private.coach_events add column contact_id uuid references trainer_private.contact_threads(id) on delete cascade;
alter table push_private.coach_events add constraint coach_event_context check(
  (relation_id is not null and contact_id is null) or
  (relation_id is null and contact_id is not null and kind='coachMessage'));
create index coach_events_contact on push_private.coach_events(contact_id) where contact_id is not null;

create function push_private.capture_coach_contact() returns trigger
language plpgsql security definer set search_path='' as $$
declare t trainer_private.contact_threads;
begin
  select * into t from trainer_private.contact_threads where id=new.contact_id and requester_id=new.sender_id
    and relation_id is null and state in ('pending','accepted');
  if not found or not exists(select 1 from push_private.settings where singleton and enabled and coach_enabled)
    or not exists(select 1 from public.trainer_access where trainer_id=t.trainer_id and enabled and (valid_until is null or valid_until>statement_timestamp()))
    or not exists(select 1 from push_private.coach_preferences where owner_id=t.trainer_id and enabled and messages) then return new; end if;
  insert into push_private.coach_events(owner_id,contact_id,kind,message_id)
    values(t.trainer_id,t.id,'coachMessage',new.id) on conflict do nothing;
  return new;
end $$;
revoke all on function push_private.capture_coach_contact() from public,anon,authenticated,service_role;
create trigger coach_contact_push after insert on trainer_private.messages for each row
  when (new.contact_id is not null) execute function push_private.capture_coach_contact();

create or replace function push_private.coach_event_pending(p_event uuid,p_owner uuid) returns boolean
language sql stable security definer set search_path='' as $$
 select exists(select 1 from push_private.coach_events e
 join public.trainer_client_relations r on r.id=e.relation_id and r.trainer_id=e.owner_id
 join public.trainer_access a on a.trainer_id=e.owner_id
 join push_private.coach_preferences pref on pref.owner_id=e.owner_id and pref.enabled
 where e.id=p_event and e.owner_id=p_owner and e.created_at>statement_timestamp()-interval '24 hours'
  and r.ended_at is null and r.client_id<>r.trainer_id and a.enabled and (a.valid_until is null or a.valid_until>statement_timestamp())
  and exists(select 1 from push_private.settings where singleton and enabled and coach_enabled)
  and ((e.kind='coachMessage' and pref.messages and exists(select 1 from trainer_private.messages m where m.id=e.message_id and m.relation_id=r.id and m.sender_id=r.client_id)
    and not exists(select 1 from trainer_private.message_reads seen where seen.trainer_id=e.owner_id and seen.message_id=e.message_id))
   or (e.kind='coachVideo' and pref.videos and exists(select 1 from public.exercise_video_assets v join public.trainer_assignments t on t.scheduled_id=v.assignment_id
     where v.id=e.asset_id and v.trainer_id=e.owner_id and v.scope='client_technique' and v.status='ready' and v.shared and v.created_by=r.client_id and t.relation_id=r.id and t.trainer_id=e.owner_id)
    and not exists(select 1 from push_private.coach_video_reads seen where seen.owner_id=e.owner_id and seen.asset_id=e.asset_id)
    and not exists(select 1 from trainer_private.video_feedback f where f.asset_id=e.asset_id))))
 or exists(select 1 from push_private.coach_events e
 join trainer_private.contact_threads t on t.id=e.contact_id and t.trainer_id=e.owner_id
 join trainer_private.messages m on m.id=e.message_id and m.sender_id=t.requester_id and m.contact_id=t.id
 join public.trainer_access a on a.trainer_id=e.owner_id
 join push_private.coach_preferences pref on pref.owner_id=e.owner_id and pref.enabled and pref.messages
 where e.id=p_event and e.owner_id=p_owner and e.created_at>statement_timestamp()-interval '24 hours'
  and t.relation_id is null and t.state in ('pending','accepted') and a.enabled and (a.valid_until is null or a.valid_until>statement_timestamp())
  and exists(select 1 from push_private.settings where singleton and enabled and coach_enabled)
  and not exists(select 1 from trainer_private.message_reads seen where seen.trainer_id=e.owner_id and seen.message_id=e.message_id));
$$;

create or replace function push_private.coach_notice_target(p_expected_owner uuid,p_kind text) returns jsonb
language plpgsql stable security definer set search_path='' as $$
declare e push_private.coach_events;target uuid;
begin
 perform trainer_private.program_work_identity(p_expected_owner);
 if p_kind is null or p_kind not in ('coachMessage','coachVideo') then raise invalid_parameter_value;end if;
 select * into e from push_private.coach_events where owner_id=auth.uid() and kind=p_kind and push_private.coach_event_pending(id,auth.uid()) order by created_at desc,id desc limit 1;
 if not found then return null;end if;
 if e.contact_id is not null then return jsonb_build_object('kind','contact','target_id',e.contact_id);end if;
 if p_kind='coachMessage' then return jsonb_build_object('kind','conversation','target_id',e.relation_id);end if;
 select assignment_id into target from public.exercise_video_assets where id=e.asset_id;
 return jsonb_build_object('kind','technique','target_id',target);
end $$;
commit;
