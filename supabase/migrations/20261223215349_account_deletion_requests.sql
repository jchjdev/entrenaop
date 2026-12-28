-- Una solicitud de eliminación pertenece a una única identidad de Auth, común
-- a deportista y Trainer. La recepción y el borrado físico son etapas distintas.
create schema account_deletion_private;
revoke all on schema account_deletion_private from public, anon, authenticated, service_role;

create table account_deletion_private.requests (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid unique,
  requested_at timestamptz not null default clock_timestamp(),
  state text not null default 'requested' check (state in ('requested','review','completed')),
  review_reason text check (review_reason in ('administration','identity_provider','billing','store_billing','store_shared','professional','device_connection','media','shared_content','data_integrity')),
  external_lease uuid,
  external_lease_until timestamptz,
  next_external_attempt timestamptz not null default clock_timestamp(),
  stripe_renewal_checked_at timestamptz,
  stripe_checked_order uuid,
  local_deleted_at timestamptz,
  store_disposition text check(store_disposition in ('removed','shared')),
  media_prepared_at timestamptz,
  completed_at timestamptz,
  check ((state = 'completed') = (owner_id is null)),
  check ((state = 'completed') = (completed_at is not null)),
  check ((state = 'review') = (review_reason is not null)),
  check ((external_lease is null) = (external_lease_until is null))
);
alter table account_deletion_private.requests enable row level security;
revoke all on account_deletion_private.requests from public, anon, authenticated, service_role;

-- Justificantes internos de compras de tienda, sin correo ni id de Auth.
-- Los avisos y la última evidencia de compra se conservan asociados al recibo
-- aleatorio de eliminación, nunca como derechos de una cuenta activa.
create table account_deletion_private.store_purchase_archive (
  request_id uuid primary key references account_deletion_private.requests(id),
  purchase_snapshot jsonb,
  events jsonb not null,
  archived_at timestamptz not null default clock_timestamp()
);
alter table account_deletion_private.store_purchase_archive enable row level security;
revoke all on account_deletion_private.store_purchase_archive from public,anon,authenticated,service_role;

create table account_deletion_private.worker_settings (
  singleton boolean primary key default true check(singleton),
  enabled boolean not null default false,
  ticket_hash text check(ticket_hash is null or ticket_hash ~ '^[a-f0-9]{64}$'),
  ticket_expires_at timestamptz,
  ticket_used boolean not null default true
);
insert into account_deletion_private.worker_settings default values;
alter table account_deletion_private.worker_settings enable row level security;
revoke all on account_deletion_private.worker_settings from public,anon,authenticated,service_role;

-- La referencia histórica puede sobrevivir a Auth, pero nunca representa una
-- cuenta capaz de iniciar sesión. El marcador es privado y también invalida
-- los JWT anteriores al borrado, aunque aún no hayan caducado.
create table account_deletion_private.retired_identities (
  id uuid primary key,
  retired_at timestamptz not null default clock_timestamp()
);
alter table account_deletion_private.retired_identities enable row level security;
revoke all on account_deletion_private.retired_identities from public,anon,authenticated,service_role;

alter table public.profiles add column auth_owner_id uuid,
  add column retired_at timestamptz;
update public.profiles set auth_owner_id=id;
alter table public.profiles drop constraint profiles_id_fkey,
  add constraint profiles_auth_owner_fkey foreign key(auth_owner_id) references auth.users(id) on delete cascade,
  add constraint profiles_live_or_history check(
    (auth_owner_id is not null and auth_owner_id=id and retired_at is null)
    or (auth_owner_id is null and retired_at is not null));
create unique index profiles_auth_owner_unique on public.profiles(auth_owner_id) where auth_owner_id is not null;

create function account_deletion_private.guard_profile_identity() returns trigger
language plpgsql security definer set search_path='' as $$
begin
  if tg_op='UPDATE' then
    if (new.id,new.auth_owner_id,new.retired_at) is distinct from (old.id,old.auth_owner_id,old.retired_at) then
      raise insufficient_privilege;
    end if;
  elsif new.retired_at is null then
    if exists(select 1 from account_deletion_private.retired_identities where id=new.id) then raise insufficient_privilege; end if;
    new.auth_owner_id:=new.id;
  elsif new.auth_owner_id is not null or exists(select 1 from auth.users where id=new.id)
    or not exists(select 1 from account_deletion_private.retired_identities r where r.id=new.id and r.retired_at=new.retired_at) then
    raise insufficient_privilege;
  end if;
  return new;
end $$;
create trigger account_deletion_profile_identity before insert or update on public.profiles
  for each row execute function account_deletion_private.guard_profile_identity();

create function public.account_deletion_identity_available() returns boolean
language sql stable security definer set search_path='' as $$
  select not exists(select 1 from account_deletion_private.retired_identities where id=auth.uid());
$$;
create function public.account_deletion_assert_identity_available() returns void
language plpgsql stable security definer set search_path='' as $$
begin
  if not public.account_deletion_identity_available() then raise insufficient_privilege; end if;
end $$;
revoke all on function public.account_deletion_identity_available(),public.account_deletion_assert_identity_available()
  from public,anon,authenticated,service_role;
grant execute on function public.account_deletion_identity_available(),public.account_deletion_assert_identity_available()
  to anon,authenticated,service_role;

create function public.account_deletion_media_write_available() returns boolean
language sql stable security definer set search_path='' as $$
  select public.account_deletion_identity_available() and not exists(select 1 from account_deletion_private.requests where owner_id=auth.uid());
$$;
revoke all on function public.account_deletion_media_write_available() from public,anon,authenticated,service_role;
grant execute on function public.account_deletion_media_write_available() to authenticated;
create policy account_deletion_no_media_insert on storage.objects as restrictive for insert to authenticated
  with check ((select public.account_deletion_media_write_available()));
create policy account_deletion_no_media_update on storage.objects as restrictive for update to authenticated
  using ((select public.account_deletion_media_write_available())) with check ((select public.account_deletion_media_write_available()));

-- PostgREST protege también las RPC security definer. Las políticas restrictivas
-- cubren las lecturas y escrituras por otras superficies como Storage y Realtime.
do $migration$
declare target record;
begin
  if exists(select 1 from pg_db_role_setting s cross join lateral unnest(s.setconfig) c
    where s.setrole=(select oid from pg_roles where rolname='authenticator')
      and c like 'pgrst.db_pre_request=%' and c<>'pgrst.db_pre_request=public.account_deletion_assert_identity_available') then
    raise exception 'Integrar la comprobación de cuenta eliminada en la función previa de PostgREST';
  end if;
  alter role authenticator set pgrst.db_pre_request='public.account_deletion_assert_identity_available';
  for target in select n.nspname schema_name,c.relname table_name from pg_class c join pg_namespace n on n.oid=c.relnamespace
    where c.relrowsecurity and c.relkind in ('r','p') and
      (n.nspname='public' or (n.nspname='storage' and c.relname='objects') or (n.nspname='realtime' and c.relname='messages'))
  loop
    execute format('create policy account_identity_available on %I.%I as restrictive for all to authenticated using ((select public.account_deletion_identity_available())) with check ((select public.account_deletion_identity_available()))',target.schema_name,target.table_name);
  end loop;
end $migration$;
notify pgrst,'reload config';

-- Una notificación tardía de tienda no puede convertir una referencia
-- histórica en un cliente vivo. El conciliador comercial mantiene su contrato.
do $migration$
declare signature text; definition text; anchor text:='perform 1 from public.profiles where id = p_user_id for update;';
begin
  foreach signature in array array['public.apply_revenuecat_pro_snapshot(uuid,text,boolean,text,text,timestamptz,timestamptz,text,text)',
    'public.claim_revenuecat_sync(uuid)'] loop
    definition:=pg_get_functiondef(signature::regprocedure);
    if strpos(definition,anchor)=0 then raise exception 'Revisar la conciliación de tiendas antes de habilitar el borrado'; end if;
    execute replace(definition,anchor,'perform 1 from public.profiles where id = p_user_id and auth_owner_id=p_user_id for update;');
  end loop;
  definition:=pg_get_functiondef('commerce_private.pro_sources(uuid)'::regprocedure);
  anchor:='  select g.ends_at, ''development_manual''::text, null::text';
  if strpos(definition,anchor)=0 or strpos(definition,'commerce_private.included_pro_sources(p_user_id) i;')=0 then
    raise exception 'Revisar las fuentes Pro antes de habilitar el borrado';
  end if;
  definition:=replace(definition,anchor,'  select combined.* from ('||chr(10)||anchor);
  execute replace(definition,'commerce_private.included_pro_sources(p_user_id) i;',
    'commerce_private.included_pro_sources(p_user_id) i) combined where not exists(select 1 from account_deletion_private.retired_identities where id=p_user_id);');
end $migration$;

