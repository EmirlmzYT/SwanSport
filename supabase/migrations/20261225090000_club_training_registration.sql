-- Club training enrollment is independent of federation competition licensing.
-- Official roster checks continue to require athlete_sport_registrations.
create table public.club_training_registrations (
  athlete_id uuid not null references public.athletes(id) on delete cascade,
  club_id uuid not null references public.clubs(id) on delete cascade,
  sport_code text not null references public.sports(code),
  membership_kind text not null check (membership_kind in ('trial', 'academy')),
  valid_until date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (athlete_id, sport_code),
  constraint trial_has_end_date check (membership_kind <> 'trial' or valid_until is not null)
);

create index club_training_registrations_club_idx
  on public.club_training_registrations(club_id, sport_code);

create or replace function public._club_training_registration_guard()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if not exists (select 1 from public.athletes a
    where a.id = new.athlete_id and a.club_id = new.club_id) then
    raise exception 'Sporcu/kulüp uyuşmuyor';
  end if;
  if tg_op = 'UPDATE' and (new.athlete_id, new.club_id, new.sport_code)
    is distinct from (old.athlete_id, old.club_id, old.sport_code) then
    raise exception 'Branş kaydı başka sporcuya veya kulübe taşınamaz';
  end if;
  perform public._c1_actor_for_club(new.club_id);
  return new;
end $$;

create trigger club_training_registration_guard
before insert or update on public.club_training_registrations
for each row execute function public._club_training_registration_guard();

alter table public.club_training_registrations enable row level security;
create policy club_training_registration_read
  on public.club_training_registrations for select to authenticated
  using (public.is_club_staff(club_id) or exists (
    select 1 from public.athletes a where a.id = athlete_id
      and (a.profile_id = auth.uid() or public.is_guardian_of(a.id))));
create policy club_training_registration_write
  on public.club_training_registrations for all to authenticated
  using (public.is_club_staff(club_id))
  with check (public.is_club_staff(club_id));
grant select, insert, update, delete on public.club_training_registrations to authenticated;
revoke all on function public._club_training_registration_guard() from public, anon, authenticated;

create or replace function public._club_require_team_athlete(
  p_athlete uuid, p_club uuid, p_sport text)
returns void language plpgsql security definer set search_path = public as $$
declare a public.athletes;
begin
  select * into a from public.athletes
  where id = p_athlete and club_id = p_club;
  if not found then raise exception 'Sporcu/kulüp uyuşmuyor'; end if;

  if exists (select 1 from public.athlete_sport_registrations r
    where r.athlete_id = p_athlete and r.club_id = p_club
      and r.sport_code = p_sport
      and r.expires_on >= (now() at time zone 'Europe/Istanbul')::date) then
    perform public._c1_require_athlete(p_athlete, p_club, p_sport);
    return;
  end if;

  if not exists (select 1 from public.club_training_registrations r
    where r.athlete_id = p_athlete and r.club_id = p_club
      and r.sport_code = p_sport
      and (r.valid_until is null or
        r.valid_until >= (now() at time zone 'Europe/Istanbul')::date)) then
    raise exception 'Geçerli kulüp içi branş kaydı gerekli';
  end if;
  if a.birth_date is null or a.birth_date >
    ((now() at time zone 'Europe/Istanbul')::date - interval '18 years')::date then
    perform public._c1_require_guardian(p_athlete);
  end if;
end $$;
revoke all on function public._club_require_team_athlete(uuid, uuid, text)
  from public, anon, authenticated;

create or replace function public._club_team_member_guard()
returns trigger language plpgsql security definer set search_path = public as $$
declare v_club uuid; v_sport text; v_old_club uuid;
begin
  select t.club_id, coalesce(t.sport_code, c.sport_code)
    into v_club, v_sport from public.teams t
    join public.clubs c on c.id = t.club_id where t.id = new.team_id;
  if v_club is null then raise exception 'Takım bulunamadı'; end if;
  perform public._c1_actor_for_club(v_club);
  if tg_op = 'UPDATE' then
    if (new.team_id, new.athlete_id, new.season_id)
      is not distinct from (old.team_id, old.athlete_id, old.season_id) then
      return new;
    end if;
    select club_id into v_old_club from public.teams where id = old.team_id;
    if v_old_club is distinct from v_club then
      perform public._c1_actor_for_club(v_old_club);
    end if;
  end if;
  perform public._club_require_team_athlete(new.athlete_id, v_club, v_sport);
  return new;
end $$;
revoke all on function public._club_team_member_guard()
  from public, anon, authenticated;
drop trigger if exists c1_team_member_guard on public.team_memberships;
create trigger c1_team_member_guard before insert or update
  on public.team_memberships for each row
  execute function public._club_team_member_guard();

create function public.club_athlete_training_status(p_athlete uuid, p_team uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare a public.athletes; v_club public.club_training_registrations;
  v_license public.athlete_sport_registrations;
  v_team_club uuid; v_sport text;
  v_today date := (now() at time zone 'Europe/Istanbul')::date;
  v_guardian_required boolean;
begin
  select * into a from public.athletes where id = p_athlete;
  if not found then raise exception 'Sporcu bulunamadı'; end if;
  select t.club_id, coalesce(t.sport_code, c.sport_code)
    into v_team_club, v_sport from public.teams t
    join public.clubs c on c.id = t.club_id where t.id = p_team;
  if v_team_club is distinct from a.club_id then
    raise exception 'Sporcu/takım kulübü uyuşmuyor';
  end if;
  if not (public.is_club_staff(a.club_id) or a.profile_id = auth.uid()
    or public.is_guardian_of(a.id)) then
    raise exception 'Bu sporcuyu görüntüleme yetkiniz yok' using errcode = '42501';
  end if;
  select * into v_club from public.club_training_registrations
    where athlete_id = a.id and club_id = a.club_id and sport_code = v_sport;
  select * into v_license from public.athlete_sport_registrations
    where athlete_id = a.id and club_id = a.club_id and sport_code = v_sport;
  v_guardian_required := a.birth_date is null or
    a.birth_date > (v_today - interval '18 years')::date;
  return jsonb_build_object(
    'sport_code', v_sport,
    'membership_kind', v_club.membership_kind,
    'club_valid_until', v_club.valid_until,
    'club_registration_active', v_club.athlete_id is not null and
      (v_club.valid_until is null or v_club.valid_until >= v_today),
    'license_status', case when v_license.athlete_id is null then 'none'
      when v_license.expires_on < v_today then 'expired' else 'licensed' end,
    'license_expires_on', v_license.expires_on,
    'guardian_required', v_guardian_required,
    'guardian_linked', not v_guardian_required or public._c1_live_guardian(a.id)
  );
end $$;
revoke all on function public.club_athlete_training_status(uuid, uuid)
  from public, anon, authenticated;
grant execute on function public.club_athlete_training_status(uuid, uuid)
  to authenticated;
