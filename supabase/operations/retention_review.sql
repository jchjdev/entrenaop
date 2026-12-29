-- Lectura mensual interna. Los umbrales abren una revisión, nunca una purga.
-- Usar el reloj de la transacción y meses de calendario en UTC.
with limits as (
  select ((current_timestamp at time zone 'UTC') - interval '12 months') at time zone 'UTC' as moderation,
         ((current_timestamp at time zone 'UTC') - interval '6 years') at time zone 'UTC' as purchases
)
select
  (select count(*) from directory_private.reports r
    where r.status in ('actioned','dismissed') and r.resolved_at<=limits.moderation
  ) as denuncias_resueltas,
  (select count(*) from directory_private.moderation_events m
    where m.report_id is null and m.profile_id is not null and m.created_at<=limits.moderation
  ) as decisiones_directas,
  (select count(*) from account_deletion_private.store_purchase_archive a
    join account_deletion_private.requests q on q.id=a.request_id
    where q.state='completed' and a.archived_at<=limits.purchases
  ) as archivos_compras,
  (select count(*) from account_deletion_private.store_purchase_archive a
    join account_deletion_private.requests q on q.id=a.request_id
    where q.state='completed' and a.archived_at<=limits.purchases and q.retention_hold
  ) as de_ellos_con_bloqueo
from limits;