-- Solo estas referencias pueden conservarse al retirar el perfil original.
-- Las de propiedad personal siguen usando las cascadas del esquema. Durante
-- el borrado se difieren estas FK y se restaura un perfil histórico sin PII;
-- fuera del circuito las FK se comprueban inmediatamente.
do $migration$
declare item record; existing record;
begin
  for item in select * from (values
    ('public','trainer_client_relations','trainer_id'),('public','trainer_client_relations','client_id'),
    ('public','trainer_clients','trainer_id'),('public','trainer_clients','client_id'),
    ('public','trainer_assignments','trainer_id'),('public','workout_templates','owner_user_id'),
    ('public','exercise_video_assets','trainer_id'),
    ('public','exercises','created_by'),('public','routines','created_by'),('public','routines','assigned_to'),
    ('trainer_private','assignment_origins','trainer_id'),('trainer_private','assignment_reviews','trainer_id'),
    ('trainer_private','program_deliveries','trainer_id'),('trainer_private','programs','trainer_id'),
    ('trainer_private','recurrences','trainer_id'),('trainer_private','exercise_versions','trainer_id'),
    ('trainer_private','assessments','trainer_id'),('trainer_private','assessment_protocols','trainer_id'),
    ('trainer_private','assessment_deliveries','trainer_id'),('trainer_private','assessment_result_revisions','actor_id'),
    ('trainer_private','forms','trainer_id'),('trainer_private','form_assignments','trainer_id'),
    ('trainer_private','client_note_versions','trainer_id'),('trainer_private','client_goal_versions','trainer_id'),
    ('trainer_private','contact_threads','trainer_id'),('trainer_private','contact_threads','requester_id'),
    ('trainer_private','messages','sender_id'),('trainer_private','video_feedback','trainer_id'),
    ('directory_private','profiles','trainer_id'),('directory_private','reports','reporter_id'),
    ('directory_private','moderation_events','actor_id'),('commerce_private','customers','owner_id')
  ) as v(schema_name,table_name,column_name)
  loop
    select k.conname into strict existing from pg_constraint k join pg_class c on c.oid=k.conrelid
      join pg_namespace n on n.oid=c.relnamespace join pg_attribute a on a.attrelid=c.oid and a.attnum=k.conkey[1]
      where k.contype='f' and k.confrelid='public.profiles'::regclass and cardinality(k.conkey)=1
        and n.nspname=item.schema_name and c.relname=item.table_name and a.attname=item.column_name;
    execute format('alter table %I.%I drop constraint %I, add constraint %I foreign key(%I) references public.profiles(id) on delete no action deferrable initially immediate',
      item.schema_name,item.table_name,existing.conname,existing.conname,item.column_name);
  end loop;
end $migration$;

-- La autoría de un vídeo histórico se conserva como referencia de perfil, no
-- como credencial Auth. Los vídeos personales todavía exigen retirar el medio.
alter table public.exercise_video_assets drop constraint exercise_video_assets_created_by_fkey,
  add constraint exercise_video_assets_created_by_fkey foreign key(created_by) references public.profiles(id)
    on delete no action deferrable initially immediate;

alter table directory_private.profiles add column retired_at timestamptz;
alter table directory_private.profiles drop constraint profiles_check1,
  add constraint directory_profile_contact_or_retired check(retired_at is not null or email<>'' or website<>'' or whatsapp<>''),
  add constraint directory_profile_retired_private check(retired_at is null or (
    not published and not accepting and not app_contact_enabled and photo_path is null and email='' and website='' and whatsapp=''));

-- Una solicitud aceptada retira el acceso profesional aunque todavía haya
-- historial compartido o cobros pendientes de resolver.
create or replace function trainer_private.has_professional_session() returns boolean
language sql stable security definer set search_path='' as $$
  select trainer_private.has_trainer_mfa()
    and not exists(select 1 from public.trainer_access where trainer_id=auth.uid() and suspended)
    and not exists(select 1 from account_deletion_private.requests where owner_id=auth.uid())
    and public.account_deletion_identity_available();
$$;

do $migration$
declare definition text:=pg_get_functiondef('commerce_private.project_access()'::regprocedure);
begin
  if strpos(definition,'if new.suspended then new.enabled:=false; end if;')=0 then
    raise exception 'Revisar la proyección profesional antes de habilitar la eliminación';
  end if;
  execute replace(definition,'if new.suspended then new.enabled:=false; end if;',
    'if new.suspended or exists(select 1 from account_deletion_private.requests where owner_id=new.trainer_id) or exists(select 1 from account_deletion_private.retired_identities where id=new.trainer_id) then new.enabled:=false; end if;');
end $migration$;

-- Reutiliza el cierre de relación habitual sin depender del JWT del trabajador.
create function trainer_private.end_trainer_relation_for_actor(p_id uuid,p_actor uuid)
returns void language plpgsql security definer set search_path='' as $$
declare v public.trainer_client_relations;
begin
  if p_actor is null then raise insufficient_privilege; end if;
  select * into v from public.trainer_client_relations where id=p_id;
  if not found or p_actor not in (v.trainer_id,v.client_id) then raise insufficient_privilege; end if;
  perform pg_advisory_xact_lock(hashtextextended('trainer-client:'||v.client_id::text,0));
  perform 1 from public.trainer_access where trainer_id=v.trainer_id for update;
  select * into v from public.trainer_client_relations where id=p_id for update;
  if v.ended_at is not null then return; end if;
  update public.trainer_access set membership_version=membership_version+1 where trainer_id=v.trainer_id;
  update public.trainer_client_relations set ended_at=clock_timestamp(),ended_by=p_actor where id=p_id;
end $$;

revoke all on function trainer_private.end_trainer_relation_for_actor(uuid,uuid) from public,anon,authenticated,service_role;
create or replace function trainer_private.end_trainer_relation_without_mfa(p_id uuid)
returns void language sql security definer set search_path='' as $$
  select trainer_private.end_trainer_relation_for_actor(p_id,auth.uid());
$$;

-- No se puede iniciar una nueva relación tras solicitar la eliminación.
create function account_deletion_private.check_new_relation() returns trigger
language plpgsql security definer set search_path='' as $$
begin
  if new.ended_at is null and (exists(select 1 from account_deletion_private.requests
    where owner_id in (new.trainer_id,new.client_id)) or exists(select 1 from account_deletion_private.retired_identities
    where id in (new.trainer_id,new.client_id))) then
    raise exception 'account_deletion_pending' using errcode='42501';
  end if;
  return new;
end $$;
create trigger deletion_pending_relation before insert or update of trainer_id,client_id,ended_at
  on public.trainer_client_relations for each row execute function account_deletion_private.check_new_relation();

create function account_deletion_private.check_new_commercial_order() returns trigger
language plpgsql security definer set search_path='' as $$
begin
  if exists(select 1 from account_deletion_private.requests where owner_id=new.owner_id)
    or exists(select 1 from account_deletion_private.retired_identities where id=new.owner_id) then
    raise exception 'account_deletion_pending' using errcode='42501';
  end if;
  return new;
end $$;
create trigger deletion_pending_order before insert on commerce_private.orders
  for each row execute function account_deletion_private.check_new_commercial_order();

create function account_deletion_private.check_new_plan_change() returns trigger
language plpgsql security definer set search_path='' as $$
begin
  if exists(select 1 from commerce_private.orders o where o.id=new.order_id and
    (exists(select 1 from account_deletion_private.requests r where r.owner_id=o.owner_id) or
    exists(select 1 from account_deletion_private.retired_identities r where r.id=o.owner_id))) then
    raise exception 'account_deletion_pending' using errcode='42501'; end if;
  return new;
end $$;
create trigger deletion_pending_plan_change before insert on commerce_private.plan_changes
  for each row execute function account_deletion_private.check_new_plan_change();

-- La misma lease de comercio protege una cancelación frente a otro Checkout,
-- una confirmación de plan o un webhook que ya se esté conciliando.
alter function commerce_private.server(text,jsonb) rename to server_before_account_deletion;
revoke all on function commerce_private.server_before_account_deletion(text,jsonb) from public,anon,authenticated,service_role;
create function commerce_private.server(p_action text,p_data jsonb) returns jsonb
language plpgsql security definer set search_path='' as $$
declare result jsonb;
begin
  result:=commerce_private.server_before_account_deletion(p_action,p_data);
  if p_action='claim' then
    result:=result||jsonb_build_object('deletion_pending',exists(select 1 from commerce_private.orders o where o.id=(p_data->>'id')::uuid
      and (exists(select 1 from account_deletion_private.requests q where q.owner_id=o.owner_id)
        or exists(select 1 from account_deletion_private.retired_identities r where r.id=o.owner_id))));
  end if;
  return result;
end $$;
revoke all on function commerce_private.server(text,jsonb) from public,anon,authenticated,service_role;
grant execute on function commerce_private.server(text,jsonb) to service_role;

create function account_deletion_private.check_new_message() returns trigger
language plpgsql security definer set search_path='' as $$
begin
  if exists(select 1 from account_deletion_private.retired_identities r where r.id=new.sender_id
    or exists(select 1 from public.trainer_client_relations t where t.id=new.relation_id and r.id in(t.trainer_id,t.client_id))
    or exists(select 1 from trainer_private.contact_threads t where t.id=new.contact_id and r.id in(t.trainer_id,t.requester_id))) then
    raise exception 'account_deletion_pending' using errcode='42501';
  end if;
  return new;
end $$;
create trigger deletion_retired_message before insert on trainer_private.messages
  for each row execute function account_deletion_private.check_new_message();

create function account_deletion_private.close_professional_service(p_owner uuid)
returns boolean language plpgsql security definer set search_path='' as $$
declare relation record;
begin
  -- El proceso ya bloquea la identidad y su registro de solicitud. Se usan
  -- las mismas llaves del alta/baja habitual para cerrar cada etapa una vez.
  for relation in select id,client_id from public.trainer_client_relations
    where p_owner in(trainer_id,client_id) and ended_at is null order by client_id loop
    if not pg_try_advisory_xact_lock(hashtextextended('trainer-client:'||relation.client_id::text,0)) then
      return false;
    end if;
  end loop;
  perform 1 from public.trainer_access where trainer_id=p_owner for update;
  for relation in select id from public.trainer_client_relations
    where p_owner in(trainer_id,client_id) and ended_at is null order by client_id loop
    perform trainer_private.end_trainer_relation_for_actor(relation.id,p_owner);
  end loop;
  update public.trainer_invitations set revoked_at=clock_timestamp()
    where trainer_id=p_owner and revoked_at is null and accepted_at is null;
  -- Recalcular la proyección sin modificar la fuente manual ni los recibos.
  update public.trainer_access set updated_at=clock_timestamp() where trainer_id=p_owner and enabled;
  return true;
end $$;

