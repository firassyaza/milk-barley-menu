-- Milk & Barley Menu: database schema and access policies
-- Run this file in Supabase Dashboard > SQL Editor.
-- This creates a public customer menu and admin-only write access.
-- It does NOT create an admin login automatically; follow the bootstrap steps below.

create extension if not exists pgcrypto;

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.menu_items (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category text not null,
  price numeric(10,2) not null check (price >= 0),
  description text not null default '',
  image_url text,
  available boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists menu_items_public_order_idx
  on public.menu_items (available, sort_order, created_at desc);
create index if not exists menu_items_category_idx
  on public.menu_items (category);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists menu_items_set_updated_at on public.menu_items;
create trigger menu_items_set_updated_at
before update on public.menu_items
for each row execute function public.set_updated_at();

-- SECURITY DEFINER lets the policy check admin membership without exposing
-- the admin_users table to public or allowing users to grant themselves admin.
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.admin_users
    where user_id = (select auth.uid())
  );
$$;

alter table public.admin_users enable row level security;
alter table public.menu_items enable row level security;

-- Least-privilege Data API grants.
grant select on public.menu_items to anon, authenticated;
grant insert, update, delete on public.menu_items to authenticated;
grant select on public.admin_users to authenticated;

drop policy if exists "Admins can read their own admin record" on public.admin_users;
create policy "Admins can read their own admin record"
on public.admin_users for select to authenticated
using (user_id = (select auth.uid()));

drop policy if exists "Anyone can read available menu items; admins can read all" on public.menu_items;
create policy "Anyone can read available menu items; admins can read all"
on public.menu_items for select to anon, authenticated
using (available = true or public.is_admin());

drop policy if exists "Admins can insert menu items" on public.menu_items;
create policy "Admins can insert menu items"
on public.menu_items for insert to authenticated
with check (public.is_admin());

drop policy if exists "Admins can update menu items" on public.menu_items;
create policy "Admins can update menu items"
on public.menu_items for update to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "Admins can delete menu items" on public.menu_items;
create policy "Admins can delete menu items"
on public.menu_items for delete to authenticated
using (public.is_admin());

-- Public read access for product photos; only authorised admins can upload,
-- replace, or delete images. The bucket is intentionally public because
-- product photos are customer-facing, not private documents.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('menu-images', 'menu-images', true, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Admins can upload menu images" on storage.objects;
create policy "Admins can upload menu images"
on storage.objects for insert to authenticated
with check (bucket_id = 'menu-images' and public.is_admin());

drop policy if exists "Admins can update menu images" on storage.objects;
create policy "Admins can update menu images"
on storage.objects for update to authenticated
using (bucket_id = 'menu-images' and public.is_admin())
with check (bucket_id = 'menu-images' and public.is_admin());

drop policy if exists "Admins can delete menu images" on storage.objects;
create policy "Admins can delete menu images"
on storage.objects for delete to authenticated
using (bucket_id = 'menu-images' and public.is_admin());

-- FIRST ADMIN SETUP (do this only after creating the user in Authentication > Users):
-- Replace the email below with the admin's real sign-in email, then run:
-- insert into public.admin_users (user_id)
-- select id from auth.users where email = 'YOUR_ADMIN_EMAIL'
-- on conflict (user_id) do nothing;
--
-- Create the first user in Supabase Dashboard > Authentication > Users > Add user.
-- After the SQL above succeeds, sign in at /admin/ with that email and password.
