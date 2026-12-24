-- Progress stores navigation only; completion is derived from domain records.
create table public.club_setup_progress (
  club_id uuid primary key references public.clubs(id) on delete cascade,
  step integer not null default 0 check(step between 0 and 8),
  updated_by uuid not null references public.profiles(id),
  updated_at timestamptz not null default now()
);
alter table public.club_setup_progress enable row level security;
revoke all on public.club_setup_progress from public, anon, authenticated;
grant select on public.club_setup_progress to authenticated;
create policy setup_admin_read on public.club_setup_progress for select to authenticated
  using(public.is_club_admin(club_id));

create function public.save_club_setup_step(p_club uuid,p_step integer)
returns void language plpgsql security definer set search_path=public as $$
begin
  if auth.uid() is null or not coalesce(public.is_club_admin(p_club),false) then
    raise exception 'Kulüp yönetici yetkisi gerekli';
  end if;
  if p_step is null or p_step not between 0 and 8 then
    raise exception 'Geçersiz kurulum adımı';
  end if;
  insert into public.club_setup_progress(club_id,step,updated_by)
    values(p_club,p_step,auth.uid()) on conflict(club_id) do update
    set step=excluded.step,updated_by=auth.uid(),updated_at=now();
end $$;
revoke all on function public.save_club_setup_step(uuid,integer) from public,anon;
grant execute on function public.save_club_setup_step(uuid,integer) to authenticated;

create function public.club_setup_snapshot(p_club uuid)
returns jsonb language plpgsql security definer set search_path=public as $$
declare c public.clubs;
begin
  if auth.uid() is null or not coalesce(public.is_club_admin(p_club),false) then
    raise exception 'Kulüp yönetici yetkisi gerekli';
  end if;
  select * into strict c from public.clubs where id=p_club;
  return jsonb_build_object(
    'step',coalesce((select step from public.club_setup_progress where club_id=p_club),0),
    'name',c.name,
    'details',c.city is not null and c.district is not null and c.phone is not null and c.email is not null,
    'identity',c.logo_path is not null,
    'sports',(select count(*) from public.club_training_sports where club_id=p_club),
    'teams',(select count(*) from public.teams where club_id=p_club),
    'staff',(select count(*) from public.club_memberships where club_id=p_club and role='coach' and status='active'),
    'athletes',(select count(*) from public.athletes where club_id=p_club),
    'active_athletes',(select count(*) from public.athletes where club_id=p_club and status='active'),
    'guardian_pending',(select count(*) from public.athletes a where a.club_id=p_club
      and (a.birth_date is null or a.birth_date > current_date - interval '18 years')
      and not public._c1_live_guardian(a.id)),
    'events',(select count(*) from public.events where club_id=p_club),
    'fees',(select count(*) from public.fee_plans where club_id=p_club));
end $$;
revoke all on function public.club_setup_snapshot(uuid) from public,anon;
grant execute on function public.club_setup_snapshot(uuid) to authenticated;
