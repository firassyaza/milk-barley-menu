-- Milk & Barley: store up to three customer reviews in Website Editor.
-- Run once in Supabase Dashboard > SQL Editor on the existing project.
-- Safe to run if the column already exists.

alter table public.website_settings
  add column if not exists customer_testimonials jsonb not null default '[]'::jsonb;
