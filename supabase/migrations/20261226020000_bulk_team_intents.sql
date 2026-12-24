-- Pending intentions never grant active membership. Revert by disabling callers;
-- preserve this table for audit/export before removing it.
create table public.team_assignment_intents (
 club_id uuid not null references public.clubs(id),
 athlete_id uuid not null references public.athletes(id),
 team_id uuid not null references public.teams(id),
 created_by uuid not null references public.profiles(id),
 created_at timestamptz not null default now(),
 primary key(athlete_id,team_id)
);
alter table public.team_assignment_intents enable row level security;
revoke all on public.team_assignment_intents from public,anon,authenticated;
grant select,delete on public.team_assignment_intents to authenticated;
create policy intentions_admin on public.team_assignment_intents for all to authenticated
 using(public.is_club_admin(club_id)) with check(public.is_club_admin(club_id));
create function public.save_team_assignment_intent(p_club uuid,p_athlete uuid,p_team uuid)
returns void language plpgsql security definer set search_path=public as $$
begin
 if not public.is_club_admin(p_club) then raise exception 'Yönetici yetkisi gerekli' using errcode='42501'; end if;
 if not exists(select 1 from athletes where id=p_athlete and club_id=p_club)
 or not exists(select 1 from teams where id=p_team and club_id=p_club) then raise exception 'Kulüp uyuşmuyor';end if;
 insert into team_assignment_intents(club_id,athlete_id,team_id,created_by)
 values(p_club,p_athlete,p_team,auth.uid()) on conflict do nothing;
end $$;
-- Serialized, atomic move: failure to insert destination rolls back source removal.
create function public.manage_training_team(p_club uuid,p_athlete uuid,p_team uuid,p_action text,p_source uuid default null)
returns text language plpgsql security definer set search_path=public as $$
declare s text; existing boolean;
begin
 if not public.is_club_admin(p_club) then raise exception 'Yönetici yetkisi gerekli' using errcode='42501';end if;
 perform 1 from athletes where id=p_athlete and club_id=p_club for update;
 if not found then raise exception 'Sporcu kulübü uyuşmuyor';end if;
 select sport_code into s from teams where id=p_team and club_id=p_club;
 if not found then raise exception 'Takım kulübü uyuşmuyor';end if;
 if p_action not in ('add','remove','move') then raise exception 'Geçersiz işlem';end if;
 if p_action='remove' then
 delete from team_memberships where athlete_id=p_athlete and team_id=p_team;
 return 'removed';end if;
 if p_action='move' and (p_source is null or p_source=p_team or not exists(select 1 from teams where id=p_source and club_id=p_club)) then raise exception 'Kaynak takım geçersiz';end if;
 perform public._club_require_team_athlete(p_athlete,p_club,s);
 select exists(select 1 from team_memberships where athlete_id=p_athlete and team_id=p_team) into existing;
 if not existing then insert into team_memberships(athlete_id,team_id) values(p_athlete,p_team);end if;
 if p_action='move' then delete from team_memberships where athlete_id=p_athlete and team_id=p_source;end if;
 delete from team_assignment_intents where athlete_id=p_athlete and team_id=p_team;
 return case when existing then 'existing' else 'added' end;
end $$;
revoke all on function public.save_team_assignment_intent(uuid,uuid,uuid),public.manage_training_team(uuid,uuid,uuid,text,uuid) from public,anon,authenticated;
grant execute on function public.save_team_assignment_intent(uuid,uuid,uuid),public.manage_training_team(uuid,uuid,uuid,text,uuid) to authenticated;
