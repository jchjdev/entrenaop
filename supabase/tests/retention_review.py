"""Genera una prueba SQL de solo lectura para una instancia local de PostgreSQL."""
from pathlib import Path

query = (Path(__file__).resolve().parents[1] / "operations/retention_review.sql").read_text(
    encoding="utf-8"
).strip().removesuffix(";")

# Compilar la consulta original contra el esquema real antes de probar los
# límites con tablas sintéticas. No se lee el contenido de ninguna cuenta.
print("begin read only;")
print("explain (costs off) " + query + ";")
for table in (
    "directory_private.reports",
    "directory_private.moderation_events",
    "account_deletion_private.store_purchase_archive",
    "account_deletion_private.requests",
):
    query = query.replace(table, table.split(".")[1])
print("""
set local time zone 'Europe/Madrid';
do $test$
declare actual jsonb;
begin
  with t as (
    select ((now() at time zone 'UTC') - interval '1 year') at time zone 'UTC' as m,
           ((now() at time zone 'UTC') - interval '72 months') at time zone 'UTC' as p
  ), reports(status,resolved_at) as (
    select 'actioned',m from t union all select 'dismissed',m-interval '1 day' from t
    union all select 'pending',m from t union all select 'dismissed',null
    union all select 'actioned',m+interval '1 microsecond' from t
  ), moderation_events(report_id,profile_id,created_at) as (
    select null::int,1,m from t union all select 2,null,m from t
    union all select null,3,m+interval '1 day' from t
  ), requests(id,state,retention_hold) as (
    values (1,'completed',false),(2,'completed',true),(3,'review',false),(4,'completed',false)
  ), store_purchase_archive(request_id,archived_at) as (
    select 1,p from t union all select 2,p-interval '1 day' from t
    union all select 3,p from t union all select 4,p+interval '1 microsecond' from t
  )
  select to_jsonb(result) into strict actual from (
""" + query + """
  ) result;
  if actual is distinct from '{"denuncias_resueltas":2,"decisiones_directas":1,
      "archivos_compras":2,"de_ellos_con_bloqueo":1}'::jsonb then
    raise exception 'Recuento o columnas de salida incorrectas';
  end if;
end $test$;
rollback;
""")
