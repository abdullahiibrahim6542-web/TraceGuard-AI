-- Run this in Supabase SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text unique not null,
  display_name text,
  role text not null default 'user' check (role in ('user','admin')),
  created_at timestamptz not null default now()
);

create table if not exists public.devices (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null check (char_length(name) between 1 and 80),
  platform text not null check (platform in ('Android','Windows','Linux','Other')),
  status text not null default 'pending' check (status in ('pending','online','offline','lost')),
  last_seen_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.device_locations (
  id uuid primary key default gen_random_uuid(),
  device_id uuid not null references public.devices(id) on delete cascade,
  owner_id uuid not null references auth.users(id) on delete cascade,
  latitude double precision not null check (latitude between -90 and 90),
  longitude double precision not null check (longitude between -180 and 180),
  accuracy_m double precision,
  recorded_at timestamptz not null default now()
);

create table if not exists public.location_permissions (
  device_id uuid primary key references public.devices(id) on delete cascade,
  owner_id uuid not null references auth.users(id) on delete cascade,
  granted boolean not null default false,
  updated_at timestamptz not null default now()
);

create table if not exists public.device_events (
  id uuid primary key default gen_random_uuid(),
  device_id uuid not null references public.devices(id) on delete cascade,
  owner_id uuid not null references auth.users(id) on delete cascade,
  event_type text not null,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.subscriptions (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  plan text not null default 'free',
  status text not null default 'active',
  created_at timestamptz not null default now()
);

create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  body text not null,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references auth.users(id) on delete set null,
  action text not null,
  target_id uuid,
  created_at timestamptz not null default now()
);

-- Create profile automatically after signup. Admin role is assigned only to the exact verified email.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles (id,email,role)
  values (new.id, lower(new.email), 'user')
  on conflict (id) do update set email = excluded.email;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.devices enable row level security;
alter table public.device_locations enable row level security;
alter table public.location_permissions enable row level security;
alter table public.device_events enable row level security;
alter table public.subscriptions enable row level security;
alter table public.notifications enable row level security;
alter table public.audit_logs enable row level security;

-- Users can see and update their own profile, but cannot promote themselves.
drop policy if exists "profile select own" on public.profiles;
create policy "profile select own" on public.profiles for select to authenticated using (id = auth.uid());
drop policy if exists "profile update own" on public.profiles;
create policy "profile update own" on public.profiles for update to authenticated using (id = auth.uid()) with check (id = auth.uid() and role = (select p.role from public.profiles p where p.id = auth.uid()));

drop policy if exists "devices own access" on public.devices;
create policy "devices own access" on public.devices for all to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());
drop policy if exists "locations own access" on public.device_locations;
create policy "locations own access" on public.device_locations for all to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());
drop policy if exists "permissions own access" on public.location_permissions;
create policy "permissions own access" on public.location_permissions for all to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());
drop policy if exists "events own access" on public.device_events;
create policy "events own access" on public.device_events for all to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());
drop policy if exists "subscriptions own access" on public.subscriptions;
create policy "subscriptions own access" on public.subscriptions for select to authenticated using (owner_id = auth.uid());
drop policy if exists "notifications own access" on public.notifications;
create policy "notifications own access" on public.notifications for all to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());
drop policy if exists "audit own access" on public.audit_logs;
create policy "audit own access" on public.audit_logs for select to authenticated using (actor_id = auth.uid());

-- After the primary admin has signed up and completed email verification,
-- the project owner must run the following statement in SQL Editor:
-- update public.profiles p set role = 'admin'
-- from auth.users u
-- where p.id = u.id
--   and lower(p.email) = 'abdullahiibrahim6542@gmail.com'
--   and u.email_confirmed_at is not null;
--
-- NOTE: admin-wide management APIs must be implemented in server-side routes
-- with verified claims. Do not expose the service-role key in browser code.
