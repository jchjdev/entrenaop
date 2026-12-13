begin;

-- Una ficha de app pasa a mostrarse sin cuenta solo tras elegir este alcance.
-- Los lectores anteriores siguen viendo el ámbito «app» y no reciben el contacto
-- si usan el catálogo de invitados.
alter table directory_private.profiles
  add column app_guest_consent_version smallint,
  add constraint directory_app_guest_scope check (
    app_guest_consent_version is null or
    (visibility='app' and app_guest_consent_version=1)
  );
alter table directory_private.publication_acceptances
  add column app_guest_consent_version smallint,
  add constraint directory_acceptance_app_guest_scope check (
    app_guest_consent_version is null or
    (visibility='app' and app_guest_consent_version=1)
  );

create function directory_private.app_guest_eligible(p_trainer uuid)
returns boolean language sql stable security definer set search_path='' as $$
  select directory_private.commercial_eligible(p_trainer)
    or directory_private.manual_eligible(p_trainer);
$$;

create function directory_private.can_read_guest(p_id uuid)
returns boolean language sql stable security definer set search_path='' as $$
  select directory_private.can_read(p_id,true) or exists (
    select 1 from directory_private.profiles p
    where p.id=p_id and p.visibility='app' and p.app_guest_consent_version=1
      and p.published and not p.suspended and p.consent_version=2
      and directory_private.app_guest_eligible(p.trainer_id)
      and exists(select 1 from public.trainer_access a
        where a.trainer_id=p.trainer_id and a.enabled and not a.suspended)
      and (select enabled from directory_private.settings where singleton)
  );
$$;

create function directory_private.guest_profile_json(p directory_private.profiles)
returns jsonb language sql stable security definer set search_path='' as $$
  select jsonb_build_object(
    'id',p.id,'name',p.name,'description',p.description,
    'specialties',p.specialties,'specialty_ids',p.specialty_ids,
    'services',p.services,'mode',p.mode,'city',p.city,
    'province_code',p.province_code,'island',p.island,
    'visibility',p.visibility,'photo_path',p.photo_path,'price',p.price,
    'app_guest_consent_version',p.app_guest_consent_version,
    'accepting',p.accepting,'email','','website','','whatsapp','',
    'app_contact_enabled',p.app_contact_enabled and s.contact_enabled,
    'contact_available',p.accepting and (
      (p.app_contact_enabled and s.contact_enabled)
      or p.email<>'' or p.website<>'' or p.whatsapp<>''
    )
  ) from directory_private.settings s where s.singleton;
$$;

