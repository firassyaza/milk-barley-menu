-- Milk & Barley: add an editable logo for the moving brand marquee.
-- Run once in Supabase Dashboard > SQL Editor on the existing project.

alter table public.website_settings
  add column if not exists marquee_logo_url text;
