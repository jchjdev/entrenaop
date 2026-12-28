-- Activación exclusiva de Dev una vez concluida la aceptación del circuito.
-- Worker desplegado y ACCOUNT_DELETION_WORKER_ENABLED=true son requisitos
-- operativos. Las solicitudes reales no se procesan durante las pruebas SQL.
begin;
do $$begin
  if not exists(select 1 from vault.secrets where name='student_push_dev_public_jwt') then
    raise exception 'Falta el JWT público del programador Dev.';
  end if;
end $$;
update account_deletion_private.worker_settings set enabled=true where singleton;
select cron.schedule('entrenaop-account-deletion-dev','*/2 * * * *','select account_deletion_private.dispatch_dev();');
select cron.alter_job(jobid,active:=true) from cron.job where jobname='entrenaop-account-deletion-dev';
commit;
