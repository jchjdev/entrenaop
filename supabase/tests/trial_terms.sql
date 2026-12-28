begin;
do $$
declare a uuid:=gen_random_uuid(); b uuid:=gen_random_uuid(); sid uuid:=gen_random_uuid();
  v text:='pruebas-2026-12-28-v1'; stamp timestamptz;
begin
  if has_function_privilege('anon','public.my_trial_terms(uuid,text,boolean)','execute')
    or has_table_privilege('authenticated','profile_private.trial_terms','select,insert,update,delete')
    then raise exception 'Permisos excesivos'; end if;
  insert into auth.users(id,email) values(a,a||'@terms.invalid'),(b,b||'@terms.invalid');
  insert into auth.sessions(id,user_id,aal) values(sid,a,'aal1');
  perform set_config('request.jwt.claims',jsonb_build_object('sub',a,'session_id',sid,'aal','aal1')::text,true);
  set local role authenticated;
  if public.my_trial_terms(a,v,false) is not null then raise exception 'Lectura acepta'; end if;
  begin perform public.my_trial_terms(b,v,true); raise exception 'Aceptación ajena';
    exception when insufficient_privilege then null;end;
  begin perform public.my_trial_terms(a,'otra',true); raise exception 'Versión desconocida';
    exception when invalid_parameter_value then null;end;
  stamp:=public.my_trial_terms(a,v,true);
  if stamp is null or stamp is distinct from public.my_trial_terms(a,v,true)
     or stamp is distinct from public.my_trial_terms(a,v,false) then raise exception 'Fecha incorrecta';end if;
  reset role;
  insert into account_deletion_private.requests(owner_id) values(a);
  begin perform public.my_trial_terms(a,v,true); raise exception 'Aceptación durante baja';
    exception when insufficient_privilege then null;end;
  delete from account_deletion_private.requests where owner_id=a;
  insert into auth.mfa_factors(id,user_id,factor_type,status,created_at,updated_at)
    values(gen_random_uuid(),a,'totp','verified',now(),now());
  begin perform public.my_trial_terms(a,v,true); raise exception 'Falta segundo factor';
    exception when insufficient_privilege then null;end;
  update auth.sessions set aal='aal2' where id=sid;
  perform set_config('request.jwt.claims',jsonb_build_object('sub',a,'session_id',sid,'aal','aal2')::text,true);
  if stamp is distinct from public.my_trial_terms(a,v,false) then raise exception 'Segundo factor';end if;
  delete from auth.sessions where id=sid;
  begin perform public.my_trial_terms(a,v,false); raise exception 'Sesión caducada';
    exception when insufficient_privilege then null;end;
  delete from auth.users where id=a;
  if exists(select 1 from profile_private.trial_terms where owner_id in(a,b)) then raise exception 'Datos residuales';end if;
end $$;
rollback;
