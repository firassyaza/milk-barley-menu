-- Milk & Barley Bestseller products
-- Run once in Supabase SQL Editor after the main menu schema.

alter table public.menu_items
  add column if not exists is_bestseller boolean not null default false;

create index if not exists menu_items_bestseller_available_idx
  on public.menu_items (available, is_bestseller, sort_order)
  where is_bestseller = true;

comment on column public.menu_items.is_bestseller is
  'When true, feature this available product in the customer homepage Bestsellers section.';
