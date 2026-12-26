create table if not exists films_items(
  espace text not null,
  id text not null,
  data jsonb not null,
  maj timestamptz not null default now(),
  primary key (espace, id)
);
alter table films_items enable row level security;

create or replace function films_lire(p_espace text)
returns setof jsonb language sql security definer set search_path = public as $$
  select data from films_items where espace = p_espace
$$;

create or replace function films_ecrire(p_espace text, p_id text, p_data jsonb)
returns void language plpgsql security definer set search_path = public as $$
begin
  if length(p_espace) < 20 or length(p_data::text) > 20000 then
    raise exception 'refus';
  end if;
  insert into films_items(espace, id, data) values (p_espace, p_id, p_data)
  on conflict (espace, id) do update set data = excluded.data, maj = now();
end $$;

grant execute on function films_lire(text) to anon;
grant execute on function films_ecrire(text, text, jsonb) to anon;
