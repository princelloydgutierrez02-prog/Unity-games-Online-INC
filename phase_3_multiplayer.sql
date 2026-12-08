-- PHASE 3: online game rooms and invite-based joining.
-- Run after schema.sql and phase_1b_admin_approval.sql.
-- Enable Realtime for public.game_room_players in Supabase Dashboard > Database > Publications.

create table if not exists public.game_rooms (
  id uuid primary key default gen_random_uuid(),
  host_user_id uuid not null references auth.users(id) on delete cascade,
  room_name text not null check (char_length(room_name) between 2 and 60),
  game_type text not null check (game_type in (
    'tic_tac_toe','chess','ludo','checkers','basketball_2v2',
    'badminton_2v2','tennis_2v2'
  )),
  max_players integer not null check (max_players in (2,4)),
  is_private boolean not null default false,
  invite_code text not null unique,
  status text not null default 'waiting'
    check (status in ('waiting','playing','finished','cancelled')),
  created_at timestamptz not null default now()
);

create table if not exists public.game_room_players (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references public.game_rooms(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  display_name text not null,
  role text not null default 'player' check (role in ('host','player')),
  joined_at timestamptz not null default now(),
  unique(room_id, user_id)
);

alter table public.game_rooms enable row level security;
alter table public.game_room_players enable row level security;

-- Security-definer membership check avoids recursive RLS policies on player rows.
create or replace function public.is_game_room_member(p_room_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.game_room_players
    where room_id = p_room_id and user_id = auth.uid()
  );
$$;
revoke all on function public.is_game_room_member(uuid) from public;
grant execute on function public.is_game_room_member(uuid) to authenticated;

-- Public users may browse public waiting rooms; private room details are hidden.
create policy "Browse public waiting rooms"
on public.game_rooms for select to authenticated
using (is_private = false and status = 'waiting');

create policy "Players can see their own rooms"
on public.game_rooms for select to authenticated
using (public.is_game_room_member(id));

create policy "Players can see participants in joined rooms"
on public.game_room_players for select to authenticated
using (public.is_game_room_member(room_id));

-- No direct client insert/update/delete policies: room membership changes go through RPCs.
create or replace function public.create_game_room(
  p_game_type text,
  p_room_name text,
  p_max_players integer default 2,
  p_is_private boolean default false
)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  caller uuid := auth.uid();
  room_id uuid;
  code text;
  player_name text;
begin
  if caller is null then raise exception 'Sign in is required'; end if;
  if p_game_type not in ('tic_tac_toe','chess','ludo','checkers','basketball_2v2','badminton_2v2','tennis_2v2') then
    raise exception 'Unsupported game type';
  end if;
  if p_max_players not in (2,4) then raise exception 'Room size must be 2 or 4'; end if;
  if char_length(trim(p_room_name)) < 2 or char_length(trim(p_room_name)) > 60 then
    raise exception 'Room name must be 2 to 60 characters';
  end if;

  select coalesce(full_name, 'Player') into player_name
  from public.profiles where id = caller;
  if player_name is null then player_name := 'Player'; end if;

  loop
    code := upper(substr(encode(gen_random_bytes(5), 'hex'), 1, 6));
    exit when not exists (select 1 from public.game_rooms where invite_code = code);
  end loop;

  insert into public.game_rooms(host_user_id, room_name, game_type, max_players, is_private, invite_code)
  values (caller, trim(p_room_name), p_game_type, p_max_players, p_is_private, code)
  returning id into room_id;

  insert into public.game_room_players(room_id, user_id, display_name, role)
  values (room_id, caller, player_name, 'host');

  return jsonb_build_object('room_id', room_id, 'room_name', trim(p_room_name),
    'game_type', p_game_type, 'invite_code', code, 'max_players', p_max_players, 'status', 'waiting');
end;
$$;

create or replace function public.join_game_room(p_invite_code text)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  caller uuid := auth.uid();
  target public.game_rooms%rowtype;
  player_name text;
  current_count integer;
begin
  if caller is null then raise exception 'Sign in is required'; end if;

  select * into target from public.game_rooms
  where invite_code = upper(trim(p_invite_code))
  for update;
  if not found then raise exception 'Room not found'; end if;
  if target.status <> 'waiting' then raise exception 'Room is no longer accepting players'; end if;

  if exists (select 1 from public.game_room_players where room_id = target.id and user_id = caller) then
    return jsonb_build_object('room_id', target.id, 'room_name', target.room_name,
      'game_type', target.game_type, 'invite_code', target.invite_code, 'status', target.status);
  end if;

  select count(*) into current_count from public.game_room_players where room_id = target.id;
  if current_count >= target.max_players then raise exception 'Room is full'; end if;

  select coalesce(full_name, 'Player') into player_name from public.profiles where id = caller;
  if player_name is null then player_name := 'Player'; end if;

  insert into public.game_room_players(room_id, user_id, display_name, role)
  values (target.id, caller, player_name, 'player');

  return jsonb_build_object('room_id', target.id, 'room_name', target.room_name,
    'game_type', target.game_type, 'invite_code', target.invite_code, 'status', target.status);
end;
$$;

create or replace function public.join_public_game_room(p_room_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  caller uuid := auth.uid();
  target public.game_rooms%rowtype;
  player_name text;
  current_count integer;
begin
  if caller is null then raise exception 'Sign in is required'; end if;
  select * into target from public.game_rooms
  where id = p_room_id and is_private = false
  for update;
  if not found or target.status <> 'waiting' then raise exception 'Public room not found or no longer open'; end if;

  if exists (select 1 from public.game_room_players where room_id = target.id and user_id = caller) then
    return jsonb_build_object('room_id', target.id, 'room_name', target.room_name,
      'game_type', target.game_type, 'status', target.status);
  end if;

  select count(*) into current_count from public.game_room_players where room_id = target.id;
  if current_count >= target.max_players then raise exception 'Room is full'; end if;
  select coalesce(full_name, 'Player') into player_name from public.profiles where id = caller;
  if player_name is null then player_name := 'Player'; end if;

  insert into public.game_room_players(room_id, user_id, display_name, role)
  values (target.id, caller, player_name, 'player');

  return jsonb_build_object('room_id', target.id, 'room_name', target.room_name,
    'game_type', target.game_type, 'status', target.status);
end;
$$;

create or replace function public.leave_game_room(p_room_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  caller uuid := auth.uid();
  host_id uuid;
begin
  if caller is null then raise exception 'Sign in is required'; end if;
  select host_user_id into host_id from public.game_rooms where id = p_room_id for update;
  if not found then return; end if;

  delete from public.game_room_players where room_id = p_room_id and user_id = caller;
  if host_id = caller then
    update public.game_rooms set status = 'cancelled' where id = p_room_id;
  elsif not exists (select 1 from public.game_room_players where room_id = p_room_id) then
    update public.game_rooms set status = 'cancelled' where id = p_room_id;
  end if;
end;
$$;

revoke all on function public.create_game_room(text,text,integer,boolean) from public;
revoke all on function public.join_game_room(text) from public;
revoke all on function public.join_public_game_room(uuid) from public;
revoke all on function public.leave_game_room(uuid) from public;
grant execute on function public.create_game_room(text,text,integer,boolean) to authenticated;
grant execute on function public.join_game_room(text) to authenticated;
grant execute on function public.join_public_game_room(uuid) to authenticated;
grant execute on function public.leave_game_room(uuid) to authenticated;

grant select on public.game_rooms to authenticated;
grant select on public.game_room_players to authenticated;

-- Configure Realtime:
-- Supabase Dashboard > Database > Publications > supabase_realtime
-- Add public.game_room_players. Do not expose invite codes in public room listings.