create function account_deletion_private.require_identity(p_expected_user uuid)
returns uuid language plpgsql security definer set search_path='' as $$
declare actor uuid:=auth.uid();
begin
  if actor is null or actor is distinct from p_expected_user
      or coalesce(auth.jwt()->>'is_anonymous','false')='true'
      or not exists(select 1 from auth.users u where u.id=actor and not coalesce(u.is_anonymous,false) and u.deleted_at is null)
      or not exists(select 1 from auth.sessions s where s.user_id=actor and s.id::text=auth.jwt()->>'session_id'
        and (s.not_after is null or s.not_after>clock_timestamp()))
      or not exists(select 1 from public.profiles p where p.id=actor) then
    raise exception 'account_deletion_identity_required' using errcode='42501';
  end if;
  if exists(select 1 from auth.mfa_factors f where f.user_id=actor and f.status='verified')
      and ((auth.jwt()->>'aal') is distinct from 'aal2' or not exists(select 1 from auth.sessions s
        where s.user_id=actor and s.id::text=auth.jwt()->>'session_id' and s.aal='aal2')) then
    raise exception 'account_deletion_mfa_required' using errcode='42501';
  end if;
  return actor;
end $$;

create function public.request_my_account_deletion(p_expected_user uuid,p_confirmation text)
returns jsonb language plpgsql security definer set search_path='' as $$
declare actor uuid; result account_deletion_private.requests; garmin_generation bigint;
begin
  actor:=account_deletion_private.require_identity(p_expected_user);
  if p_confirmation is distinct from 'ELIMINAR' then
    raise exception 'account_deletion_confirmation_required' using errcode='22023';
  end if;
  -- Llave compartida con el procesamiento para que no coincida solicitud y borrado.
  perform 1 from auth.users u where u.id=actor for update;
  if not found then raise exception 'account_deletion_identity_required' using errcode='42501'; end if;
  perform account_deletion_private.require_identity(p_expected_user);
  insert into account_deletion_private.requests(owner_id) values(actor)
    on conflict(owner_id) do nothing;
  if found then
    -- Autorizar aquí la retirada de Garmin con la sesión real del titular.
    -- El trabajador reutilizará la revocación del proveedor y su lease existente.
    select generation into garmin_generation from device_private.garmin_connections where owner_id=actor;
    if found then
      begin
        perform device_private.garmin_account_command('disconnect',actor,
          (auth.jwt()->>'session_id')::uuid,jsonb_build_object('generation',garmin_generation));
      exception when others then
        -- La recepción de la solicitud no depende de la disponibilidad de Garmin.
        null;
      end;
    end if;
  end if;
  select * into strict result from account_deletion_private.requests r where r.owner_id=actor;
  return jsonb_build_object('id',result.id,'state',result.state,'requested_at',result.requested_at);
end $$;

create function public.get_my_account_deletion(p_expected_user uuid)
returns jsonb language plpgsql stable security definer set search_path='' as $$
declare actor uuid; result account_deletion_private.requests;
begin
  actor:=account_deletion_private.require_identity(p_expected_user);
  select * into result from account_deletion_private.requests r where r.owner_id=actor;
  if not found then return null; end if;
  return jsonb_build_object('id',result.id,'state',result.state,'requested_at',result.requested_at);
end $$;

-- Una referencia aleatoria se entrega solamente al titular al solicitar el
-- borrado. Permite consultar el resultado aun cuando Auth ya no exista.
-- No devuelve la identidad, el motivo interno ni información de compras.
create function public.get_account_deletion_receipt(p_reference uuid)
returns jsonb language sql stable security definer set search_path='' as $$
  select jsonb_build_object('state',case when r.state='completed' then 'completed' else 'pending' end,
    'completed_at',r.completed_at,'account_removed',r.local_deleted_at is not null) from account_deletion_private.requests r where r.id=p_reference;
$$;

-- Los vínculos comerciales, históricos compartidos y credenciales externas
-- necesitan su propio trámite. Nunca se borran por cascada a ciegas.
-- Las instantáneas son inmutables. Una copia privada sin propietario personal
-- sustituye al objeto físico, no a la referencia que guardó el alumno.
create table account_deletion_private.history_images(
  source_id uuid primary key,
  original text not null unique,
  destination text not null unique default ('history/'||gen_random_uuid()::text||'.jpg'),
  source_version text,
  verified_id uuid unique,
  digest text check(digest ~ '^[0-9a-f]{64}$'),
  check ((verified_id is null)=(digest is null))
);
alter table account_deletion_private.history_images enable row level security;
revoke all on account_deletion_private.history_images from public,anon,authenticated,service_role;

create function public.resolve_trainer_history_images(p_paths text[]) returns jsonb
language sql stable security definer set search_path='' as $$
  select coalesce(jsonb_object_agg(h.original,h.destination),'{}'::jsonb)
  from account_deletion_private.history_images h where h.verified_id is not null
    and auth.uid() is not null and public.account_deletion_identity_available()
    and cardinality(p_paths)<=100 and h.original=any(p_paths)
    and trainer_private.can_read_exercise_image(h.original);
$$;
revoke all on function public.resolve_trainer_history_images(text[]) from public,anon,authenticated,service_role;
grant execute on function public.resolve_trainer_history_images(text[]) to authenticated;

create function trainer_private.read_archived_exercise_image(p_path text) returns boolean
language sql stable security definer set search_path='' as $$
  select exists(select 1 from account_deletion_private.history_images h where h.destination=p_path
    and h.verified_id is not null and trainer_private.can_read_exercise_image(h.original));
$$;
revoke all on function trainer_private.read_archived_exercise_image(text) from public,anon,authenticated,service_role;
grant execute on function trainer_private.read_archived_exercise_image(text) to authenticated;
create policy account_history_image_read on storage.objects for select to authenticated
  using(bucket_id='trainer-exercise-images' and name like 'history/%' and trainer_private.read_archived_exercise_image(name));

-- Solo una copia acreditada, privada y aún presente permite retirar el original.
-- Los demás borrados continúan sujetos al guard de limpieza habitual.
create function account_deletion_private.verified_image(p_source uuid,p_name text) returns boolean
language sql stable security definer set search_path='' as $$
  select exists(select 1 from account_deletion_private.history_images h
    join storage.objects d on d.bucket_id='trainer-exercise-images' and d.name=h.destination and d.id=h.verified_id
    join account_deletion_private.requests q on q.owner_id::text=split_part(h.original,'/',1)
    where h.source_id=p_source and h.original=p_name and d.owner is null and d.owner_id is null
      and q.state='review' and q.review_reason='media' and q.external_lease_until>clock_timestamp());
$$;
do $migration$
declare definition text:=pg_get_functiondef('trainer_private.media_storage_guard()'::regprocedure);
  anchor text:='perform trainer_private.media_lock(k);';
begin
  if strpos(definition,anchor)=0 then raise exception 'Revisar el bloqueo de imágenes de Storage'; end if;
  execute replace(definition,anchor,anchor||$guard$
  if b='trainer-exercise-images' then
    if p like 'history/%' then
      if tg_op<>'INSERT' or coalesce(auth.jwt()->>'role','')<>'service_role'
        or not exists(select 1 from account_deletion_private.history_images h
          join account_deletion_private.requests q on q.owner_id::text=split_part(h.original,'/',1)
          where h.destination=p and h.verified_id is null and q.state='review' and q.review_reason='media'
            and q.external_lease_until>clock_timestamp()) then raise insufficient_privilege; end if;
    elsif tg_op='DELETE' and auth.jwt()->>'role'='service_role'
      and account_deletion_private.verified_image(old.id,p) then return old;
    elsif tg_op<>'DELETE' and exists(select 1 from account_deletion_private.history_images where original=p) then
      raise insufficient_privilege;
    end if;
  end if;
  $guard$);
end $migration$;

create function account_deletion_private.claim_image(p_owner uuid) returns jsonb
language plpgsql security definer set search_path='' as $$
declare item record; target text;
begin
  select o.id,o.name,o.version into item from storage.objects o
    join trainer_private.exercise_images i on i.path=o.name and i.trainer_id=p_owner and i.cleanup_state='active'
    where o.bucket_id='trainer-exercise-images' and o.name=p_owner::text||'/'||i.id::text||'.jpg'
      and (o.owner=p_owner or o.owner_id=p_owner::text)
      and (o.owner is null or o.owner=p_owner) and (o.owner_id is null or o.owner_id=p_owner::text)
      and not coalesce(o.is_versioned,false) and o.archived_at is null
      and trainer_private.media_block_reason('image',o.bucket_id,o.name,null) is not null
    order by o.name limit 1 for update of o;
  if not found then return null; end if;
  perform trainer_private.media_lock('image:trainer-exercise-images:'||item.name,true);
  insert into account_deletion_private.history_images(source_id,original,source_version)
    values(item.id,item.name,item.version) on conflict(source_id) do nothing;
  select destination into strict target from account_deletion_private.history_images
    where source_id=item.id and original=item.name and source_version is not distinct from item.version;
  return jsonb_build_object('path',item.name,'destination',target,'source_id',item.id,
    'copied',exists(select 1 from storage.objects d where d.bucket_id='trainer-exercise-images' and d.name=target
      and d.owner is null and d.owner_id is null and d.archived_at is null));
end $$;

create function public.verify_account_deletion_image(p_id uuid,p_lease uuid,p_source uuid,p_digest text) returns boolean
language plpgsql security definer set search_path='' as $$
declare task account_deletion_private.requests; h account_deletion_private.history_images; copy_id uuid;
begin
  select * into task from account_deletion_private.requests where id=p_id and state='review' and review_reason='media'
    and external_lease=p_lease and external_lease_until>clock_timestamp() for update;
  if not found or p_digest is null or p_digest!~'^[0-9a-f]{64}$' then raise insufficient_privilege; end if;
  select * into strict h from account_deletion_private.history_images where source_id=p_source
    and split_part(original,'/',1)=task.owner_id::text for update;
  perform trainer_private.media_lock('image:trainer-exercise-images:'||h.original,true);
  select d.id into strict copy_id from storage.objects s join storage.objects d on d.bucket_id=s.bucket_id
    where s.id=p_source and s.bucket_id='trainer-exercise-images' and s.name=h.original
      and s.version is not distinct from h.source_version and (s.owner=task.owner_id or s.owner_id=task.owner_id::text)
      and d.name=h.destination and d.owner is null and d.owner_id is null
      and d.archived_at is null and not coalesce(d.is_versioned,false)
      and (s.metadata->>'size')::bigint between 1 and 512000 and (s.metadata->>'size')::bigint=(d.metadata->>'size')::bigint
      and d.metadata->>'mimetype'='image/jpeg' and s.metadata->>'mimetype'='image/jpeg'
      and trainer_private.media_block_reason('image',s.bucket_id,s.name,null) is not null for share of s,d;
  update account_deletion_private.history_images set verified_id=copy_id,digest=p_digest
    where source_id=p_source and (verified_id is null or (verified_id=copy_id and digest=p_digest));
  return found;
