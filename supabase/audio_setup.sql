-- Run this SQL in the Supabase SQL Editor.
-- Create the app owner's Auth user, then set app_metadata.role = "admin"
-- in Supabase Dashboard > Authentication > Users > user > Edit app metadata.
-- Never put the Supabase service_role key in the mobile app.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('dua-audio', 'dua-audio', true, 20971520, array['audio/mpeg'])
on conflict (id) do update set public = excluded.public,
  file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;

create table if not exists public.dua_audio (
  dua_id text primary key, title text not null, storage_path text not null unique,
  updated_at timestamptz not null default now(), uploaded_by uuid references auth.users(id)
);
alter table public.dua_audio enable row level security;

drop policy if exists "Anyone can read published dua audio metadata" on public.dua_audio;
create policy "Anyone can read published dua audio metadata" on public.dua_audio
for select to anon, authenticated using (true);

drop policy if exists "Only admins can insert dua audio metadata" on public.dua_audio;
create policy "Only admins can insert dua audio metadata" on public.dua_audio
for insert to authenticated with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "Only admins can update dua audio metadata" on public.dua_audio;
create policy "Only admins can update dua audio metadata" on public.dua_audio
for update to authenticated using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "Only admins can delete dua audio metadata" on public.dua_audio;
create policy "Only admins can delete dua audio metadata" on public.dua_audio
for delete to authenticated using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "Public can read dua audio files" on storage.objects;
create policy "Public can read dua audio files" on storage.objects
for select to anon, authenticated using (bucket_id = 'dua-audio');

drop policy if exists "Only admins can upload dua audio files" on storage.objects;
create policy "Only admins can upload dua audio files" on storage.objects
for insert to authenticated with check (bucket_id = 'dua-audio'
  and (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "Only admins can update dua audio files" on storage.objects;
create policy "Only admins can update dua audio files" on storage.objects
for update to authenticated using (bucket_id = 'dua-audio'
  and (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
with check (bucket_id = 'dua-audio' and (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

drop policy if exists "Only admins can delete dua audio files" on storage.objects;
create policy "Only admins can delete dua audio files" on storage.objects
for delete to authenticated using (bucket_id = 'dua-audio'
  and (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');
