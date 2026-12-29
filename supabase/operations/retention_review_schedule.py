"""Emite SQL para el control mensual. Sin conexión, cambios de datos ni credenciales."""
from pathlib import Path

query = Path(__file__).with_name("retention_review.sql").read_text(
    encoding="utf-8"
).strip().removesuffix(";")

print("""
begin;
select cron.schedule('entrenaop-retention-review','37 3 1 * *',$job$
do $review$
declare totals record;
begin
  select * into strict totals from (
""" + query + """
  ) pending;
  if totals.denuncias_resueltas + totals.decisiones_directas + totals.archivos_compras > 0 then
    raise log 'EntrenaOP: revisión interna de conservación pendiente. Ejecutar retention_review.sql';
  end if;
end $review$;
$job$);
commit;
""")
