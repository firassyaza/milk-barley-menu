-- Milk & Barley: editable homepage banner CTA button
-- Run once in Supabase SQL Editor after website_settings.sql.

alter table public.website_settings
  add column if not exists hero_button_label text not null default 'View Our Menu',
  add column if not exists hero_button_url text not null default '#menuSection';

comment on column public.website_settings.hero_button_label is
  'Text shown on the interactive button over the homepage banner slider.';

comment on column public.website_settings.hero_button_url is
  'Destination URL for the interactive homepage banner button; supports internal anchors and http(s) links.';
