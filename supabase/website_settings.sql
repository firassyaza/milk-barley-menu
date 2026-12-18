-- Milk & Barley Website Editor settings
-- Run once in Supabase SQL Editor after the main schema.sql.
-- Public customers can read published settings; only authorised admins can update them.

create table if not exists public.website_settings (
  id smallint primary key default 1 check (id = 1),
  brand_name text not null default 'Milk & Barley',
  nav_tagline text not null default 'Fresh Never Overnight',
  logo_url text,
  app_download_image_url text,
  app_store_button_image_url text,
  google_play_button_image_url text,
  marquee_logo_url text,
  customer_testimonials jsonb not null default '[]'::jsonb,
  hero_eyebrow text not null default 'A little moment of delight',
  hero_title text not null default E'Made fresh.\nMade to delight.',
  hero_description text not null default 'Discover our selection of freshly prepared tarts and milk. Explore the menu and find your next favourite treat.',
  hero_image_url text,
  hero_stamp text not null default E'FRESH\nNEVER\nOVERNIGHT',
  menu_eyebrow text not null default 'Explore our selection',
  menu_title text not null default 'Our Menu',
  menu_subtitle text not null default 'A fresh little something for every day.',
  footer_text text not null default 'FRESH NEVER OVERNIGHT · MADE WITH CARE',
  cta_label text not null default 'Explore Menu',
  color_background text not null default '#f1f1eb' check (color_background ~ '^#[0-9A-Fa-f]{6}$'),
  color_surface text not null default '#fffefa' check (color_surface ~ '^#[0-9A-Fa-f]{6}$'),
  color_primary text not null default '#502003' check (color_primary ~ '^#[0-9A-Fa-f]{6}$'),
  color_secondary text not null default '#e0d5c1' check (color_secondary ~ '^#[0-9A-Fa-f]{6}$'),
  color_accent text not null default '#e8cd88' check (color_accent ~ '^#[0-9A-Fa-f]{6}$'),
  color_text text not null default '#2e1b12' check (color_text ~ '^#[0-9A-Fa-f]{6}$'),
  color_muted text not null default '#806d5e' check (color_muted ~ '^#[0-9A-Fa-f]{6}$'),
  font_family text not null default 'Georgia, serif'
    check (font_family in ('Georgia, serif','Arial, sans-serif','Trebuchet MS, sans-serif','Times New Roman, serif')),
  logo_width integer not null default 138 check (logo_width between 80 and 240),
  button_radius integer not null default 999 check (button_radius between 0 and 999),
  updated_at timestamptz not null default now()
);

insert into public.website_settings (id)
values (1)
on conflict (id) do nothing;

alter table public.website_settings enable row level security;

grant select on public.website_settings to anon, authenticated;
grant update on public.website_settings to authenticated;

drop policy if exists "Public can read website settings" on public.website_settings;
create policy "Public can read website settings"
on public.website_settings for select
to anon, authenticated
using (true);

drop policy if exists "Admins can update website settings" on public.website_settings;
create policy "Admins can update website settings"
on public.website_settings for update
to authenticated
using (public.is_admin())
with check (public.is_admin());

create or replace function public.set_website_settings_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists website_settings_set_updated_at on public.website_settings;
create trigger website_settings_set_updated_at
before update on public.website_settings
for each row execute function public.set_website_settings_updated_at();

-- Reuses the existing public 'menu-images' Storage bucket.
-- Upload/replace/delete policies remain restricted to authorised admins.
