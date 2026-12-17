-- Milk & Barley: homepage banner interactive button image
-- Run once in Supabase SQL Editor.
-- This migration is safe if the previous homepage_banner_button.sql was already run.

alter table public.website_settings
  add column if not exists hero_button_label text not null default 'View Our Menu',
  add column if not exists hero_button_url text not null default '#menuSection',
  add column if not exists hero_button_image_url text;

comment on column public.website_settings.hero_button_image_url is
  'Public image URL for a custom clickable image used instead of the homepage banner CTA text button.';
