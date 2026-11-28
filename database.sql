-- Al Shareef repair website: Supabase schema
-- Run this in Supabase SQL Editor for your project.
create extension if not exists pgcrypto;

create table if not exists public.repair_requests (
  id uuid primary key default gen_random_uuid(),
  order_number text not null unique,
  customer_name text not null,
  phone text not null,
  appliance text not null,
  brand text,
  address text not null,
  preferred_time text,
  problem text,
  status text not null default 'new' check (status in ('new','contacted','inspection','in_progress','completed','cancelled','archived')),
  technician text,
  admin_notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists repair_requests_created_at_idx on public.repair_requests(created_at desc);
create index if not exists repair_requests_order_number_idx on public.repair_requests(order_number);
create index if not exists repair_requests_phone_idx on public.repair_requests(phone);

-- Admin allowlist: only accounts added here can manage customer requests.
create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
alter table public.admin_users enable row level security;
revoke all on public.admin_users from anon, authenticated;
grant select on public.admin_users to authenticated;
drop policy if exists "Admins can view admin allowlist" on public.admin_users;
create policy "Admins can view admin allowlist" on public.admin_users
  for select to authenticated using (user_id = auth.uid());

alter table public.repair_requests enable row level security;

-- Public can submit requests only. No public SELECT or UPDATE policy is created.
drop policy if exists "Anyone can submit a repair request" on public.repair_requests;
create policy "Anyone can submit a repair request"
  on public.repair_requests for insert to anon, authenticated
  with check (
    length(trim(customer_name)) between 2 and 120 and
    length(trim(phone)) between 7 and 25 and
    length(trim(appliance)) between 2 and 80 and
    length(trim(address)) between 3 and 300 and
    status = 'new' and technician is null and admin_notes is null
  );
-- Signed-in staff can manage rows. Disable public Auth signups in Supabase.
drop policy if exists "Authenticated staff can read repair requests" on public.repair_requests;
create policy "Admins can read repair requests"
  on public.repair_requests for select to authenticated using (exists (select 1 from public.admin_users a where a.user_id = auth.uid()));
drop policy if exists "Authenticated staff can update repair requests" on public.repair_requests;
create policy "Admins can update repair requests"
  on public.repair_requests for update to authenticated using (exists (select 1 from public.admin_users a where a.user_id = auth.uid())) with check (exists (select 1 from public.admin_users a where a.user_id = auth.uid()));
drop policy if exists "Authenticated staff can delete repair requests" on public.repair_requests;
create policy "Admins can delete repair requests"
  on public.repair_requests for delete to authenticated using (exists (select 1 from public.admin_users a where a.user_id = auth.uid()));

-- Allow customers to track only by exact order number + phone.
-- Return limited fields only; does not grant table-wide SELECT access.
create or replace function public.track_repair_request(p_order_number text, p_phone text)
returns table(order_number text, appliance text, brand text, status text, updated_at timestamptz)
language sql
security definer
set search_path = public
as $$
  select r.order_number, r.appliance, r.brand, r.status, r.updated_at
  from public.repair_requests r
  where upper(trim(r.order_number)) = upper(trim(p_order_number))
    and regexp_replace(r.phone, '[^0-9]', '', 'g') = regexp_replace(p_phone, '[^0-9]', '', 'g')
  limit 1;
$$;
revoke all on function public.track_repair_request(text,text) from public;
grant execute on function public.track_repair_request(text,text) to anon, authenticated;

-- Automatically update timestamp on dashboard edits
create or replace function public.set_repair_updated_at()
returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end;
$$;
drop trigger if exists repair_requests_updated_at on public.repair_requests;
create trigger repair_requests_updated_at before update on public.repair_requests
for each row execute function public.set_repair_updated_at();
