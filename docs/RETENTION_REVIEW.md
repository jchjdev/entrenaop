# Revisión interna de conservación

Control mensual activo en Dev. El primer día de cada mes a las 03:37 del
reloj de cron se ejecuta la comprobación. Si hay casos para revisar, deja
un aviso en el registro de PostgreSQL sin datos personales ni recuentos.
No se envían mensajes. Comprobar el resultado del trabajo y los avisos.
Para consultar los recuentos, ejecutar [la consulta](../supabase/operations/retention_review.sql)
con una conexión interna de solo lectura y visibilidad completa de las cuatro
tablas privadas. Una cuenta restringida por RLS puede dar falsos ceros.
El generador `python supabase/operations/retention_review_schedule.py`
imprime el SQL que registra el trabajo. Reinstalarlo si cambia la consulta.
No publicar estos agregados
ni registrar datos de las personas implicadas.

| Indicador | Criterio para abrir una revisión |
|---|---|
| denuncias_resueltas | Doce meses desde la resolución, tanto desestimaciones como actuaciones |
| decisiones_directas | Doce meses desde una decisión sobre una ficha sin denuncia asociada |
| archivos_compras | Seis años desde el archivo de una compra de tienda de una baja ya completada |
| de_ellos_con_bloqueo | Subconjunto del indicador anterior bajo retención interna. No sumarlo al total |

Se usan meses y años naturales en UTC, incluido el instante límite. Son
umbrales operativos de revisión. No determinan un plazo jurídico ni autorizan
el borrado. El responsable debe comprobar necesidad, incidencias abiertas,
obligaciones, restricciones y nueva fecha de revisión. Registrar el resultado
internamente y justificar cualquier actuación posterior por separado.

Las denuncias del directorio y las de primer contacto confluyen en
`directory_private.reports`. Los eventos asociados no vuelven a contarse.
Las decisiones directas están en `directory_private.moderation_events`.
No se ha encontrado otra tabla de denuncias en las 362 migraciones revisadas.
El control comercial cubre `store_purchase_archive` y la solicitud de baja,
no pedidos de Stripe, contabilidad ni otros justificantes ajenos a ese archivo.
No modifica el plazo de consulta pública de los justificantes de baja.

## Comprobación local

Desde la raíz, en una instancia local que ya tenga las migraciones, ejecutar
`python supabase/tests/retention_review.py | psql -X -v ON_ERROR_STOP=1 -h 127.0.0.1 -d deletionqa`
ajustando puerto y usuario locales. El generador usa la consulta real, comprueba
su planificación contra el esquema y prueba los recuentos con datos sintéticos
en una transacción de solo lectura que acaba con ROLLBACK. Verificado en
PostgreSQL 17 aislado el 29/12/2026, sin acceder a expedientes reales.