end $$;
revoke all on function public.verify_account_deletion_image(uuid,uuid,uuid,text) from public,anon,authenticated,service_role;
grant execute on function public.verify_account_deletion_image(uuid,uuid,uuid,text) to service_role;

create function account_deletion_private.review_reason(p_owner uuid)
returns text language plpgsql stable security definer set search_path='' as $$
begin
  if exists(select 1 from account_deletion_private.requests where owner_id=p_owner and local_deleted_at is not null) then
    return case when exists(select 1 from account_deletion_private.requests where owner_id=p_owner and store_disposition='shared')
      then 'store_shared' else 'store_billing' end;
  end if;
  if exists(select 1 from public.admin_permissions where user_id=p_owner)
      or exists(select 1 from public.admin_permissions where granted_by=p_owner)
      or exists(select 1 from public.commercial_access_settings where account_manager_user_id=p_owner) then
    return 'administration';
  end if;
  if exists(select 1 from auth.identities where user_id=p_owner and provider<>'email') then
    return 'identity_provider';
  end if;
  if exists(select 1 from device_private.garmin_connections where owner_id=p_owner
      and (status<>'disconnected' or tokens_cipher is not null or garmin_user_id is not null)) then
    return 'device_connection';
  end if;
  if exists(select 1 from commerce_private.orders o where o.owner_id=p_owner and o.state not in ('expired','canceled')
        and not exists(select 1 from account_deletion_private.requests q where q.owner_id=p_owner
          and q.stripe_checked_order=o.id and q.stripe_renewal_checked_at is not null))
      then
    return 'billing';
  end if;
  if (exists(select 1 from storage.objects where owner=p_owner or owner_id=p_owner::text or p_owner::text=any(path_tokens))
      or exists(select 1 from public.exercise_video_assets where created_by=p_owner and cleanup_state<>'deleted')
      or exists(select 1 from trainer_private.exercise_images where trainer_id=p_owner and cleanup_state<>'deleted'))
    and not exists(select 1 from account_deletion_private.requests where owner_id=p_owner and media_prepared_at is not null) then
    return 'media';
  end if;
  if exists(select 1 from storage.objects o where (o.owner=p_owner or o.owner_id=p_owner::text or p_owner::text=any(o.path_tokens))
    and not (o.owner is null and o.owner_id is null and o.bucket_id='trainer-exercise-images'
      and trainer_private.media_block_reason('image',o.bucket_id,o.name,null) is not null))
    or exists(select 1 from public.exercise_video_assets a where a.created_by=p_owner and a.cleanup_state<>'deleted' and
      (a.scope<>'trainer_exercise' or trainer_private.media_block_reason('video',null,null,a.id) is null))
    or exists(select 1 from trainer_private.media_cleanup_jobs j where j.owner_id=p_owner and j.state in('queued','retry','deleting')) then
    return 'media';
  end if;
  if exists(select 1 from commerce_private.customers where owner_id=p_owner) then
    return 'shared_content';
  end if;
  if exists(select 1 from public.trainer_clients where trainer_id=p_owner)
      or exists(select 1 from public.trainer_client_relations where trainer_id=p_owner)
      or exists(select 1 from public.trainer_assignments where trainer_id=p_owner or client_id=p_owner)
      or exists(select 1 from trainer_private.contact_threads where trainer_id=p_owner)
      or exists(select 1 from trainer_private.client_note_versions where client_id=p_owner)
      or exists(select 1 from trainer_private.client_goal_versions where client_id=p_owner)
      or exists(select 1 from trainer_private.assessment_deliveries where client_id=p_owner)
      or exists(select 1 from trainer_private.form_assignments where client_id=p_owner)
      or exists(select 1 from trainer_private.program_deliveries d join public.trainer_client_relations r on r.id=d.relation_id where r.client_id=p_owner)
      or exists(select 1 from trainer_private.appointments a join public.trainer_client_relations r on r.id=a.relation_id where r.client_id=p_owner)
      or exists(select 1 from trainer_private.messages m left join public.trainer_client_relations r on r.id=m.relation_id
        left join trainer_private.contact_threads c on c.id=m.contact_id where m.sender_id=p_owner or r.client_id=p_owner or c.requester_id=p_owner)
      or exists(select 1 from public.trainer_client_relations r join trainer_private.planning_writes w on w.trainer_id=r.trainer_id
        where r.client_id=p_owner and (strpos(w.payload::text,p_owner::text)>0 or strpos(w.result::text,r.id::text)>0))
      or exists(select 1 from public.trainer_client_relations r join trainer_private.bulk_writes w on w.trainer_id=r.trainer_id
        where r.client_id=p_owner and (strpos(w.payload::text,p_owner::text)>0 or strpos(w.result::text,r.id::text)>0))
      or exists(select 1 from public.trainer_client_relations r join trainer_private.program_update_receipts w on w.trainer_id=r.trainer_id
        where r.client_id=p_owner and (strpos(w.request::text,p_owner::text)>0 or strpos(w.result::text,r.id::text)>0))
      or exists(select 1 from directory_private.reports where reporter_id=p_owner)
      or exists(select 1 from directory_private.reports r join directory_private.profiles p on p.id=r.profile_id where p.trainer_id=p_owner)
      or exists(select 1 from directory_private.moderation_events where actor_id=p_owner)
      or exists(select 1 from directory_private.moderation_events r join directory_private.profiles p on p.id=r.profile_id where p.trainer_id=p_owner) then
    return 'professional';
  end if;
  if exists(select 1 from public.routines where created_by=p_owner and (is_public or (assigned_to is not null and assigned_to<>p_owner)))
      or exists(select 1 from public.routines where assigned_to=p_owner and created_by is distinct from p_owner)
      or exists(select 1 from public.exercises where created_by=p_owner and is_public)
      or exists(select 1 from public.session_logs l join public.routines r on r.id=l.routine_id
        where r.created_by=p_owner and l.user_id is distinct from p_owner)
      or exists(select 1 from public.workout_templates t join public.scheduled_workouts s on s.template_id=t.id
        where t.owner_user_id=p_owner and s.user_id<>p_owner)
      or exists(select 1 from public.workout_templates t join public.workout_executions e on e.template_id=t.id
        where t.owner_user_id=p_owner and e.user_id<>p_owner)
      or exists(select 1 from public.exercises e join public.workout_items i on i.exercise_id=e.id
        join public.workout_blocks b on b.id=i.block_id join public.workout_templates t on t.id=b.template_id
        where e.created_by=p_owner and t.owner_user_id is distinct from p_owner)
      or exists(select 1 from public.exercises e join public.workout_execution_sets s on s.exercise_id=e.id
        join public.workout_executions x on x.id=s.execution_id where e.created_by=p_owner and x.user_id<>p_owner) then
    return 'shared_content';
  end if;
  return null;
end $$;

