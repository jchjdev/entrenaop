begin;

do $$
declare
  role_name text;
begin
  foreach role_name in array array['anon','authenticated','service_role'] loop
    if has_function_privilege(role_name,'public.before_user_created_adult(jsonb)','execute')
       or has_function_privilege(role_name,'profile_private.check_profile_age()','execute') then
      raise exception 'Acceso imprevisto de %', role_name;
    end if;
  end loop;
end;
$$;

set local role supabase_auth_admin;
do $$
declare
  payload jsonb;
begin
  foreach payload in array array[
    '{}'::jsonb,
    '{"user":{"app_metadata":{"adult_confirmed":true}}}'::jsonb,
    '{"user":{"user_metadata":{"adult_confirmed":false}}}'::jsonb,
    '{"user":{"user_metadata":{"adult_confirmed":"true"}}}'::jsonb,
    '{"user":{"user_metadata":{"adult_confirmed":null}}}'::jsonb
  ] loop
    if public.before_user_created_adult(payload) is distinct from
       '{"error":{"http_code":403,"message":"adult_confirmation_required"}}'::jsonb then
      raise exception 'Se aceptó un alta sin declaración válida';
    end if;
  end loop;
  if public.before_user_created_adult('{"user":{"user_metadata":{"adult_confirmed":true}}}')
     is distinct from '{}'::jsonb then
    raise exception 'Se rechazó la declaración válida';
  end if;
end;
$$;
reset role;

-- Simular una fecha antigua fuera de rango sin deshabilitar controles.
create temporary table legacy_profile (fecha_nacimiento date, full_name text);
insert into legacy_profile values (current_date, 'Prueba');
create trigger check_profile_age
  after insert or update of fecha_nacimiento on legacy_profile
  for each row execute function profile_private.check_profile_age();
update legacy_profile set fecha_nacimiento = fecha_nacimiento, full_name = 'Cambio';
update legacy_profile set fecha_nacimiento = null;

do $$
declare
  owner uuid := gen_random_uuid();
  today date := (statement_timestamp() at time zone 'Europe/Madrid')::date;
  cutoff date := (today - interval '18 years')::date;
  oldest_excluded date := (today - interval '121 years')::date;
  invalid_date date;
begin
  begin
    insert into legacy_profile values (cutoff + 1, 'Prueba');
    raise exception 'Alta con edad inválida';
  exception when check_violation then
    if sqlerrm <> 'profile_age_out_of_range' then raise; end if;
  end;
  insert into auth.users (id, email) values (owner, owner::text || '@example.com');
  update public.profiles set fecha_nacimiento = cutoff where id = owner;
  if not found then raise exception 'No se creó el perfil'; end if;
  update public.profiles set fecha_nacimiento = oldest_excluded + 1 where id = owner;
  foreach invalid_date in array array[
    cutoff + 1, today + 1, oldest_excluded, 'infinity'::date, '-infinity'::date
  ] loop
    begin
      update public.profiles set fecha_nacimiento = invalid_date where id = owner;
      raise exception 'Se aceptó la fecha %', invalid_date;
    exception when check_violation then
      if sqlerrm <> 'profile_age_out_of_range' then raise; end if;
    end;
  end loop;
  update public.profiles set fecha_nacimiento = null where id = owner;
  delete from auth.users where id = owner;
  if exists (select from public.profiles where id = owner) then
    raise exception 'La baja dejó un perfil';
  end if;
end;
$$;

rollback;
