-- Milk & Barley: add custom image settings for the two app store buttons.
-- Run once in Supabase Dashboard > SQL Editor on the existing project.

alter table public.website_settings
  add column if not exists app_store_button_image_url text,
  add column if not exists google_play_button_image_url text;
