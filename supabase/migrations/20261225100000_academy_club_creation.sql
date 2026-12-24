-- Non-federated academies use the existing club and membership model.
-- Official create_club and federation registration remain unchanged.
alter table public.clubs add column club_kind text not null default 'official'
  check (club_kind in ('official', 'academy'));
create unique index academy_club_owner_name_unique
  on public.clubs(created_by, lower(trim(name))) where club_kind = 'academy';

create or replace function public._c1_require_member(
  p_profile uuid, p_club uuid, p_role text, p_team uuid, p_level int)
returns void language plpgsql security definer set search_path = public as $$
declare v_sport text; v_child uuid;
begin
  perform public._c1_require_identity(p_profile);
  select coalesce(t.sport_code, c.sport_code) into v_sport from public.clubs c
    left join public.teams t on t.id = p_team and t.club_id = c.id
    where c.id = p_club;
  if p_team is not null and not exists(select 1 from public.teams t
    where t.id = p_team and t.club_id = p_club) then
    raise exception 'Takım kulübü uyuşmuyor';
  end if;
  if p_role = 'parent' then
    if not exists(select 1 from public.guardians g
      join public.athletes a on a.id = g.athlete_id
      where g.profile_id = p_profile and a.club_id = p_club
        and public._c1_live_guardian(a.id)) then
      raise exception 'Veli için doğrulanmış kimlik ve geçerli davet bağı gerekli';
    end if;
    perform public._c1_require_guardian(g.athlete_id) from public.guardians g
      join public.athletes a on a.id = g.athlete_id
      where g.profile_id = p_profile and a.club_id = p_club
        and public._c1_live_guardian(a.id);
    if p_team is not null or p_level is not null then
      raise exception 'Veli takım/antrenör atanamaz';
    end if;
    return;
  end if;
  if p_role = 'club_admin' and p_profile = auth.uid() and p_team is null
    and p_level is null and exists(select 1 from public.clubs c
      where c.id = p_club and c.created_by = p_profile
        and c.club_kind = 'academy' and c.status = 'active') then
    return;
  end if;
  if v_sport is null and p_role = 'club_admin' and p_profile = auth.uid()
    and exists(select 1 from public.clubs c where c.id = p_club
      and c.created_by = p_profile and c.status = 'pending')
    and exists(select 1 from public.profile_credentials c
      where c.profile_id = p_profile and c.kind = 'coach'
        and c.status = 'approved' and c.sport_code is not null
        and c.coach_level >= 2
        and (c.expires_on is null or c.expires_on >=
          (now() at time zone 'Europe/Istanbul')::date)) then
    return;
  end if;
  perform public._c1_require_sport(p_profile, v_sport, p_role);
  if p_role = 'coach' and (p_level is null or p_level < 1
    or p_level > public.coach_level_for_sport(p_profile, v_sport)) then
    raise exception 'Antrenör kademesi onaylı branş belgesini aşamaz';
  end if;
  if p_role = 'athlete' then
    for v_child in select a.id from public.athletes a
      where a.profile_id = p_profile and a.club_id = p_club
        and (a.birth_date is null or a.birth_date >
          ((now() at time zone 'Europe/Istanbul')::date - interval '18 years')::date)
    loop
      perform public._c1_require_guardian(v_child);
    end loop;
  end if;
end $$;
revoke all on function public._c1_require_member(uuid, uuid, text, uuid, int)
  from public, anon, authenticated;

create function public.create_academy_club(
  p_name text, p_short_name text default null, p_city text default null)
returns public.clubs language plpgsql security definer set search_path = public as $$
declare v_club public.clubs; v_name text := trim(p_name);
begin
  perform public._c1_require_identity(auth.uid());
  if v_name is null or length(v_name) not between 3 and 120 then
    raise exception 'Kulüp adı 3–120 karakter olmalı';
  end if;
  perform pg_advisory_xact_lock(hashtextextended(auth.uid()::text || ':' || lower(v_name), 0));
  select * into v_club from public.clubs
    where created_by = auth.uid() and club_kind = 'academy'
      and lower(trim(name)) = lower(v_name) limit 1;
  if found then return v_club; end if;

  insert into public.clubs
    (name, short_name, city, created_by, status, club_kind)
    values (v_name, nullif(trim(p_short_name),''), nullif(trim(p_city),''),
      auth.uid(), 'active', 'academy') returning * into v_club;
  insert into public.club_memberships
    (club_id, profile_id, role, status)
    values (v_club.id, auth.uid(), 'club_admin', 'active');
  return v_club;
end $$;
revoke all on function public.create_academy_club(text, text, text)
  from public, anon, authenticated;
grant execute on function public.create_academy_club(text, text, text)
  to authenticated;
