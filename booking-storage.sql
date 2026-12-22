-- Run once in Supabase SQL Editor after booking-schema.sql.
-- Private storage bucket for customer payment slips.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('booking-slips', 'booking-slips', false, 6291456, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public=false, file_size_limit=6291456,
  allowed_mime_types=array['image/jpeg','image/png','image/webp'];

drop policy if exists "Anyone can upload payment slips" on storage.objects;
create policy "Anyone can upload payment slips"
on storage.objects for insert to anon, authenticated
with check (bucket_id = 'booking-slips');

drop policy if exists "Admins can view payment slips" on storage.objects;
create policy "Admins can view payment slips"
on storage.objects for select to authenticated
using (
  bucket_id = 'booking-slips'
  and exists (
    select 1 from public.user_roles
    where user_id = (select auth.uid()) and role = 'admin'
  )
);
