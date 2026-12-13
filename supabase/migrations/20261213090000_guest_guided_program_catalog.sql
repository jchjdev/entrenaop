begin;

-- Solo se expone el contenido editorial de la revisión publicada vigente.
-- Los seguimientos, las ejecuciones y los borradores conservan sus permisos.
create function public.get_published_guided_programs(
  p_query text default '', p_mode text default null,
  p_offset integer default 0, p_limit integer default 3,
  p_category_id uuid default null, p_id uuid default null
)
returns table(id uuid, family_id uuid, version integer, status text,
  content jsonb, cover jsonb, category_links jsonb)
language sql stable security definer set search_path='' as $$
  with selected as (
    select p.* from public.get_guided_program_catalog(
      p_query,p_mode,p_offset,p_limit,false,p_category_id
    ) p where p_id is null
    union all
    select p.* from public.guided_programs p
    where p_id is not null and p.id=p_id and p.status='published'
      and not exists(select 1 from public.guided_programs newer
        where newer.family_id=p.family_id and newer.status='published'
          and newer.version>p.version)
  )
  select p.id,p.family_id,p.version,p.status,
    jsonb_build_object(
      'name',p.content->'name','mode',p.content->'mode',
      'description',p.content->'description','audience',p.content->'audience',
      'equipment',p.content->'equipment',
      'phases',coalesce((
        select jsonb_agg(jsonb_build_object(
          'name', phase.value->'name',
          'duration_weeks', phase.value->'duration_weeks',
          'instructions', phase.value->'instructions',
          'sessions', coalesce((
            select jsonb_agg(jsonb_build_object(
              'name', item.value->'name',
              'template_id', l.template_id,
              'warmup_id', l.warmup_id
            ) order by item.ord)
            from jsonb_array_elements(phase.value->'sessions') with ordinality item(value,ord)
            join public.guided_program_links l on l.program_id=p.id
              and l.phase_index=phase.ord-1 and l.session_index=item.ord-1
            join public.workout_templates t on t.id=l.template_id
              and t.visibility='public' and t.status='published' and t.origin<>'coach'
          ), '[]'::jsonb)
        ) order by phase.ord)
        from jsonb_array_elements(p.content->'phases') with ordinality phase(value,ord)
      ), '[]'::jsonb)
    ),
    jsonb_build_object('card_image_path', c.card_image_path,
      'header_image_path', c.header_image_path, 'focal_x', c.focal_x,
      'focal_y', c.focal_y, 'header_focal_x', c.header_focal_x,
      'header_focal_y', c.header_focal_y),
    coalesce((select jsonb_agg(jsonb_build_object('is_primary', l.is_primary,
        'guided_program_categories', jsonb_build_object('id',cat.id,'name',cat.name))
        order by l.is_primary desc, cat.name, cat.id)
      from public.guided_program_category_links l
      join public.guided_program_categories cat on cat.id=l.category_id
      where l.program_id=p.id and cat.is_active), '[]'::jsonb)
  from selected p left join public.guided_program_covers c on c.program_id=p.family_id
  order by p.created_at desc,p.id;
$$;

create function public.get_published_guided_program_categories()
returns table(id uuid, name text) language sql stable security definer set search_path='' as $$
  select c.id,c.name from public.guided_program_categories c
  where c.is_active and exists(
    select 1 from public.guided_program_category_links l
    join public.guided_programs p on p.id=l.program_id
    where l.category_id=c.id and p.status='published' and not exists(
      select 1 from public.guided_programs newer where newer.family_id=p.family_id
        and newer.status='published' and newer.version>p.version
    )
  ) order by c.name,c.id;
$$;

revoke all on function public.get_published_guided_programs(text,text,integer,integer,uuid,uuid),
  public.get_published_guided_program_categories() from public,anon,authenticated;
grant execute on function public.get_published_guided_programs(text,text,integer,integer,uuid,uuid),
  public.get_published_guided_program_categories() to anon,authenticated;
commit;
