-- Milk & Barley: Footer banner image
-- Run once in Supabase SQL Editor after website_settings.sql.
-- The existing website_settings RLS policies control who can update this value.

alter table public.website_settings
  add column if not exists footer_banner_url text;

comment on column public.website_settings.footer_banner_url is
  'Public image URL for the wide customer website footer banner.';