do $migration$
declare source text; anchor text;
begin
  source:=pg_get_functiondef('directory_private.save(uuid,integer,jsonb,boolean,boolean)'::regprocedure);
  foreach anchor in array array[
    'v_visibility text; accepted boolean;',
    $a$v_visibility:=p_data->>'visibility';$a$,
    'then raise insufficient_privilege;end if;',
    'visibility,photo_path,email',
    'v_visibility,photo,',
    'visibility=excluded.visibility,photo_path',
    '(profile_id,profile_revision,consent_version,visibility,accepted_at)',
    'values(p.id,p.revision,p.consent_version,p.visibility,p.consent_at)'
  ] loop
    if strpos(source,anchor)=0 then raise exception 'Revisar el guardado del directorio: %',anchor; end if;
  end loop;
  source:=replace(source,'v_visibility text; accepted boolean;',
    'v_visibility text; accepted boolean; guest_version smallint;');
  source:=replace(source,$a$v_visibility:=p_data->>'visibility';$a$,$p$
    v_visibility:=p_data->>'visibility';
    if p_data ? 'app_guest_consent_version' then
      if v_visibility is distinct from 'app'
        or p_data->'app_guest_consent_version' is distinct from '1'::jsonb then
        raise invalid_parameter_value;
      end if;
      guest_version:=1;
      if p_published and not directory_private.app_guest_eligible(p_expected_owner) then
        raise exception 'directory_guest_access_required' using errcode='42501';
      end if;
    end if;$p$);
  anchor:=$a$if p_published and v_visibility='web' and not directory_private.commercial_eligible(p_expected_owner)
    then raise insufficient_privilege;end if;$a$;
  if strpos(source,anchor)=0 then raise exception 'Revisar el permiso para aparecer en la web'; end if;
  source:=replace(source,anchor,$p$if p_published and v_visibility='web' and not directory_private.commercial_eligible(p_expected_owner)
    then raise exception 'directory_web_access_required' using errcode='42501';end if;$p$);
  source:=replace(source,'visibility,photo_path,email','visibility,app_guest_consent_version,photo_path,email');
  source:=replace(source,'v_visibility,photo,','v_visibility,guest_version,photo,');
  source:=replace(source,'visibility=excluded.visibility,photo_path',
    'visibility=excluded.visibility,app_guest_consent_version=excluded.app_guest_consent_version,photo_path');
  source:=replace(source,'(profile_id,profile_revision,consent_version,visibility,accepted_at)',
    '(profile_id,profile_revision,consent_version,visibility,accepted_at,app_guest_consent_version)');
  source:=replace(source,'values(p.id,p.revision,p.consent_version,p.visibility,p.consent_at)',
    'values(p.id,p.revision,p.consent_version,p.visibility,p.consent_at,p.app_guest_consent_version)');
  execute source;

  source:=pg_get_functiondef('directory_private.profile_json(directory_private.profiles)'::regprocedure);
  anchor:=$a$'visibility',p.visibility,$a$;
  if strpos(source,anchor)=0 then raise exception 'Revisar el JSON del directorio'; end if;
  execute replace(source,anchor,$p$'visibility',p.visibility,'app_guest_consent_version',p.app_guest_consent_version,$p$);

  source:=pg_get_functiondef('directory_private.own(uuid)'::regprocedure);
  anchor:=$a$'web_allowed',directory_private.commercial_eligible(p_expected_owner)$a$;
  if strpos(source,anchor)=0 then raise exception 'Revisar el estado de publicación del directorio'; end if;
  execute replace(source,anchor,$p$'web_allowed',directory_private.commercial_eligible(p_expected_owner),
    'app_guest_allowed',directory_private.app_guest_eligible(p_expected_owner)$p$);

  -- Un solo buscador aplica las mismas reglas de texto, especialidades y cursor.
  source:=pg_get_functiondef('directory_private.search_with_specialties(text,text,text,boolean,uuid,boolean,text[])'::regprocedure);
  foreach anchor in array array[
    'directory_private.search_with_specialties(', 'p_specialty_ids text[])',
    'where directory_private.can_read(p.id,p_web_only)',
    'jsonb_agg(directory_private.profile_json(p) order by p.id)'
  ] loop
    if strpos(source,anchor)=0 then raise exception 'Revisar la búsqueda del directorio: %',anchor; end if;
  end loop;
  source:=replace(source,'directory_private.search_with_specialties(','directory_private.search_catalog(');
  source:=replace(source,'p_specialty_ids text[])','p_specialty_ids text[], p_guest_app boolean)');
  source:=replace(source,'where directory_private.can_read(p.id,p_web_only)',
    'where (case when p_guest_app then directory_private.can_read_guest(p.id) else directory_private.can_read(p.id,p_web_only) end)');
  source:=replace(source,'jsonb_agg(directory_private.profile_json(p) order by p.id)',
    'jsonb_agg((case when p_guest_app then directory_private.guest_profile_json(p) else directory_private.profile_json(p) end) order by p.id)');
  execute source;
end $migration$;

create or replace function directory_private.search_with_specialties(p_query text,p_mode text,p_city text,p_favorites boolean,
  p_after uuid,p_web_only boolean,p_specialty_ids text[]) returns jsonb
language sql stable security definer set search_path='' as $$
  select directory_private.search_catalog(p_query,p_mode,p_city,p_favorites,p_after,p_web_only,p_specialty_ids,false);
$$;

create function public.directory_guest_search(
  p_query text default '',p_mode text default null,p_city text default '',
  p_after uuid default null,p_specialty_ids text[] default '{}'
) returns jsonb language sql stable security definer set search_path='' as $$
  select directory_private.search_catalog(p_query,p_mode,p_city,false,p_after,false,p_specialty_ids,true);
$$;

create function public.directory_guest_profile(p_id uuid)
returns jsonb language plpgsql stable security definer set search_path='' as $$
begin
  if not directory_private.can_read_guest(p_id) then raise insufficient_privilege; end if;
  return (select directory_private.guest_profile_json(p)
    from directory_private.profiles p where p.id=p_id);
end $$;

create or replace function directory_private.photo_read(p_path text) returns boolean
language sql stable security definer set search_path='' as $$
  select exists(select 1 from directory_private.profiles p where p.photo_path=p_path
    and (directory_private.can_read(p.id,false) or directory_private.can_read_guest(p.id)))
  or (directory_private.member() and (split_part(p_path,'/',1)=auth.uid()::text or public.can_manage_pro_accounts()));
$$;

revoke all on function directory_private.app_guest_eligible(uuid),directory_private.can_read_guest(uuid),
  directory_private.guest_profile_json(directory_private.profiles),
  directory_private.search_catalog(text,text,text,boolean,uuid,boolean,text[],boolean)
  from public,anon,authenticated,service_role;
revoke all on function public.directory_guest_search(text,text,text,uuid,text[]),
  public.directory_guest_profile(uuid) from public,anon,authenticated,service_role;
grant execute on function public.directory_guest_search(text,text,text,uuid,text[]),
  public.directory_guest_profile(uuid) to anon,authenticated;
commit;
