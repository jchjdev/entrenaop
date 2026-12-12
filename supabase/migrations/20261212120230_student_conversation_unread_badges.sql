begin;

-- El resumen incluye todas las conversaciones propias aunque la bandeja
-- esté filtrada o paginada. Usa la misma lectura persistente de Avisos.
do $migration$
declare
  definition text;
  anchor constant text := 'resources:=jsonb_build_object(';
begin
  definition := pg_get_functiondef(
    'trainer_private.student_notice_snapshot(uuid,timestamptz,uuid,text)'::regprocedure
  );
  if strpos(definition, anchor) = 0 then
    raise exception 'Revisar el resumen de recursos del alumno antes de añadir el contador.';
  end if;
  execute replace(definition, anchor, anchor || $field$
    'unread_messages_by_conversation', coalesce((
      select jsonb_object_agg(unread.relation_id, unread.total)
      from (
        select n.relation_id, count(*) as total
        from trainer_private.student_notices n
        where n.owner_id = p_expected_owner and n.kind = 'message' and n.read_at is null
        group by n.relation_id
      ) unread
    ), '{}'::jsonb),
$field$);
end
$migration$;

commit;
