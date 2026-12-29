-- Ejecutar solo tras revisar retenciones, avisos y destino de publicación.
begin;
select cron.schedule('entrenaop-account-deletion-retention','17 3 * * *',
  'select account_deletion_private.prune_receipts();');
select cron.alter_job(jobid,active:=true)
  from cron.job where jobname='entrenaop-account-deletion-retention';
commit;
