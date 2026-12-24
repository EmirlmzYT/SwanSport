\set ON_ERROR_STOP on
begin;
select m.profile_id as manager from public.club_memberships m
join public.athletes a on a.club_id=m.club_id
where a.id='53570000-0000-4000-8000-000000001201'
and m.role='club_admin' and m.status='active' limit 1
\gset
select set_config('request.jwt.claim.sub', :'manager', true);
set local role authenticated;
select public.set_athlete_archive('53570000-0000-4000-8000-000000001201',true);
select public.set_athlete_archive('53570000-0000-4000-8000-000000001201',true);
reset role;
do $$
declare athlete uuid := '53570000-0000-4000-8000-000000001201';
begin
 if not exists(select 1 from public.athletes where id=athlete and archived_at is not null) then
   raise exception 'Archive was not saved';
 end if;
 if (select count(*) from public.athlete_lifecycle_history where athlete_id=athlete and action='archived') <> 1
 or not exists(select 1 from public.attendance where athlete_id=athlete)
 or not exists(select 1 from public.invoices where athlete_id=athlete)
 or not exists(select 1 from public.team_memberships where athlete_id=athlete) then
   raise exception 'Archive history or related records are incorrect';
 end if;
end $$;
set local role authenticated;
select public.set_athlete_archive('53570000-0000-4000-8000-000000001201',false);
reset role;
do $$
begin
 if not exists(select 1 from public.athletes
  where id='53570000-0000-4000-8000-000000001201' and archived_at is null) then
  raise exception 'Restore was not saved';
 end if;
end $$;
rollback;
