-- Milk & Barley: add an editable promotional image for the Download App section.
-- Run once in Supabase Dashboard > SQL Editor on the existing project.

alter table public.website_settings
  add column if not exists app_download_image_url text;
