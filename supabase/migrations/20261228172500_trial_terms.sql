-- Solo condiciones de prueba. No autoriza pagos, acceso ni datos de salud.
create table profile_private.trial_terms (
  owner_id uuid not null references auth.users(id) on delete cascade,
  version text not null,
  accepted_at timestamptz not null default clock_timestamp(),
  primary key(owner_id,version)
);
alter table profile_private.trial_terms enable row level security;
revoke all on profile_private.trial_terms from public,anon,authenticated,service_role;

create function profile_private.my_trial_terms(p_expected_user uuid,p_version text,p_accept boolean)
returns timestamptz language plpgsql security definer set search_path='' as $$
declare actor uuid:=auth.uid();
begin
  if actor is null or actor is distinct from p_expected_user
    or not exists(select 1 from auth.sessions s join auth.users u on u.id=s.user_id
      where s.user_id=actor and s.id::text=auth.jwt()->>'session_id'
      and (s.not_after is null or s.not_after>clock_timestamp())
      and u.deleted_at is null and not coalesce(u.is_anonymous,false))
    or (exists(select 1 from auth.mfa_factors f where f.user_id=actor and f.status='verified')
      and ((auth.jwt()->>'aal') is distinct from 'aal2' or not exists(select 1 from auth.sessions s
        where s.user_id=actor and s.id::text=auth.jwt()->>'session_id' and s.aal='aal2'))) then
    raise insufficient_privilege;
  end if;
  if p_version is distinct from 'pruebas-2026-12-28-v1' or p_accept is null then
    raise invalid_parameter_value;
  end if;
  if p_accept then
    if exists(select 1 from account_deletion_private.requests where owner_id=actor) then
      raise insufficient_privilege;
    end if;
    insert into profile_private.trial_terms(owner_id,version) values(actor,p_version)
    on conflict do nothing;
  end if;
  return (select accepted_at from profile_private.trial_terms where owner_id=actor and version=p_version);
end $$;
revoke all on function profile_private.my_trial_terms(uuid,text,boolean) from public,anon,authenticated;
grant execute on function profile_private.my_trial_terms(uuid,text,boolean) to authenticated;
create function public.my_trial_terms(p_expected_user uuid,p_version text,p_accept boolean)
returns timestamptz language sql security invoker set search_path='' as $$
  select profile_private.my_trial_terms(p_expected_user,p_version,p_accept);
$$;
revoke all on function public.my_trial_terms(uuid,text,boolean) from public,anon,authenticated;
grant execute on function public.my_trial_terms(uuid,text,boolean) to authenticated;
