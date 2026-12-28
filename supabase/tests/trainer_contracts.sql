begin;
set local statement_timeout='30s';
do $$
declare owner uuid:=gen_random_uuid();other uuid:=gen_random_uuid();pupil uuid:=gen_random_uuid();
 offer uuid:='9d50b521-de26-48b0-8da7-d1fd3e85a660';order_id uuid;again uuid;j jsonb;token uuid;catalog_count integer; sid uuid:=gen_random_uuid(); first_reply jsonb;
begin
 insert into auth.users(id,email,email_confirmed_at) values(owner,owner||'@commerce.invalid',now()),(other,other||'@commerce.invalid',now()),(pupil,pupil||'@commerce.invalid',now());
 insert into auth.mfa_factors(id,user_id,factor_type,status,created_at,updated_at)
 values(gen_random_uuid(),owner,'totp','verified',now(),now());
 insert into auth.sessions(id,user_id,aal) values(sid,owner,'aal2');
 update commerce_private.settings set enabled=true;
 select count(*) into catalog_count from commerce_private.offers where active;
 perform set_config('request.jwt.claim.sub',owner::text,true);
 perform set_config('request.jwt.claims',jsonb_build_object('sub',owner,'role','authenticated','aal','aal1')::text,true);
 set local role authenticated;
 begin perform public.trainer_contracts(owner); raise exception 'Sin MFA'; exception when insufficient_privilege then null;end;
 perform set_config('request.jwt.claims',jsonb_build_object('sub',owner,'role','authenticated','aal','aal2','session_id',sid)::text,true);
 begin perform public.trainer_contracts(other); raise exception 'Cuenta ajena'; exception when insufficient_privilege then null;end;
 begin perform public.admin_trainer_withdrawals(); raise exception 'Sin permiso'; exception when insufficient_privilege then null;end;
 begin perform public.prepare_accepted_trainer_order(owner,offer,'trainer-dev-1',null); raise exception 'Sin encargo'; exception when invalid_parameter_value then null;end;
 begin perform public.prepare_accepted_trainer_order(owner,offer,'antigua','encargo-dev-1'); raise exception 'Versión retirada'; exception when invalid_parameter_value then null;end;
 order_id:=public.prepare_accepted_trainer_order(owner,offer,'trainer-dev-1','encargo-dev-1');
 again:=public.prepare_accepted_trainer_order(owner,offer,'trainer-dev-1','encargo-dev-1');
 if again<>order_id or jsonb_array_length(public.trainer_contracts(owner)#>'{orders,0,acceptances}') is distinct from 1 then raise exception 'Aceptaciones duplicadas';end if;
 begin perform public.trainer_contracts(owner,order_id,'Prueba');raise exception 'Desiste sin pago';exception when insufficient_privilege then null;end;
 reset role;
 set local role service_role;
 begin perform public.trainer_commerce_server('release',jsonb_build_object('id',order_id));raise exception 'Acepta operación sin adquirir lease';exception when serialization_failure then null;end;
 j:=public.trainer_commerce_server('claim',jsonb_build_object('id',order_id));token:=(j->>'lease')::uuid;
 begin perform public.trainer_commerce_server('claim',jsonb_build_object('id',order_id));raise exception 'Acepta conciliaciones simultáneas';exception when lock_not_available then null;end;
 begin perform public.trainer_commerce_server('release',jsonb_build_object('id',order_id,'lease',gen_random_uuid()));raise exception 'Libera lease ajena';exception when serialization_failure then null;end;
 perform public.trainer_commerce_server('customer',jsonb_build_object('id',order_id,'lease',token,'customer_id','cus_CommercialFixture'));
 perform public.trainer_commerce_server('checkout',jsonb_build_object('id',order_id,'lease',token,'session_id','cs_test_CommercialFixture'));
 reset role;
 if exists(select 1 from public.trainer_access where trainer_id=owner and enabled) then raise exception 'Checkout abierto habilita';end if;
 set local role service_role;
 perform public.trainer_commerce_server('apply',jsonb_build_object('id',order_id,'lease',token,'subscription_id','sub_CommercialFixture','state','active',
  'invoice_id','in_CommercialFixture','paid_until',now()+interval '30 days'));
 perform public.trainer_commerce_server('apply',jsonb_build_object('id',order_id,'lease',token,'subscription_id','sub_CommercialFixture','state','active',
  'invoice_id','in_CommercialFixture','paid_until',now()+interval '30 days','cancel_at_period_end',true));
 reset role;

 set local role authenticated;
 begin perform public.trainer_contracts(owner,order_id,'  ');raise exception 'Sin nombre';exception when invalid_parameter_value then null;end;
 first_reply:=public.trainer_contracts(owner,order_id,'Prueba')#>'{orders,0,withdrawal}';
 if first_reply->>'reference' is null or first_reply is distinct from (public.trainer_contracts(owner,order_id,'Otro')#>'{orders,0,withdrawal}') then raise exception 'Justificante incorrecto'; end if;
 reset role;
 if not exists(select 1 from commerce_private.orders where id=order_id and state='active') then raise exception 'Desistir cancela pedido'; end if;
 insert into public.admin_permissions(user_id,reason) values(owner,'Ensayo contractual');
 update public.commercial_access_settings set account_manager_user_id=owner;
 set local role authenticated;
 if not exists(select from jsonb_array_elements(public.admin_trainer_withdrawals()) e where e->>'reference'=first_reply->>'reference') then raise exception 'Aviso ausente';end if;
 if exists(select from jsonb_array_elements(public.admin_trainer_withdrawals((first_reply->>'reference')::uuid)) e where e->>'reference'=first_reply->>'reference') then raise exception 'Revisión fallida';end if;
end $$;
rollback;
