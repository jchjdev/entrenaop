begin;

-- Mantiene las reglas de visibilidad y el formato de las instantáneas.
-- Solo amplía los perfiles públicos con equivalencia exacta en Garmin.
do $$
declare definition text; previous_codes text;
begin
 definition:=pg_get_functiondef('device_private.strength_snapshot(jsonb)'::regprocedure);
 previous_codes:=$codes$'bench_press_barbell','push_up_standard','pull_up_pronated'$codes$;
 if strpos(definition,previous_codes)=0 then
  raise exception 'Revisar el catálogo de ejercicios del envío Garmin';
 end if;
 execute replace(definition,previous_codes,previous_codes||
  $codes$,'squat_bodyweight','goblet_squat','back_squat','front_squat'$codes$);
end $$;

commit;
