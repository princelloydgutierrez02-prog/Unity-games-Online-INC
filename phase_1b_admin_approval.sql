-- PHASE 1B: scoped Lokal admin roles and member approval workflow.
-- Run after supabase/schema.sql. Review and adapt the admin onboarding process
-- with the authorized organization before production deployment.

create table if not exists public.admin_roles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  role_title text not null check (role_title in ('destinado','pangulo_kapisanan','katiwala_purok')),
  lokal text not null,
  district text,
  purok_group text,
  active boolean not null default true,
  granted_by uuid references auth.users(id),
  granted_at timestamptz not null default now(),
  unique(user_id, role_title, lokal, purok_group)
);

create table if not exists public.membership_audit (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles(id) on delete cascade,
  action text not null check (action in ('approved','rejected','reference_revoked')),
  performed_by uuid not null references auth.users(id),
  reason text,
  reference_code text,
  created_at timestamptz not null default now()
);

alter table public.admin_roles enable row level security;
alter table public.membership_audit enable row level security;

-- Users cannot grant themselves admin privileges.
-- Provision the first admin only through a trusted owner-controlled process.
create policy "Admins can view own role"
on public.admin_roles for select to authenticated
using (user_id = auth.uid());

create policy "Users can view own membership audit"
on public.membership_audit for select to authenticated
using (exists (
  select 1 from public.profiles p
  where p.id = membership_audit.profile_id and p.id = auth.uid()
));

create or replace function public.approve_member_application(p_profile_id uuid)
returns text
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  caller uuid := auth.uid();
  applicant public.profiles%rowtype;
  admin_record public.admin_roles%rowtype;
  new_code text;
begin
  if caller is null then
    raise exception 'Authentication required';
  end if;

  select * into applicant
  from public.profiles
  where id = p_profile_id
  for update;

  if not found then
    raise exception 'Application not found';
  end if;

  if applicant.account_type <> 'member' then
    raise exception 'Only member applications can be approved';
  end if;

  if applicant.approval_status <> 'pending' then
    raise exception 'Application is not pending';
  end if;

  select * into admin_record
  from public.admin_roles
  where user_id = caller
    and active = true
    and lower(lokal) = lower(applicant.lokal)
    and (district is null or lower(district) = lower(applicant.district))
    and (
      role_title in ('destinado','pangulo_kapisanan')
      or (role_title = 'katiwala_purok'
          and lower(coalesce(purok_group,'')) = lower(coalesce(applicant.purok_group,'')))
    )
  limit 1;

  if not found then
    raise exception 'No active admin permission for this applicant Lokal/Purok';
  end if;

  loop
    new_code := 'INC' || lpad(floor(random() * 100000000000)::bigint::text, 11, '0');
    exit when not exists (select 1 from public.profiles where reference_code = new_code);
  end loop;

  update public.profiles
  set approval_status = 'approved',
      reference_code = new_code
  where id = p_profile_id;

  insert into public.membership_audit(profile_id, action, performed_by, reference_code)
  values (p_profile_id, 'approved', caller, new_code);

  return new_code;
end;
$$;

create or replace function public.reject_member_application(p_profile_id uuid, p_reason text default null)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  caller uuid := auth.uid();
  applicant public.profiles%rowtype;
begin
  if caller is null then raise exception 'Authentication required'; end if;

  select * into applicant from public.profiles
  where id = p_profile_id for update;

  if not found or applicant.account_type <> 'member' or applicant.approval_status <> 'pending' then
    raise exception 'Pending member application not found';
  end if;

  if not exists (
    select 1 from public.admin_roles ar
    where ar.user_id = caller and ar.active = true
      and lower(ar.lokal) = lower(applicant.lokal)
      and (ar.district is null or lower(ar.district) = lower(applicant.district))
      and (ar.role_title in ('destinado','pangulo_kapisanan')
        or (ar.role_title = 'katiwala_purok'
          and lower(coalesce(ar.purok_group,'')) = lower(coalesce(applicant.purok_group,''))))
  ) then
    raise exception 'No active admin permission for this applicant Lokal/Purok';
  end if;

  update public.profiles set approval_status = 'rejected', reference_code = null
  where id = p_profile_id;

  insert into public.membership_audit(profile_id, action, performed_by, reason)
  values (p_profile_id, 'rejected', caller, p_reason);
end;
$$;

revoke all on function public.approve_member_application(uuid) from public;
revoke all on function public.reject_member_application(uuid, text) from public;
grant execute on function public.approve_member_application(uuid) to authenticated;
grant execute on function public.reject_member_application(uuid, text) to authenticated;

-- IMPORTANT:
-- Bootstrap admin_roles only after verifying the person's authority offline
-- through an approved organizational process. Execute an owner-reviewed INSERT
-- from the Supabase SQL editor using the correct auth.users UUID and exact scope.
-- Never expose a service_role key in the mobile application.
