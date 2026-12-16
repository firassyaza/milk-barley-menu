-- Milk & Barley homepage banner slider
-- Run once in Supabase SQL Editor after website_settings.sql.
-- Adds support for multiple full-width homepage banner slides.
-- Existing single homepage banner is copied into the new slider table.

create table if not exists public.homepage_slides (
  id uuid primary key default gen_random_uuid(),
  image_url text not null,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create index if not exists homepage_slides_public_order_idx
  on public.homepage_slides (is_active, sort_order, created_at);

alter table public.homepage_slides enable row level security;

grant select on public.homepage_slides to anon, authenticated;
grant insert, update, delete on public.homepage_slides to authenticated;

drop policy if exists "Public can read active homepage slides" on public.homepage_slides;
create policy "Public can read active homepage slides"
on public.homepage_slides for select
to anon, authenticated
using (is_active = true or public.is_admin());

drop policy if exists "Admins can insert homepage slides" on public.homepage_slides;
create policy "Admins can insert homepage slides"
on public.homepage_slides for insert
to authenticated
with check (public.is_admin());

drop policy if exists "Admins can update homepage slides" on public.homepage_slides;
create policy "Admins can update homepage slides"
on public.homepage_slides for update
to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "Admins can delete homepage slides" on public.homepage_slides;
create policy "Admins can delete homepage slides"
on public.homepage_slides for delete
to authenticated
using (public.is_admin());

-- Preserve the current single banner as the first slider item, if present.
insert into public.homepage_slides (image_url, sort_order, is_active)
select ws.hero_image_url, 0, true
from public.website_settings ws
where ws.id = 1
  and ws.hero_image_url is not null
  and not exists (
    select 1
    from public.homepage_slides hs
    where hs.image_url = ws.hero_image_url
  );