-- Retira el uso personal y los recibos de edición propios antes de evaluar qué
-- versiones siguen formando parte de un historial ajeno. Las cascadas de
-- profiles eliminan el resto de datos personales al retirar la identidad.
create function account_deletion_private.remove_personal_data(p_owner uuid,p_keep_history boolean)
returns void language plpgsql security definer set search_path='' as $$
begin
  delete from public.trainer_invitations where accepted_by=p_owner or trainer_id=p_owner
    or relation_id in (select id from public.trainer_client_relations where client_id=p_owner and not p_keep_history)
    or contact_id in (select id from trainer_private.contact_threads where requester_id=p_owner and not p_keep_history)
    or lower(recipient_email)=(select lower(email) from auth.users where id=p_owner);
  if p_keep_history then
    update public.trainer_clients set display_name='Cuenta eliminada',archived_at=coalesce(archived_at,clock_timestamp())
      where client_id=p_owner and trainer_id<>p_owner;
    delete from public.trainer_clients where client_id=p_owner and trainer_id=p_owner;
    -- Las indicaciones de un preparador al alumno forman parte del historial
    -- de ese alumno y conservan el contenido con la autoría anonimizada.
    -- Se retiran los mensajes personales del deportista o de contactos sin
    -- seguimiento, conservando la posición y los mensajes del interlocutor.
    update trainer_private.messages m set body='Mensaje eliminado' where m.sender_id=p_owner and m.body<>'Mensaje eliminado'
      and not exists(select 1 from public.trainer_client_relations r join public.profiles p on p.id=r.client_id
        where r.id=m.relation_id and r.trainer_id=p_owner and r.client_id<>p_owner and p.auth_owner_id is not null);
    update trainer_private.messages set assignment_id=null where assignment_id in
      (select scheduled_id from public.trainer_assignments where client_id=p_owner);
    update trainer_private.contact_threads set state='blocked',updated_at=clock_timestamp()
      where p_owner in(trainer_id,requester_id) and state<>'blocked';
    update trainer_private.appointments set title='Cita con cuenta eliminada',location='',
      status=case when starts_at>statement_timestamp() then 'cancelled' else status end,
      suggested_reminder=0,student_reminder=0,reminder_revision=reminder_revision+1
      where relation_id in(select id from public.trainer_client_relations where client_id=p_owner)
        and (title<>'Cita con cuenta eliminada' or location<>'' or suggested_reminder<>0 or student_reminder<>0
          or (starts_at>statement_timestamp() and status='scheduled'));
    update trainer_private.appointments set status='cancelled',suggested_reminder=0,student_reminder=0,
      reminder_revision=reminder_revision+1 where starts_at>statement_timestamp() and status='scheduled'
      and relation_id in(select id from public.trainer_client_relations where trainer_id=p_owner);
  else
    delete from trainer_private.contact_threads where requester_id=p_owner;
    delete from public.trainer_client_relations where client_id=p_owner;
    delete from public.trainer_clients where client_id=p_owner;
  end if;
  delete from device_private.apple_activity_confirmations where owner_id=p_owner;
  delete from device_private.apple_training_deliveries where owner_id=p_owner;
  delete from public.performance_week_work where scheduled_workout_id in (select id from public.scheduled_workouts where user_id=p_owner);
  delete from public.running_week_sessions where scheduled_workout_id in (select id from public.scheduled_workouts where user_id=p_owner);
  -- Una cita completada exige conservar su execution_id hasta que se elimina
  -- la propia cita. Borrar primero la ejecución activaría ON DELETE SET NULL.
  -- Al volver del proveedor el motivo de revisión puede haber pasado de
  -- medios a historial compartido. Las reservas verificadas aún sujetan la
  -- pauta por FK y se retiran antes de sus sesiones en ambos recorridos.
  if exists(select 1 from public.exercise_video_assets where created_by=p_owner and scope='client_technique')
    and not account_deletion_private.prepare_technique(p_owner) then
    raise exception 'account_deletion_technique_pending';
  end if;
  delete from public.scheduled_workouts where user_id=p_owner;
  delete from public.guided_program_follows where user_id=p_owner;
  delete from public.workout_executions where user_id=p_owner;
  delete from public.fas_periodic_assessments where user_id=p_owner;
  delete from public.program_assessment_attempts where user_id=p_owner;
  delete from public.adaptive_program_states where user_id=p_owner;
  delete from public.session_logs where user_id=p_owner;
  delete from trainer_private.form_assignments where client_id=p_owner;
  delete from trainer_private.assessment_deliveries where client_id=p_owner;
  delete from trainer_private.program_deliveries where relation_id in
    (select id from public.trainer_client_relations where client_id=p_owner);
  delete from trainer_private.workout_writes where trainer_id=p_owner;
  delete from trainer_private.program_writes where trainer_id=p_owner;
  delete from trainer_private.form_writes where trainer_id=p_owner;
  delete from trainer_private.assessment_writes where trainer_id=p_owner;
  delete from trainer_private.program_work_limits where owner_id=p_owner;
  delete from trainer_private.session_work_limits where owner_id=p_owner;
  delete from push_private.outbox where owner_id=p_owner;
  delete from trainer_private.calendar_revisions where user_id=p_owner;
  -- Una rutina creada por otro titular sigue existiendo en su biblioteca.
  update public.routines set assigned_to=null where assigned_to=p_owner and created_by is distinct from p_owner;
end $$;

-- Un clip de técnica pertenece al deportista que lo grabó. La baja de su
-- preparador no autoriza a retirarlo. La baja del deportista sí, solo si
-- coinciden la pauta, la ejecución, la serie y el creador de ese clip.
create function account_deletion_private.owns_technique(p_asset uuid,p_owner uuid) returns boolean
language sql stable security definer set search_path='' as $$
  select exists(select 1 from public.exercise_video_assets a
    join public.trainer_assignments t on t.scheduled_id=a.assignment_id and t.client_id=a.created_by and t.trainer_id=a.trainer_id
    join account_deletion_private.requests q on q.owner_id=a.created_by and q.media_prepared_at is not null
    where a.id=p_asset and a.created_by=p_owner and a.scope='client_technique' and q.local_deleted_at is null
      and (a.execution_id is null or exists(select 1 from public.workout_executions x
        where x.id=a.execution_id and x.user_id=p_owner))
      and (a.execution_set_id is null or exists(select 1 from public.workout_execution_sets s
        where s.id=a.execution_set_id and s.execution_id=a.execution_id)));
$$;

-- Se conserva la protección ordinaria de historial durante la vida de la
-- cuenta. La excepción solo retira ese bloqueo, se mantienen todos los demás
-- controles de referencias al encolar, reclamar, reconciliar y confirmar.
do $migration$
declare definition text:=pg_get_functiondef('trainer_private.media_block_reason(text,text,text,uuid,uuid)'::regprocedure);
  anchor text:='if a.scope=''client_technique'' or a.execution_id is not null or a.execution_set_id is not null then return ''technique_history'';end if;';
  guard_anchor text:='if tg_op=''DELETE'' then';
begin
  if strpos(definition,anchor)=0 then raise exception 'Revisar el bloqueo de vídeos técnicos'; end if;
  execute replace(definition,anchor,$gate$
    if (a.scope='client_technique' or a.execution_id is not null or a.execution_set_id is not null)
      and not account_deletion_private.owns_technique(a.id,a.created_by) then return 'technique_history'; end if;
  $gate$);
  definition:=pg_get_functiondef('trainer_private.media_asset_guard()'::regprocedure);
  if strpos(definition,guard_anchor)=0 then raise exception 'Revisar la protección de reservas de vídeo'; end if;
  execute replace(definition,guard_anchor,guard_anchor||$gate$
    if tg_table_name='exercise_video_assets' and to_jsonb(old)->>'scope'='client_technique'
      and old.cleanup_state='deleted' and exists(select 1 from trainer_private.media_cleanup_jobs j
        where j.asset_id=old.id and j.state='deleted' and account_deletion_private.owns_technique(j.asset_id,j.owner_id)) then
      return old;
    end if;
  $gate$);
end $migration$;

-- El procesador no inventa otra forma de retirar vídeos o imágenes de
-- ejercicios: usa el outbox de medios, con el mismo actor y comprobaciones.
do $migration$
declare definition text:=pg_get_functiondef('trainer_private.enqueue_media(text,text,text)'::regprocedure);
  anchor text:='trainer_private.enqueue_media(p_scope text, p_kind text, p_target text)';
begin
  if strpos(definition,anchor)=0 or strpos(definition,'auth.uid()')=0 then raise exception 'Revisar el contrato de limpieza de medios'; end if;
  if strpos(definition,'a.scope<>''trainer_exercise'' or a.created_by')=0 then raise exception 'Revisar la autorización del medio'; end if;
  definition:=replace(definition,'a.scope<>''trainer_exercise'' or a.created_by',
    '(a.scope<>''trainer_exercise'' and not account_deletion_private.owns_technique(a.id,p_actor)) or a.created_by');
  execute replace(replace(definition,anchor,'trainer_private.enqueue_media_for_actor(p_scope text, p_kind text, p_target text, p_actor uuid)'),
    'auth.uid()','p_actor');
end $migration$;
revoke all on function trainer_private.enqueue_media_for_actor(text,text,text,uuid) from public,anon,authenticated,service_role;
create or replace function trainer_private.enqueue_media(p_scope text,p_kind text,p_target text)
returns trainer_private.media_cleanup_jobs language sql security definer set search_path='' as $$
  select trainer_private.enqueue_media_for_actor(p_scope,p_kind,p_target,auth.uid());
$$;

create function account_deletion_private.queue_private_media(p_owner uuid) returns void
language plpgsql security definer set search_path='' as $$
declare item record;
begin
  for item in select path from trainer_private.exercise_images i where i.trainer_id=p_owner and i.cleanup_state='active'
    and trainer_private.media_block_reason('image','trainer-exercise-images',i.path,null) is null loop
    perform trainer_private.enqueue_media_for_actor('trainer','image',item.path,p_owner);
  end loop;
  for item in select id from public.exercise_video_assets a where a.created_by=p_owner and a.scope='trainer_exercise' and a.cleanup_state='active'
    and trainer_private.media_block_reason('video',null,null,a.id) is null loop
    perform trainer_private.enqueue_media_for_actor('trainer','video',item.id::text,p_owner);
  end loop;
end $$;

create function account_deletion_private.prepare_technique(p_owner uuid) returns boolean
language plpgsql security definer set search_path='' as $$
declare clip record;
begin
  for clip in select id,cleanup_state from public.exercise_video_assets where created_by=p_owner
    and scope='client_technique' order by id for update loop
    if not account_deletion_private.owns_technique(clip.id,p_owner) then return false; end if;
    if clip.cleanup_state='active' then
      perform trainer_private.enqueue_media_for_actor('trainer','video',clip.id::text,p_owner);
    elsif clip.cleanup_state='deleted' and exists(select 1 from trainer_private.media_cleanup_jobs
        where asset_id=clip.id and owner_id=p_owner and state='deleted') then
      delete from trainer_private.video_feedback where asset_id=clip.id;
      delete from trainer_private.video_share_writes where asset_id=clip.id and owner_id=p_owner;
      delete from public.exercise_video_assets where id=clip.id and created_by=p_owner;
    end if;
  end loop;
  return not exists(select 1 from public.exercise_video_assets where created_by=p_owner and scope='client_technique');
end $$;

create function account_deletion_private.remove_directory_identity(p_owner uuid,p_retired_at timestamptz)
returns void language plpgsql security definer set search_path='' as $$
begin
  delete from directory_private.favorites where profile_id in(select id from directory_private.profiles where trainer_id=p_owner);
  delete from directory_private.profiles p where p.trainer_id=p_owner
    and not exists(select 1 from trainer_private.contact_threads c where c.profile_id=p.id)
    and not exists(select 1 from directory_private.reports r where r.profile_id=p.id)
    and not exists(select 1 from directory_private.moderation_events m where m.profile_id=p.id);
  update directory_private.profiles set name='Cuenta eliminada',description='Cuenta eliminada',
    specialties=array['Cuenta eliminada'],services=array['Cuenta eliminada'],specialty_ids='{}',legacy_specialties='{}',
    mode='online',city='',province_code=null,island='',photo_path=null,email='',website='',whatsapp='',price='',
    published=false,accepting=false,app_contact_enabled=false,consent_at=null,consent_version=null,app_guest_consent_version=null,
    retired_at=p_retired_at,updated_at=clock_timestamp() where trainer_id=p_owner;
