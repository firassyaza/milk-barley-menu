-- Milk & Barley: add all editable Download App image settings.
-- Run once in Supabase Dashboard > SQL Editor on the existing project.
-- Safe to run even if app_download_image_url was added earlier.

alter table public.website_settings
  add column if not exists app_download_image_url text,
  add column if not exists app_store_button_image_url text,
  add column if not exists google_play_button_image_url text;
