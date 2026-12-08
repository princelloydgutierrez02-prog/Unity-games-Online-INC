-- Unity Games Online: initial Supabase schema
-- Run in Supabase SQL Editor after creating a project.
-- IMPORTANT: never put the service_role key in the Android app.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  age integer not null check (age between 1 and 120),
  lokal text not null,
  account_type text not null check (account_type in ('member','non-member')),
  district text,
  purok_group text,
  kapisanan text check (kapisanan is null or kapisanan in ('Buklod','Kadiwa','Binhi')),
  destinado_name text,
  nagakay text,
  language text not null default 'filipino',
  approval_status text not null default 'pending'
    check (approval_status in ('pending','approved','rejected','not_applicable')),
  reference_code text unique,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

-- Users may read their own profile. Admin approval policies must be added
-- only after a verified admin-role table and secure approval workflow exist.
create policy "Users can read own profile"
on public.profiles for select
to authenticated
using (auth.uid() = id);

create policy "Users can create own profile"
on public.profiles for insert
to authenticated
with check (
  auth.uid() = id
  and approval_status in ('pending','not_applicable')
  and reference_code is null
);

-- Intentionally no client-side update policy for approval_status/reference_code.
-- A trusted server-side function must approve members, generate INC + 11 digits,
-- and write the reference code. Do not allow users to self-approve.
