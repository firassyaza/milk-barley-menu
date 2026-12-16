-- Milk & Barley: Must-try Products homepage slider
-- Run once in Supabase Dashboard > SQL Editor.

alter table public.menu_items
  add column if not exists is_must_try boolean not null default false;

create index if not exists menu_items_must_try_available_idx
  on public.menu_items (available, is_must_try, sort_order)
  where is_must_try = true;

comment on column public.menu_items.is_must_try is
  'When true, feature this available product in the customer homepage Must-try Products slider.';
