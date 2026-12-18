-- Flash Culture : backend duels 1 contre 1 (Supabase)
-- À exécuter une seule fois dans Supabase > SQL Editor.

create table if not exists public.duel_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  nickname text not null default 'Joueur',
  rank_index integer not null default 0 check (rank_index between 0 and 7),
  points integer not null default 0 check (points between 0 and 100),
  updated_at timestamptz not null default now()
);

create table if not exists public.duel_queue (
  user_id uuid primary key references auth.users(id) on delete cascade,
  nickname text not null,
  duration integer not null check (duration in (1, 2, 5)),
  questions jsonb not null,
  joined_at timestamptz not null default now()
);

create table if not exists public.duel_matches (
  id uuid primary key default gen_random_uuid(),
  player_one uuid not null references auth.users(id),
  player_two uuid not null references auth.users(id),
  duration integer not null,
  questions jsonb not null,
  status text not null default 'playing' check (status in ('playing', 'finished')),
  player_one_score integer,
  player_two_score integer,
  player_one_elapsed_ms integer,
  player_two_elapsed_ms integer,
  winner_id uuid,
  points_change_one integer not null default 0,
  points_change_two integer not null default 0,
  created_at timestamptz not null default now(),
  finished_at timestamptz
);

alter table public.duel_profiles enable row level security;
alter table public.duel_queue enable row level security;
alter table public.duel_matches enable row level security;

drop policy if exists "read own duel profile" on public.duel_profiles;
create policy "read own duel profile" on public.duel_profiles
  for select to authenticated using (auth.uid() = user_id);

drop policy if exists "read own duel matches" on public.duel_matches;
create policy "read own duel matches" on public.duel_matches
  for select to authenticated using (auth.uid() = player_one or auth.uid() = player_two);

-- Les écritures passent uniquement par les fonctions ci-dessous.
revoke all on public.duel_queue from anon, authenticated;
revoke insert, update, delete on public.duel_matches from anon, authenticated;
revoke insert, update, delete on public.duel_profiles from anon, authenticated;
grant select on public.duel_profiles, public.duel_matches to authenticated;

create or replace function public.join_duel_queue(
  p_nickname text,
  p_duration integer,
  p_questions jsonb
) returns uuid
language plpgsql security definer set search_path = public
as $$
declare
  v_me uuid := auth.uid();
  v_opponent public.duel_queue%rowtype;
  v_match_id uuid;
begin
  if v_me is null then raise exception 'Connexion requise'; end if;
  if p_duration not in (1, 2, 5) then raise exception 'Durée invalide'; end if;
  if jsonb_typeof(p_questions) <> 'array' or jsonb_array_length(p_questions) = 0 then
    raise exception 'Questions invalides';
  end if;

  insert into public.duel_profiles(user_id, nickname)
  values (v_me, left(coalesce(nullif(trim(p_nickname), ''), 'Joueur'), 18))
  on conflict (user_id) do update set nickname = excluded.nickname, updated_at = now();

  delete from public.duel_queue where joined_at < now() - interval '3 minutes';

  select * into v_opponent
  from public.duel_queue
  where duration = p_duration and user_id <> v_me and joined_at >= now() - interval '3 minutes'
  order by joined_at
  limit 1
  for update skip locked;

  if v_opponent.user_id is not null then
    delete from public.duel_queue where user_id = v_opponent.user_id;
    delete from public.duel_queue where user_id = v_me;
    insert into public.duel_matches(player_one, player_two, duration, questions)
    values (v_opponent.user_id, v_me, p_duration, v_opponent.questions)
    returning id into v_match_id;
    return v_match_id;
  end if;

  insert into public.duel_queue(user_id, nickname, duration, questions, joined_at)
  values (v_me, left(coalesce(nullif(trim(p_nickname), ''), 'Joueur'), 18), p_duration, p_questions, now())
  on conflict (user_id) do update set
    nickname = excluded.nickname,
    duration = excluded.duration,
    questions = excluded.questions,
    joined_at = excluded.joined_at;
  return null;
end;
$$;

create or replace function public.leave_duel_queue() returns void
language plpgsql security definer set search_path = public
as $$
begin
  delete from public.duel_queue where user_id = auth.uid();
end;
$$;