end $$;

-- Las raíces del grafo son los datos de otros titulares y el contenido público.
-- Se conservan las versiones referenciadas y sus antecesoras; se eliminan los
-- recursos privados sin consumidores. Nunca se cambia el id de una versión.
create function account_deletion_private.purge_catalog_versions(p_owner uuid,p_kind text,p_ids uuid[])
returns void language plpgsql security definer set search_path='' as $$
declare item record; lifecycle_before text:=current_setting('entrenaop.catalog_lifecycle',true);
  trash_before text:=current_setting('entrenaop.session_trash_operation',true);
begin
  if cardinality(p_ids)=0 or p_ids is null then return; end if;
  perform trainer_private.catalog_lock_ids(p_ids,true);
  -- Reutilizar la comprobación de papelera, que conoce también los snapshots
  -- externos y los trabajos sin finalizar. Cualquier referencia se conserva.
  if trainer_private.catalog_delete_block_reason(p_kind,p_ids) is not null
    or exists(select 1 from trainer_private.session_works w join trainer_private.session_work_bodies b
      on (b.owner_id,b.context,b.hash)=(w.owner_id,w.context,w.state_hash) where w.owner_id<>p_owner and w.lifecycle='open'
      and (trainer_private.catalog_json_has_ids(w.origin,p_ids) or trainer_private.catalog_json_has_ids(b.body,p_ids)))
    or exists(select 1 from trainer_private.program_works w join trainer_private.program_work_bodies b
      on (b.owner_id,b.context,b.hash)=(w.owner_id,w.context,w.state_hash) where w.owner_id<>p_owner and w.lifecycle='open'
      and (w.base_program_id=any(p_ids) or trainer_private.catalog_json_has_ids(b.body,p_ids)))
    or exists(select 1 from trainer_private.programs p where p.trainer_id<>p_owner and trainer_private.catalog_json_has_ids(p.content,p_ids))
    or exists(select 1 from public.guided_programs p where trainer_private.catalog_json_has_ids(p.content,p_ids))
    or exists(select 1 from admin_work_private.session_work w where not w.discarded and w.result_id is null
      and (trainer_private.catalog_json_has_ids(w.origin,p_ids) or trainer_private.catalog_json_has_ids(w.state,p_ids)))
    or exists(select 1 from public.admin_guided_work_drafts w where w.discarded_at is null and w.finalized_program_id is null
      and (w.base_program_id=any(p_ids) or trainer_private.catalog_json_has_ids(w.state,p_ids))) then return; end if;
  perform set_config('entrenaop.catalog_lifecycle','true',true);
  perform set_config('entrenaop.session_trash_operation','true',true);
  insert into trainer_private.catalog_deleted_items(kind,id,owner_id) select p_kind,unnest(p_ids),p_owner on conflict do nothing;
  if p_kind='program' then
    for item in select id from trainer_private.programs where id=any(p_ids) order by version desc loop
      delete from trainer_private.programs where id=item.id and trainer_id=p_owner;
    end loop;
  elsif p_kind='session' then
    for item in select id from public.workout_templates where id=any(p_ids) order by version desc loop
      delete from public.workout_templates where id=item.id and owner_user_id=p_owner;
    end loop;
  else
    for item in select e.id from public.exercises e left join trainer_private.exercise_versions v on v.exercise_id=e.id
      where e.id=any(p_ids) and e.created_by=p_owner order by v.version desc nulls last loop
      delete from trainer_private.exercise_versions where exercise_id=item.id and trainer_id=p_owner;
      delete from public.exercises where id=item.id and created_by=p_owner;
    end loop;
  end if;
  perform set_config('entrenaop.catalog_lifecycle',coalesce(lifecycle_before,''),true);
  perform set_config('entrenaop.session_trash_operation',coalesce(trash_before,''),true);
end $$;

create function account_deletion_private.remove_unshared_catalog(p_owner uuid)
returns void language plpgsql security definer set search_path='' as $$
declare candidate record;
begin
  delete from trainer_private.recurrences r where r.trainer_id=p_owner
    and not exists(select 1 from trainer_private.recurrence_assignments a where a.recurrence_id=r.id);
  for candidate in with recursive preserved(id) as (
    select p.id from trainer_private.programs p where p.trainer_id=p_owner and exists
      (select 1 from trainer_private.program_deliveries d where d.program_id=p.id)
    union select p.previous_id from trainer_private.programs p join preserved k on k.id=p.id where p.previous_id is not null
  ) select array_agg(p.id) ids from trainer_private.programs p where p.trainer_id=p_owner and not exists(select 1 from preserved k where k.id=p.id)
    group by p.family_id loop
    perform account_deletion_private.purge_catalog_versions(p_owner,'program',candidate.ids);
  end loop;
  with recursive preserved(id) as (
    select f.id from trainer_private.forms f where f.trainer_id=p_owner and exists
      (select 1 from trainer_private.form_assignments a where a.form_id=f.id)
    union select f.previous_id from trainer_private.forms f join preserved k on k.id=f.id where f.previous_id is not null
  ) delete from trainer_private.forms f where f.trainer_id=p_owner and not exists(select 1 from preserved k where k.id=f.id);
  with recursive preserved(id) as (
    select a.id from trainer_private.assessments a where a.trainer_id=p_owner and exists
      (select 1 from trainer_private.assessment_deliveries d where d.assessment_id=a.id)
    union select a.previous_id from trainer_private.assessments a join preserved k on k.id=a.id where a.previous_id is not null
  ) delete from trainer_private.assessments a where a.trainer_id=p_owner and not exists(select 1 from preserved k where k.id=a.id);
  delete from trainer_private.assessment_protocols p where p.trainer_id=p_owner and not exists
    (select 1 from trainer_private.assessments a where a.trainer_id=p_owner and strpos(a.content::text,p.id::text)>0);
  for candidate in with recursive preserved(id) as (
    select t.id from public.workout_templates t where t.owner_user_id=p_owner and (
      t.visibility='public' or exists(select 1 from public.scheduled_workouts s where s.template_id=t.id)
      or exists(select 1 from public.workout_executions e where e.template_id=t.id)
      or exists(select 1 from trainer_private.assignment_origins a where a.template_id=t.id)
      or exists(select 1 from trainer_private.assignment_variants a where a.template_id=t.id)
      or exists(select 1 from trainer_private.program_sessions s where s.template_id=t.id)
      or exists(select 1 from trainer_private.recurrences r where r.template_id=t.id)
      or exists(select 1 from public.guided_program_links l where l.template_id=t.id)
      or exists(select 1 from public.guided_program_runs r where r.template_id=t.id)
      or exists(select 1 from public.guided_warmups w where w.template_id=t.id)
      or exists(select 1 from public.program_workout_templates p where p.template_id=t.id))
    union select t.previous_version_id from public.workout_templates t join preserved k on k.id=t.id where t.previous_version_id is not null
  ) select array_agg(t.id) ids from public.workout_templates t where t.owner_user_id=p_owner and not exists(select 1 from preserved k where k.id=t.id)
    group by t.family_id loop
    perform account_deletion_private.purge_catalog_versions(p_owner,'session',candidate.ids);
  end loop;
  delete from public.routines r where r.created_by=p_owner and not r.is_public
    and (r.assigned_to is null or r.assigned_to=p_owner)
    and not exists(select 1 from public.session_logs l where l.routine_id=r.id);
  -- Retira primero las versiones de ejercicios que no participan en el
  -- historial. El vínculo previo de una versión conservada también es raíz.
  for candidate in with recursive preserved(id) as (
    select e.id from public.exercises e where e.created_by=p_owner and (e.is_public
      or exists(select 1 from public.workout_items i where i.exercise_id=e.id)
      or exists(select 1 from public.workout_execution_sets s where s.exercise_id=e.id)
      or exists(select 1 from public.routine_exercises i where i.exercise_id=e.id))
    union select v.previous_id from trainer_private.exercise_versions v join preserved k on k.id=v.exercise_id where v.previous_id is not null
  ) select array_agg(e.id) ids from public.exercises e left join trainer_private.exercise_versions v on v.exercise_id=e.id
    where e.created_by=p_owner and not exists(select 1 from preserved k where k.id=e.id)
    group by coalesce(v.family_id,e.id) loop
    perform account_deletion_private.purge_catalog_versions(p_owner,'exercise',candidate.ids);
  end loop;
end $$;

-- Una versión utilizada por otro dominio también puede exigir conservar la
-- referencia. La comprobación se limita a las FK históricas de profiles; las
-- demás siguen borrándose mediante sus cascadas al retirar Auth.
create function account_deletion_private.has_retained_references(p_owner uuid)
returns boolean language plpgsql stable security definer set search_path='' as $$
declare r record; found_reference boolean;
begin
  for r in select n.nspname schema_name,c.relname table_name,a.attname column_name
    from pg_constraint k join pg_class c on c.oid=k.conrelid join pg_namespace n on n.oid=c.relnamespace
    join pg_attribute a on a.attrelid=c.oid and a.attnum=k.conkey[1]
    where k.contype='f' and k.confrelid='public.profiles'::regclass and k.condeferrable and cardinality(k.conkey)=1
  loop
    execute format('select exists(select 1 from %I.%I where %I=$1)',r.schema_name,r.table_name,r.column_name)
      into found_reference using p_owner;
    if found_reference then return true; end if;
  end loop;
  return false;
end $$;

