-- Uses the synthetic Swan Akademi manager and rolls back the new club.
\set ON_ERROR_STOP on
begin;
select m.profile_id as manager_id from public.club_memberships m
  join public.clubs c on c.id = m.club_id
  where c.name = 'Swan Akademi' and m.role = 'club_admin' limit 1
\gset
select set_config('request.jwt.claim.sub', :'manager_id', true);
set local role authenticated;
select (public.create_academy_club('SS003 Sentetik Akademi Smoke')).id as first_id
\gset
select (public.create_academy_club('SS003 Sentetik Akademi Smoke')).id as second_id
\gset
select set_config('test.new_club_id', :'first_id', true);
select set_config('test.second_club_id', :'second_id', true);
do $$
declare v_id uuid := current_setting('test.new_club_id')::uuid;
begin
  if v_id is distinct from current_setting('test.second_club_id')::uuid then
    raise exception 'Duplicate academy club created';
  end if;
  if not exists(select 1 from public.clubs c where c.id = v_id
      and c.status = 'active' and c.club_kind = 'academy'
      and c.registration_status = 'unregistered') then
    raise exception 'Academy club status is wrong';
  end if;
  if not exists(select 1 from public.club_memberships m where m.club_id = v_id
      and m.profile_id = auth.uid() and m.role = 'club_admin'
      and m.status = 'active') then
    raise exception 'Owner membership missing';
  end if;
end $$;
reset role;
do $$
begin
  if exists(select 1 from public.club_sport_registrations r
      where r.club_id = current_setting('test.new_club_id')::uuid) then
    raise exception 'Official federation registration was manufactured';
  end if;
end $$;
rollback;
