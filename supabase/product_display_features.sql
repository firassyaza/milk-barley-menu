-- Milk & Barley: all product display features
-- Run once in Supabase Dashboard > SQL Editor.
-- Adds Bestseller, Must-try, New Arrival, and availability/scheduling fields.
-- Safe to run even if individual feature migrations were already applied.

alter table public.menu_items
  add column if not exists is_bestseller boolean not null default false;

alter table public.menu_items
  add column if not exists is_must_try boolean not null default false;

alter table public.menu_items
  add column if not exists is_new_arrival boolean not null default false;

alter table public.menu_items
  add column if not exists availability_status text;

alter table public.menu_items
  add column if not exists seasonal_start_date date;

alter table public.menu_items
  add column if not exists seasonal_end_date date;

-- Preserve the current visibility of existing products.
update public.menu_items
set availability_status = case
  when available = true then 'available'
  else 'hidden'
end
where availability_status is null;

alter table public.menu_items
  alter column availability_status set default 'available';

alter table public.menu_items
  alter column availability_status set not null;

do $$
begin
  if not exists (
    select 1 from pg_constraint
    where conname = 'menu_items_availability_status_check'
      and conrelid = 'public.menu_items'::regclass
  ) then
    alter table public.menu_items
      add constraint menu_items_availability_status_check
      check (availability_status in ('available', 'sold_out', 'hidden'));
  end if;

  if not exists (
    select 1 from pg_constraint
    where conname = 'menu_items_seasonal_dates_check'
      and conrelid = 'public.menu_items'::regclass
  ) then
    alter table public.menu_items
      add constraint menu_items_seasonal_dates_check
      check (
        seasonal_start_date is null
        or seasonal_end_date is null
        or seasonal_end_date >= seasonal_start_date
      );
  end if;
end
$$;

create index if not exists menu_items_bestseller_available_idx
  on public.menu_items (available, is_bestseller, sort_order)
  where is_bestseller = true;

create index if not exists menu_items_must_try_available_idx
  on public.menu_items (available, is_must_try, sort_order)
  where is_must_try = true;

create index if not exists menu_items_new_arrival_available_idx
  on public.menu_items (available, is_new_arrival, sort_order)
  where is_new_arrival = true;

create index if not exists menu_items_seasonal_window_idx
  on public.menu_items (seasonal_start_date, seasonal_end_date);

-- Keep the legacy public-visibility column in sync for the existing RLS rule.
-- Sold Out stays visible; Hidden is not visible to customers.
update public.menu_items
set available = (availability_status <> 'hidden')
where available is distinct from (availability_status <> 'hidden');

notify pgrst, 'reload schema';

comment on column public.menu_items.is_new_arrival is
  'When true, show a NEW badge on the customer menu and include the product in the New Arrival filter.';

notify pgrst, 'reload schema';