create or replace function public.apply_duel_points(p_user uuid, p_delta integer) returns void
language plpgsql security definer set search_path = public
as $$
declare v_rank integer; v_points integer;
begin
  select rank_index, points into v_rank, v_points
  from public.duel_profiles where user_id = p_user for update;
  if not found then return; end if;
  v_points := v_points + p_delta;
  while v_points >= 100 and v_rank < 7 loop
    v_points := v_points - 100;
    v_rank := v_rank + 1;
  end loop;
  if v_rank = 7 then v_points := least(v_points, 100); end if;
  while v_points < 0 and v_rank > 0 loop
    v_rank := v_rank - 1;
    v_points := 75 + v_points;
  end loop;
  v_points := greatest(0, least(100, v_points));
  update public.duel_profiles set rank_index = v_rank, points = v_points, updated_at = now()
  where user_id = p_user;
end;
$$;

create or replace function public.submit_duel_result(
  p_match_id uuid,
  p_score integer,
  p_elapsed_ms integer
) returns void
language plpgsql security definer set search_path = public
as $$
declare
  v_me uuid := auth.uid();
  v_match public.duel_matches%rowtype;
  v_winner uuid;
  v_diff integer;
  v_max integer;
  v_win_points integer;
  v_loss_points integer;
begin
  if v_me is null then raise exception 'Connexion requise'; end if;
  select * into v_match from public.duel_matches where id = p_match_id for update;
  if not found or (v_me <> v_match.player_one and v_me <> v_match.player_two) then
    raise exception 'Duel introuvable';
  end if;
  if v_match.status = 'finished' then return; end if;
  if (v_me = v_match.player_one and v_match.player_one_score is not null)
     or (v_me = v_match.player_two and v_match.player_two_score is not null) then
    raise exception 'Résultat déjà envoyé';
  end if;
  if p_score < 0 or p_score > jsonb_array_length(v_match.questions) or p_elapsed_ms < 0 then
    raise exception 'Résultat invalide';
  end if;

  if v_me = v_match.player_one then
    update public.duel_matches set player_one_score = p_score, player_one_elapsed_ms = p_elapsed_ms where id = p_match_id;
  else
    update public.duel_matches set player_two_score = p_score, player_two_elapsed_ms = p_elapsed_ms where id = p_match_id;
  end if;
  select * into v_match from public.duel_matches where id = p_match_id for update;

  if v_match.player_one_score is null or v_match.player_two_score is null then return; end if;
  if v_match.player_one_score > v_match.player_two_score then
    v_winner := v_match.player_one;
  elsif v_match.player_two_score > v_match.player_one_score then
    v_winner := v_match.player_two;
  elsif v_match.player_one_elapsed_ms < v_match.player_two_elapsed_ms then
    v_winner := v_match.player_one;
  elsif v_match.player_two_elapsed_ms < v_match.player_one_elapsed_ms then
    v_winner := v_match.player_two;
  else
    v_winner := null;
  end if;

  if v_winner is not null then
    v_diff := abs(v_match.player_one_score - v_match.player_two_score);
    v_max := greatest(jsonb_array_length(v_match.questions), 1);
    v_win_points := least(75, 25 + round(50.0 * v_diff / v_max)::integer);
    v_loss_points := -(least(30, 10 + round(20.0 * v_diff / v_max)::integer));
    if v_winner = v_match.player_one then
      perform public.apply_duel_points(v_match.player_one, v_win_points);
      perform public.apply_duel_points(v_match.player_two, v_loss_points);
      update public.duel_matches set winner_id = v_winner, points_change_one = v_win_points,
        points_change_two = v_loss_points, status = 'finished', finished_at = now() where id = p_match_id;
    else
      perform public.apply_duel_points(v_match.player_two, v_win_points);
      perform public.apply_duel_points(v_match.player_one, v_loss_points);
      update public.duel_matches set winner_id = v_winner, points_change_one = v_loss_points,
        points_change_two = v_win_points, status = 'finished', finished_at = now() where id = p_match_id;
    end if;
  else
    update public.duel_matches set winner_id = null, status = 'finished', finished_at = now() where id = p_match_id;
  end if;
end;
$$;

revoke all on function public.join_duel_queue(text, integer, jsonb) from public, anon, authenticated;
revoke all on function public.leave_duel_queue() from public, anon, authenticated;
revoke all on function public.submit_duel_result(uuid, integer, integer) from public, anon, authenticated;
revoke all on function public.apply_duel_points(uuid, integer) from public, anon, authenticated;
grant execute on function public.join_duel_queue(text, integer, jsonb) to authenticated;
grant execute on function public.leave_duel_queue() to authenticated;
grant execute on function public.submit_duel_result(uuid, integer, integer) to authenticated;
