begin;
set local statement_timeout='30s';
do $$
declare
  coach uuid:=gen_random_uuid(); member uuid:=gen_random_uuid();
  photo text:=coach||'/11111111-1111-4111-8111-111111111111.jpg';
  marker text:='Preparador invitado '||left(gen_random_uuid()::text,8);
  payload jsonb; result jsonb; saved_profile_id uuid; revision integer;
begin
  if has_table_privilege('anon','directory_private.profiles','SELECT')
    or has_function_privilege('anon','public.directory_save(uuid,integer,jsonb,boolean,boolean)','EXECUTE') then
    raise exception 'Se concedió acceso directo a la edición o al contenido privado.';
  end if;
  update directory_private.settings set enabled=true, contact_enabled=true where singleton;
  update public.trainer_access_settings set manual_access_enabled=true where singleton;
  insert into auth.users(id,email,email_confirmed_at) values
    (coach,coach||'@guest-directory.invalid',now()),
    (member,member||'@guest-directory.invalid',now());
  insert into auth.mfa_factors(id,user_id,factor_type,status,created_at,updated_at)
    values(gen_random_uuid(),coach,'totp','verified',now(),now());
  insert into public.trainer_access(
    trainer_id,enabled,client_limit,manual_enabled,manual_client_limit,manual_directory_enabled,last_reason
  ) values (coach,true,5,true,5,true,'Prueba transaccional de fichas de invitado');
  insert into storage.objects(bucket_id,name) values('trainer-directory',photo);
  payload:=jsonb_build_object(
    'name',marker,'description','Preparación de carrera','specialties',array['Carrera'],
    'services',array['Plan individual'],'mode','online','city','','visibility','app',
    'photo_path',photo,'email','coach@guest-directory.invalid','website','https://example.test',
    'whatsapp','34123456789','price','','accepting',true,'app_contact_enabled',true,
    'consent_version',2
  );
  perform set_config('request.jwt.claim.sub',coach::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',coach,'role','authenticated','aal','aal2')::text,true);
  set local role authenticated;
  result:=public.directory_own(coach);
  if result->>'app_guest_allowed' is distinct from 'true'
      or result->>'web_allowed' is distinct from 'false' then
    raise exception 'La ficha regalada debe permitir invitados en la app y conservar el permiso web.';
  end if;
  result:=public.directory_save(coach,0,payload,true,true);
  saved_profile_id:=(result->'profile'->>'id')::uuid;
  revision:=(result->>'revision')::integer;
  if (public.directory_guest_search(p_query=>marker)->'items') is distinct from '[]'::jsonb then
    raise exception 'Se expuso una ficha existente sin elegir el alcance.';
  end if;
  begin
    perform public.directory_save(coach,revision,payload||'{"app_guest_consent_version":1}',true,false);
    raise exception 'Se amplió el alcance sin aceptación.';
  exception when insufficient_privilege then null;end;
  begin
    perform public.directory_save(coach,revision,payload||'{"visibility":"web"}',true,true);
    raise exception 'La habilitación de ficha en app permite publicar en web.';
  exception when insufficient_privilege then
    if sqlerrm<>'directory_web_access_required' then raise; end if;
  end;
  result:=public.directory_save(coach,revision,payload||'{"app_guest_consent_version":1}',true,true);
  revision:=(result->>'revision')::integer;
  if (result->'profile'->>'app_guest_consent_version') is distinct from '1' then
    raise exception 'El propietario no recupera la opción guardada.';
  end if;
  reset role;
  if not exists (select 1 from directory_private.publication_acceptances
    where publication_acceptances.profile_id=saved_profile_id
      and profile_revision=revision and app_guest_consent_version=1) then
    raise exception 'Falta el alcance de invitado en la aceptación.';
  end if;
  perform set_config('request.jwt.claim.sub','',true);
  perform set_config('request.jwt.claims','{"role":"anon"}',true);
  perform set_config('storage.operation','object.get_authenticated',true);
  set local role anon;
  result:=public.directory_guest_search(p_query=>marker,p_specialty_ids=>array['running'])->'items';
  if jsonb_array_length(result)<>1 or result->0->>'id' is distinct from saved_profile_id::text then
    raise exception 'La ficha de invitado no aparece al buscar por texto y especialidad.';
  end if;
  if (result->0->>'email',result->0->>'whatsapp',result->0->>'website') is distinct from (''::text,''::text,''::text)
    or (public.directory_guest_profile(saved_profile_id)->>'contact_available') is distinct from 'true'
    or public.directory_guest_profile(saved_profile_id) is distinct from result->0
    or not exists(select 1 from storage.objects where bucket_id='trainer-directory' and name=photo) then
    raise exception 'La ficha de invitado contiene contactos o carece de información pública.';
  end if;
  if (public.directory_search(p_query=>marker)->'items') is distinct from '[]'::jsonb
    or (public.directory_search(p_query=>marker,p_web_only=>false)->'items') is distinct from '[]'::jsonb then
    raise exception 'La ficha apareció en el catálogo web o anterior.';
  end if;
  begin perform public.directory_profile(saved_profile_id,true);
    raise exception 'La ficha se puede abrir en la web.';
  exception when insufficient_privilege then null;end;
  reset role;

  perform set_config('request.jwt.claim.sub',member::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',member,'role','authenticated','aal','aal1')::text,true);
  set local role authenticated;
  if (public.directory_profile(saved_profile_id,false)->>'email') is distinct from 'coach@guest-directory.invalid' then
    raise exception 'Una cuenta verificada perdió los datos de contacto.';
  end if;
  reset role;
  update public.trainer_access set manual_valid_until=now()-interval '1 second' where trainer_id=coach;
  if directory_private.can_read_guest(saved_profile_id) then raise exception 'La ficha sigue visible con el acceso vencido.'; end if;
  update public.trainer_access set manual_valid_until=null where trainer_id=coach;
  update directory_private.profiles set suspended=true where id=saved_profile_id;
  if directory_private.can_read_guest(saved_profile_id) then raise exception 'La ficha suspendida sigue visible.'; end if;
  update directory_private.profiles set suspended=false where id=saved_profile_id;

  perform set_config('request.jwt.claim.sub',coach::text,true);
  perform set_config('request.jwt.claims',jsonb_build_object('sub',coach,'role','authenticated','aal','aal2')::text,true);
  set local role authenticated;
  perform public.directory_save(coach,revision,payload,true,true);
  reset role;
  perform set_config('request.jwt.claim.sub','',true);
  perform set_config('request.jwt.claims','{"role":"anon"}',true);
  set local role anon;
  if (public.directory_guest_search(p_query=>marker)->'items') is distinct from '[]'::jsonb
    or exists(select 1 from storage.objects where bucket_id='trainer-directory' and name=photo) then
    raise exception 'Retirar la opción conservó el acceso a la ficha o a la foto.';
  end if;
end $$;
rollback;