-- El borrado de una cuenta sin dependencias externas o compartidas es atómico.
-- Se preserva un recibo aleatorio sin el identificador de cuenta ni otros datos.
create function account_deletion_private.process_request(p_request uuid)
returns text language plpgsql security definer set search_path='' as $$
declare owner uuid; reason text; result account_deletion_private.requests; keep_history boolean; retired_time timestamptz; store_cleanup boolean;
begin
  select owner_id into owner from account_deletion_private.requests where id=p_request;
  if not found then raise exception 'account_deletion_request_missing' using errcode='22023'; end if;
  if owner is null then return 'completed'; end if;
  perform 1 from auth.users where id=owner for update;
  if not pg_try_advisory_xact_lock(hashtextextended('trainer-client:'||owner::text,0)) then return 'requested'; end if;
  perform 1 from public.profiles where id=owner for update;
  select * into result from account_deletion_private.requests where id=p_request for update;
  if result.state='completed' then return 'completed'; end if;
  if result.external_lease_until>clock_timestamp() then return 'review'; end if;
  if result.local_deleted_at is not null then
    if result.store_disposition='removed' then
      update account_deletion_private.requests set owner_id=null,state='completed',review_reason=null,completed_at=clock_timestamp(),store_disposition=null
        where id=p_request;
      return 'completed';
    end if;
    update account_deletion_private.requests set state='review',review_reason=case when result.store_disposition='shared' then 'store_shared' else 'store_billing' end
      where id=p_request;
    return 'review';
  end if;
  -- Recursos versionados bloqueados antes de verificar si tienen consumidores externos.
  perform trainer_private.catalog_lock_ids(array(
    select id from public.workout_templates where owner_user_id=owner
    union select id from public.exercises where created_by=owner
    union select id from trainer_private.programs where trainer_id=owner),true);
  perform 1 from public.workout_templates where owner_user_id=owner order by id for update;
  perform 1 from public.routines where created_by=owner order by id for update;
  perform 1 from public.exercises where created_by=owner order by id for update;
  perform 1 from trainer_private.programs where trainer_id=owner order by id for update;
  perform 1 from trainer_private.forms where trainer_id=owner order by id for update;
  perform 1 from trainer_private.assessments where trainer_id=owner order by id for update;
  reason:=account_deletion_private.review_reason(owner);
  if reason is distinct from 'administration' and not account_deletion_private.close_professional_service(owner) then
    return 'requested';
  end if;
  if reason='media' then
    begin
      if exists(select 1 from public.exercise_video_assets where created_by=owner and scope='client_technique') then
        update account_deletion_private.requests set media_prepared_at=clock_timestamp() where id=p_request;
        if not account_deletion_private.prepare_technique(owner) then
          update account_deletion_private.requests set state='review',review_reason='media' where id=p_request;
          return 'review';
        end if;
      end if;
      -- Eliminar primero lo personal y las versiones sin uso deja libre el
      -- medio que ya no es necesario. Un historial ajeno impide su retirada.
      perform account_deletion_private.remove_personal_data(owner,true);
      perform account_deletion_private.remove_unshared_catalog(owner);
      perform account_deletion_private.queue_private_media(owner);
      update account_deletion_private.requests set media_prepared_at=clock_timestamp() where id=p_request;
      reason:=account_deletion_private.review_reason(owner);
    exception when foreign_key_violation or check_violation or raise_exception or invalid_parameter_value then
      -- Una dependencia sin resolver mantiene íntegro el bloque de preparación.
      reason:='media';
    end;
  end if;
  keep_history:=coalesce(reason in ('professional','shared_content'),false);
  if reason is not null and not keep_history then
    update account_deletion_private.requests set state='review',review_reason=reason where id=p_request;
    return 'review';
  end if;
  begin
    store_cleanup:=exists(select 1 from public.revenuecat_access_settings where singleton and environment<>'DISABLED')
      or exists(select 1 from public.revenuecat_pro_state where user_id=owner)
      or exists(select 1 from public.revenuecat_processed_events where user_id=owner)
      or exists(select 1 from public.revenuecat_sync_attempts where user_id=owner);
    if exists(select 1 from public.revenuecat_pro_state where user_id=owner and (active or product_identifier is not null or last_price_amount is not null))
      or exists(select 1 from public.revenuecat_processed_events where user_id=owner) then
      insert into account_deletion_private.store_purchase_archive(request_id,purchase_snapshot,events)
        values(p_request,(select to_jsonb(s)-'user_id' from public.revenuecat_pro_state s where user_id=owner),
          coalesce((select jsonb_agg(to_jsonb(e)-'user_id' order by e.received_at,e.event_id) from public.revenuecat_processed_events e where user_id=owner),'[]'::jsonb));
    end if;
    perform account_deletion_private.remove_personal_data(owner,keep_history);
    perform account_deletion_private.remove_unshared_catalog(owner);
    insert into account_deletion_private.retired_identities(id) values(owner) returning retired_at into retired_time;
    perform account_deletion_private.remove_directory_identity(owner,retired_time);
    -- Se valida dentro del subbloque, para que cualquier referencia no
    -- resuelta restaure íntegramente los datos y mantenga la solicitud abierta.
    set constraints all deferred;
    delete from auth.users where id=owner;
    if exists(select 1 from public.profiles where id=owner) then
      raise exception 'La identidad no se ha eliminado';
    end if;
    delete from public.exercise_video_assets a where a.trainer_id=owner and a.created_by=owner and a.cleanup_state='deleted';
    keep_history:=account_deletion_private.has_retained_references(owner);
    if keep_history then
      insert into public.profiles(id,full_name,role,retired_at) values(owner,'Cuenta eliminada','free',retired_time);
      -- Los lectores de formularios, simulacros y vídeos comparten el
      -- contrato de acceso profesional incluso para una etapa terminada.
      -- Se conserva una proyección inactiva para que sus JOIN históricos
      -- devuelvan el resultado, sin ninguna concesión o permiso del titular.
      if exists(select 1 from public.trainer_client_relations where trainer_id=owner)
        or exists(select 1 from public.trainer_clients where trainer_id=owner) then
        insert into public.trainer_access(trainer_id,enabled,client_limit,last_reason,manual_enabled,manual_client_limit,manual_directory_enabled)
          values(owner,false,1,'Cuenta eliminada',false,1,false);
      end if;
    end if;
    set constraints all immediate;
    if store_cleanup then
      -- Auth ya no existe antes de solicitar el borrado en RevenueCat. Así
      -- el cliente no puede volver a activar el identificador con una sesión.
      update account_deletion_private.requests set local_deleted_at=retired_time,state='review',review_reason='store_billing',
        stripe_checked_order=null,stripe_renewal_checked_at=null,external_lease=null,external_lease_until=null,next_external_attempt=clock_timestamp()
        where id=p_request;
      return 'review';
    end if;
    update account_deletion_private.requests set owner_id=null,state='completed',review_reason=null,completed_at=clock_timestamp()
      ,local_deleted_at=retired_time,stripe_checked_order=null,stripe_renewal_checked_at=null,external_lease=null,external_lease_until=null
      where id=p_request;
    return 'completed';
  exception when foreign_key_violation or check_violation or raise_exception or invalid_parameter_value then
    -- El subbloque revierte cualquier borrado parcial. La solicitud sigue disponible.
    update account_deletion_private.requests set state='review',review_reason='data_integrity' where id=p_request;
    return 'review';
  end;
end $$;

create function account_deletion_private.process_pending()
returns integer language plpgsql security definer set search_path='' as $$
declare item record; processed integer:=0;
begin
  -- Un proceso a la vez; el orden de bloqueo es Auth y después solicitud.
  if not pg_try_advisory_xact_lock(18372640) then return 0; end if;
  for item in select id from account_deletion_private.requests where (state='requested'
      and requested_at<=clock_timestamp()-interval '2 minutes') or (state='review'
      and review_reason in ('billing','media','device_connection','store_billing') and next_external_attempt<=clock_timestamp()
      and (external_lease_until is null or external_lease_until<=clock_timestamp()))
      order by (state='requested') desc, requested_at limit 10 loop
    perform account_deletion_private.process_request(item.id);
    processed:=processed+1;
  end loop;
  return processed;
end $$;

-- La API de Storage se usa fuera de PostgreSQL. Solo se despachan archivos
-- privados con prefijo de la cuenta y ningún bloqueo comercial/profesional.
-- El procesador revalida el estado antes de dar por completada la eliminación.
create function public.claim_account_deletion_external_job(p_lease uuid)
returns jsonb language plpgsql security definer set search_path='' as $$
declare task account_deletion_private.requests; files jsonb; reason text; billing_order jsonb;
begin
  if p_lease is null then raise invalid_parameter_value; end if;
  select * into task from account_deletion_private.requests where state='review'
    and (review_reason in ('media','device_connection','store_billing') or (review_reason='billing' and exists(
      select 1 from commerce_private.orders o where o.owner_id=account_deletion_private.requests.owner_id
      and o.state not in ('expired','canceled') and (o.subscription_id is not null or o.session_id is not null)
      and (o.lease_until is null or o.lease_until<=clock_timestamp()) and o.id is distinct from account_deletion_private.requests.stripe_checked_order)))
    and next_external_attempt<=clock_timestamp()
    and (external_lease_until is null or external_lease_until<=clock_timestamp())
    order by requested_at limit 1 for update skip locked;
  if not found then return null; end if;
  reason:=account_deletion_private.review_reason(task.owner_id);
  if reason is distinct from task.review_reason then
    update account_deletion_private.requests set state='requested',review_reason=null,external_lease=null,external_lease_until=null where id=task.id;
    return null;
  end if;
  if reason='media' and task.media_prepared_at is not null then
    files:=account_deletion_private.claim_image(task.owner_id);
    if files is not null then
      update account_deletion_private.requests set external_lease=p_lease,external_lease_until=clock_timestamp()+interval '3 minutes' where id=task.id;
      return jsonb_build_object('id',task.id,'owner_id',task.owner_id,'kind','history_image','files','[]'::jsonb,'image',files);
    end if;
  end if;
  if reason='media' then
    select coalesce(jsonb_agg(jsonb_build_object('bucket',o.bucket_id,'path',o.name)),'[]'::jsonb) into files
      from (select bucket_id,name from storage.objects where bucket_id in ('profile-photos','exercise-images-private','trainer-directory')
        and split_part(name,'/',1)=task.owner_id::text
        and coalesce(is_versioned,false)=false and archived_at is null
        and (bucket_id in ('profile-photos','trainer-directory') or
          trainer_private.media_block_reason('image',bucket_id,name,null) is null)
        order by bucket_id,name limit 20) o;
    if jsonb_array_length(files)=0 then
      update account_deletion_private.requests set next_external_attempt=clock_timestamp()+interval '1 day' where id=task.id;
      return null;
    end if;
  elsif reason='billing' then
    select jsonb_build_object('order_id',o.id,'customer_id',c.customer_id,
      'subscription_id',o.subscription_id,'session_id',o.session_id,'account_id',s.account_id)
      into billing_order from commerce_private.orders o join commerce_private.customers c on c.owner_id=o.owner_id
      cross join commerce_private.settings s where o.owner_id=task.owner_id and o.state not in ('expired','canceled')
      and (o.subscription_id is not null or o.session_id is not null) and c.customer_id is not null and s.singleton
      and (o.lease_until is null or o.lease_until<=clock_timestamp()) and o.id is distinct from task.stripe_checked_order
      for update of o skip locked;
    if billing_order is null then return null; end if;
    update commerce_private.orders set lease=p_lease,lease_until=clock_timestamp()+interval '3 minutes' where id=(billing_order->>'order_id')::uuid;
  elsif reason='device_connection' and not exists(select 1 from device_private.garmin_connections where owner_id=task.owner_id
      and status in ('disconnecting','revocation_pending')) then
    update account_deletion_private.requests set next_external_attempt=clock_timestamp()+interval '1 day' where id=task.id;
    return null;
  end if;
  update account_deletion_private.requests set external_lease=p_lease,external_lease_until=clock_timestamp()+interval '3 minutes' where id=task.id;
  return jsonb_build_object('id',task.id,'owner_id',task.owner_id,'kind',reason,'files',coalesce(files,'[]'::jsonb),'billing_order',billing_order);
