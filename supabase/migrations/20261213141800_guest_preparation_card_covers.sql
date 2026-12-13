begin;

-- El catálogo de invitados solo usa la portada de tarjeta y su encuadre.
grant select (program_id, card_image_path, focal_x, focal_y)
on public.preparation_program_covers to anon;

create policy program_card_covers_read_guest
on public.preparation_program_covers
for select to anon
using (
  card_image_path is not null
  and exists (
    select 1 from public.preparation_programs p
    where p.id = program_id and p.enabled
  )
);

commit;
