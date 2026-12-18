-- Product availability and seasonal date scheduling for Milk & Barley.
-- Run once in Supabase Dashboard > SQL Editor.
-- Existing products keep their current visibility when the new status is backfilled.

alter table public.menu_items
  add column if not exists availability_status text;

alter table public.menu_items
  add column if not exists seasonal_start_date date;

alter table public.menu_items
  add column if not exists seasonal_end_date date;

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
    select 1
    from pg_constraint
    where conname = 'menu_items_availability_status_check'
      and conrelid = 'public.menu_items'::regclass
  ) then
    alter table public.menu_items
      add constraint menu_items_availability_status_check
      check (availability_status in ('available', 'sold_out', 'hidden'));
  end if;

  if not exists (
    select 1
    from pg_constraint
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

create index if not exists menu_items_seasonal_window_idx
  on public.menu_items (seasonal_start_date, seasonal_end_date);

-- Keep the existing 'available' column in sync for current public-menu RLS.
-- Sold Out products stay publicly visible; Hidden products remain admin-only.
update public.menu_items
set available = (availability_status <> 'hidden')
where available is distinct from (availability_status <> 'hidden');

notify pgrst, 'reload schema';