end $$;

create function public.record_account_deletion_store_check(p_id uuid,p_lease uuid,p_disposition text)
returns boolean language plpgsql security definer set search_path='' as $$
begin
  if p_disposition is null or p_disposition not in ('removed','shared') then raise invalid_parameter_value; end if;
  update account_deletion_private.requests set store_disposition=p_disposition
    where id=p_id and external_lease=p_lease and external_lease_until>clock_timestamp()
      and review_reason='store_billing' and local_deleted_at is not null;
  if not found then raise exception 'account_deletion_stale_lease' using errcode='40001'; end if;
  return true;
end $$;

-- La confirmación comercial no borra recibos ni puede completar por sí sola
-- la solicitud. Se revisa periódicamente hasta cerrar el expediente.
create function public.record_account_deletion_stripe_check(p_id uuid,p_lease uuid,p_order uuid)
returns boolean language plpgsql security definer set search_path='' as $$
begin
  update account_deletion_private.requests r set stripe_renewal_checked_at=clock_timestamp(),stripe_checked_order=p_order
    where r.id=p_id and r.external_lease=p_lease and r.external_lease_until>clock_timestamp()
      and r.review_reason='billing' and exists(select 1 from commerce_private.orders o where o.id=p_order and o.owner_id=r.owner_id
        and o.lease=p_lease and o.lease_until>clock_timestamp());
  if not found then raise exception 'account_deletion_stale_lease' using errcode='40001'; end if;
  return true;
end $$;

create function public.finish_account_deletion_external_job(p_id uuid,p_lease uuid)
returns text language plpgsql security definer set search_path='' as $$
declare current_owner uuid;
begin
  select owner_id into current_owner from account_deletion_private.requests where id=p_id;
  if current_owner is null then return 'completed'; end if;
  perform 1 from auth.users where id=current_owner for update;
  update account_deletion_private.requests set external_lease=null,external_lease_until=null,
    next_external_attempt=case when stripe_renewal_checked_at is not null
      and stripe_renewal_checked_at>clock_timestamp()-interval '3 minutes' then clock_timestamp()+interval '1 hour'
      else clock_timestamp()+interval '5 minutes' end
    where id=p_id and external_lease=p_lease and external_lease_until>clock_timestamp();
  if not found then raise exception 'account_deletion_stale_lease' using errcode='40001'; end if;
  update commerce_private.orders set lease=null,lease_until=null where owner_id=current_owner and lease=p_lease;
  return account_deletion_private.process_request(p_id);
end $$;

create function public.process_account_deletion_requests()
returns integer language sql security definer set search_path='' as $$
  select account_deletion_private.process_pending();
$$;

create function public.consume_account_deletion_dispatch_ticket(p_ticket text)
returns boolean language plpgsql security definer set search_path='' as $$
declare consumed boolean;
begin
  if p_ticket is null or p_ticket !~ '^[A-Za-z0-9_-]{43}$' then return false; end if;
  update account_deletion_private.worker_settings set ticket_used=true
    where singleton and enabled and not ticket_used and ticket_expires_at>clock_timestamp()
      and ticket_hash=encode(sha256(convert_to(p_ticket,'UTF8')),'hex') returning true into consumed;
  return coalesce(consumed,false);
end $$;

-- Cron solo recibe una capacidad efímera y el JWT público ya utilizado por
-- los otros trabajadores Dev. Nunca se persiste la clave de servicio en pg_net.
create function account_deletion_private.dispatch_dev()
returns bigint language plpgsql security definer set search_path='' as $$
declare ticket text; public_jwt text;
begin
  perform 1 from account_deletion_private.worker_settings where singleton and enabled for update;
  if not found then return null; end if;
  if exists(select 1 from account_deletion_private.worker_settings where singleton and not ticket_used and ticket_expires_at>clock_timestamp()) then return null; end if;
  if not exists(select 1 from account_deletion_private.requests where (state='requested' and requested_at<=clock_timestamp()-interval '2 minutes')
    or (state='review' and review_reason in ('media','device_connection','store_billing','billing') and next_external_attempt<=clock_timestamp()
      and (external_lease_until is null or external_lease_until<=clock_timestamp()))) then return null; end if;
  select decrypted_secret into public_jwt from vault.decrypted_secrets where name='student_push_dev_public_jwt';
  if public_jwt is null then return null; end if;
  ticket:=rtrim(translate(encode(extensions.gen_random_bytes(32),'base64'),'+/','-_'),'=');
  update account_deletion_private.worker_settings set ticket_hash=encode(sha256(convert_to(ticket,'UTF8')),'hex'),
    ticket_expires_at=clock_timestamp()+interval '55 seconds',ticket_used=false where singleton;
  return net.http_post(url:='https://sxbxfjqgoddzhtcyhalw.supabase.co/functions/v1/account-deletion-worker',
    headers:=jsonb_build_object('Content-Type','application/json','Authorization','Bearer '||public_jwt,'X-EntrenaOP-Deletion-Ticket',ticket),body:='{}'::jsonb,timeout_milliseconds:=55000);
end $$;

create function public.admin_list_account_deletion_requests()
returns jsonb language plpgsql stable security definer set search_path='' as $$
begin
  if not public.can_manage_pro_accounts() then raise exception 'forbidden' using errcode='42501'; end if;
  return coalesce((select jsonb_agg(to_jsonb(r) order by r.requested_at) from (
    select q.id,q.state,q.requested_at,q.review_reason,coalesce(u.email,'Identidad de Auth retirada') as email from account_deletion_private.requests q
      left join auth.users u on u.id=q.owner_id where q.state<>'completed' order by q.requested_at limit 100
  ) r),'[]'::jsonb);
end $$;

create function public.admin_retry_account_deletion(p_id uuid)
returns text language plpgsql security definer set search_path='' as $$
begin
  if not public.can_manage_pro_accounts() then raise exception 'forbidden' using errcode='42501'; end if;
  if not exists(select 1 from account_deletion_private.requests where id=p_id and state='review') then
    raise exception 'account_deletion_request_not_reviewable' using errcode='22023';
  end if;
  -- El administrador solo reevalúa una solicitud iniciada por su titular.
  update account_deletion_private.requests set store_disposition=null,review_reason='store_billing',next_external_attempt=clock_timestamp()
    where id=p_id and review_reason='store_shared' and local_deleted_at is not null;
  return account_deletion_private.process_request(p_id);
end $$;

revoke all on all functions in schema account_deletion_private from public, anon, authenticated, service_role;
revoke all on function public.request_my_account_deletion(uuid,text),public.get_my_account_deletion(uuid),
  public.admin_list_account_deletion_requests(),public.admin_retry_account_deletion(uuid) from public,anon,authenticated,service_role;
grant execute on function public.request_my_account_deletion(uuid,text),public.get_my_account_deletion(uuid),
  public.admin_list_account_deletion_requests(),public.admin_retry_account_deletion(uuid) to authenticated;
revoke all on function public.get_account_deletion_receipt(uuid) from public,anon,authenticated,service_role;
grant execute on function public.get_account_deletion_receipt(uuid) to anon,authenticated;
revoke all on function public.claim_account_deletion_external_job(uuid),public.finish_account_deletion_external_job(uuid,uuid),
  public.process_account_deletion_requests(),public.consume_account_deletion_dispatch_ticket(text),
  public.record_account_deletion_stripe_check(uuid,uuid,uuid),public.record_account_deletion_store_check(uuid,uuid,text) from public,anon,authenticated,service_role;
grant execute on function public.claim_account_deletion_external_job(uuid),public.finish_account_deletion_external_job(uuid,uuid),
  public.process_account_deletion_requests(),public.consume_account_deletion_dispatch_ticket(text),
  public.record_account_deletion_stripe_check(uuid,uuid,uuid),public.record_account_deletion_store_check(uuid,uuid,text) to service_role;

-- La activación del procesador periódico se realiza operacionalmente en Dev,
-- después de validar la migración y el contrato transaccional.
