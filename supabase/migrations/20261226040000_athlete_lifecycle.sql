-- Independent archive state preserves memberships, attendance and finance.
alter table public.athletes add column archived_at timestamptz;

create table public.athlete_lifecycle_history (
 id uuid primary key default gen_random_uuid(),
 athlete_id uuid not null references public.athletes(id),
 club_id uuid not null references public.clubs(id),
 actor_id uuid references public.profiles(id),
 action text not null,
 happened_at timestamptz not null default now()
);
alter table public.athlete_lifecycle_history enable row level security;
grant select on public.athlete_lifecycle_history to authenticated;
create policy lifecycle_history_read on public.athlete_lifecycle_history
 for select to authenticated using(public.is_club_admin(club_id));

create function public.set_athlete_archive(p_athlete uuid,p_archived boolean)
returns void language plpgsql security definer set search_path=public as $$
declare a public.athletes;
begin
 select * into a from public.athletes where id=p_athlete for update;
 if not found or not public.is_club_admin(a.club_id) then
  raise exception 'Sporcu yönetim yetkisi gerekli' using errcode='42501';
 end if;
 perform public._c1_actor_for_club(a.club_id);
 if p_archived is null then raise exception 'Arşiv durumu gerekli';end if;
 if (a.archived_at is not null)=p_archived then return;end if;
 update public.athletes set archived_at=case when p_archived then now() else null end
 where id=p_athlete;
 insert into public.athlete_lifecycle_history(athlete_id,club_id,actor_id,action)
 values(a.id,a.club_id,auth.uid(),case when p_archived then 'archived' else 'restored' end);
end $$;
revoke all on function public.set_athlete_archive(uuid,boolean) from public,anon;
grant execute on function public.set_athlete_archive(uuid,boolean) to authenticated;

create function public._athlete_archive_team_guard()
returns trigger language plpgsql security definer set search_path=public as $$
begin
 perform 1 from public.athletes where id=new.athlete_id
 and archived_at is null and status='active' for share;
 if not found then raise exception 'Pasif veya arşivlenmiş sporcu takıma eklenemez';end if;
 return new;
end $$;
revoke all on function public._athlete_archive_team_guard() from public,anon,authenticated;
create trigger athlete_archive_team_guard before insert or update of athlete_id,team_id
 on public.team_memberships for each row execute function public._athlete_archive_team_guard();
