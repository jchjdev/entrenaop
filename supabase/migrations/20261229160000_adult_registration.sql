-- No exigir una fecha ni revalidar datos históricos al editar otros campos.
-- AFTER comprueba el resultado de un upsert, incluso si termina en UPDATE.
create function profile_private.check_profile_age()
returns trigger language plpgsql security invoker set search_path = '' as $$
declare
  today date := (statement_timestamp() at time zone 'Europe/Madrid')::date;
begin
  if new.fecha_nacimiento is null then return new; end if;
  if tg_op = 'UPDATE' and new.fecha_nacimiento is not distinct from old.fecha_nacimiento then
    return new;
  end if;
  if new.fecha_nacimiento > (today - interval '18 years')::date
     or new.fecha_nacimiento <= (today - interval '121 years')::date then
    raise exception using errcode = '23514', message = 'profile_age_out_of_range';
  end if;
  return new;
end;
$$;
revoke all on function profile_private.check_profile_age()
  from public, anon, authenticated, service_role;
create trigger check_profile_age
  after insert or update of fecha_nacimiento on public.profiles
  for each row execute function profile_private.check_profile_age();

-- Definir la función no activa el hook. Conectarla a Before User Created
-- únicamente tras actualizar deportista, Trainer y las altas de prueba.
-- Es una declaración en el alta, no una prueba de edad ni un permiso.
create function public.before_user_created_adult(event jsonb)
returns jsonb language sql immutable security invoker set search_path = '' as $$
  select case when event #> '{user,user_metadata,adult_confirmed}' = 'true'::jsonb
    then '{}'::jsonb
    else '{"error":{"http_code":403,"message":"adult_confirmation_required"}}'::jsonb
  end;
$$;
revoke all on function public.before_user_created_adult(jsonb)
  from public, anon, authenticated, service_role;
grant execute on function public.before_user_created_adult(jsonb) to supabase_auth_admin;
