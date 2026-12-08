-- TECNOVA · Gestor de publicaciones
-- Pega todo esto en Supabase > SQL Editor > New query > Run

create table if not exists groups (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null, url text, lang text default 'es', service text default 'web',
  freq int default 14, notes text, last date,
  created_at timestamptz default now()
);
create table if not exists tpls (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  title text not null, service text, lang text, text text not null,
  created_at timestamptz default now()
);
create table if not exists leads (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null, contact text, gid uuid references groups(id) on delete set null,
  status text default 'nuevo', note text,
  created_at timestamptz default now()
);
create table if not exists posts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  gid uuid references groups(id) on delete set null,
  tid uuid references tpls(id) on delete set null,
  date date default current_date, image_path text,
  created_at timestamptz default now()
);

-- Seguridad: cada usuario ve y modifica solo sus filas
alter table groups enable row level security;
alter table tpls   enable row level security;
alter table leads  enable row level security;
alter table posts  enable row level security;

create policy "own" on groups for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own" on tpls   for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own" on leads  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own" on posts  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Bucket privado para las capturas (cada usuario solo accede a su carpeta)
insert into storage.buckets (id, name, public) values ('capturas', 'capturas', false) on conflict (id) do nothing;

create policy "own files" on storage.objects for all to authenticated
  using (bucket_id = 'capturas' and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id = 'capturas' and (storage.foldername(name))[1] = auth.uid()::text);
