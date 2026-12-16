-- Sayarnge Booking: assign the existing Supabase account as admin.
-- Run in Supabase Dashboard > SQL Editor AFTER supabase-schema.sql.
-- The email must already exist in Authentication > Users.
-- This script looks up the current Auth user ID by email; it does not use a hard-coded UUID.
-- Never put a service_role/secret key in website files.

do $$
declare
  target_user_id uuid;
  admin_email text := lower(trim('sayarngeofficial@gmail.com'));
begin
  select id
    into target_user_id
  from auth.users
  where lower(email) = admin_email
  order by created_at desc
  limit 1;

  if target_user_id is null then
    raise exception 'No Supabase Auth user found for %. Create/confirm this user in Authentication > Users first.', admin_email;
  end if;

  insert into public.user_roles (user_id, role)
  values (target_user_id, 'admin')
  on conflict (user_id)
  do update set role = excluded.role;
end
$$;

-- Verify that the same email and current Auth user ID have the admin role.
select
  u.id as auth_user_id,
  u.email,
  r.user_id as role_user_id,
  r.role
from auth.users u
left join public.user_roles r on r.user_id = u.id
where lower(u.email) = lower('sayarngeofficial@gmail.com');
