-- Editable customer-facing labels for the six menu categories.
-- Run once in Supabase SQL Editor after website_settings.sql.
-- These labels affect displayed headings/buttons only; menu_items.category is unchanged.

alter table public.website_settings
  add column if not exists category_titles jsonb not null default
  '{
    "Christmas Menu": "Christmas Menu",
    "Signature Tart Menu": "Signature Tart Menu",
    "Premium Menu": "Premium Menu",
    "Mochi Menu": "Mochi Menu",
    "Cheese Crunch": "Cheese Crunch",
    "Milk Menu": "Milk Menu"
  }'::jsonb;

-- Preserve any existing custom labels and fill in missing default labels.
update public.website_settings
set category_titles =
  '{
    "Christmas Menu": "Christmas Menu",
    "Signature Tart Menu": "Signature Tart Menu",
    "Premium Menu": "Premium Menu",
    "Mochi Menu": "Mochi Menu",
    "Cheese Crunch": "Cheese Crunch",
    "Milk Menu": "Milk Menu"
  }'::jsonb || coalesce(category_titles, '{}'::jsonb)
where id = 1;

comment on column public.website_settings.category_titles is
  'Customer-facing category labels. Keys match menu_items.category; values are editable display names.';
