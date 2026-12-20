-- Sayarnge Booking file storage setup
-- Run once in Supabase Dashboard > SQL Editor.
-- This creates a PRIVATE bucket. Customers may upload but cannot list/read files.
-- Admins with public.user_roles.role = 'admin' can read uploaded files.

alter table public.bookings
  add column if not exists customer_photo_path text,
  add column if not exists palm_photo_path text,
  add column if not exists payment_slip_path text;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'booking-files',
  'booking-files',
  false,
  8388608,
  array['image/jpeg','image/png','image/webp','image/gif']
)
on conflict (id) do update
set public = false,
    file_size_limit = 8388608,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Public can upload booking files" on storage.objects;
create policy "Public can upload booking files"
on storage.objects for insert to anon, authenticated
with check (
  bucket_id = 'booking-files'
  and name like 'booking-uploads/%'
);

drop policy if exists "Admins can read booking files" on storage.objects;
create policy "Admins can read booking files"
on storage.objects for select to authenticated
using (
  bucket_id = 'booking-files'
  and exists (
    select 1 from public.user_roles
    where user_id = (select auth.uid()) and role = 'admin'
  )
);
