-- Listas de leitura: o leitor marca cada obra como
--   lendo · quero (quero ler) · completo · pausado · abandonei
-- Uma obra fica em uma lista só por vez. Independe dos favoritos.
-- Rodar uma vez no SQL Editor do Supabase. Pode rodar de novo sem problema.

create table if not exists public.listas (
  user_id       uuid not null default auth.uid() references auth.users on delete cascade,
  serie_id      text not null references public.series(id) on delete cascade on update cascade,
  status        text not null check (status in ('lendo', 'quero', 'completo', 'pausado', 'abandonei')),
  atualizado_em timestamptz not null default now(),
  primary key (user_id, serie_id)
);
create index if not exists listas_serie on public.listas (serie_id, status);

alter table public.listas enable row level security;
grant select, insert, update, delete on public.listas to authenticated;
revoke all on public.listas from anon;

drop policy if exists "listas proprias" on public.listas;
create policy "listas proprias" on public.listas
  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
