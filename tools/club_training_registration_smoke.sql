-- Run only against the isolated two-club synthetic fixture; all changes roll back.
\set ON_ERROR_STOP on
begin;
select a.id as athlete_id from public.athletes a
where a.import_reference = 'SSP1002-A-01'
  and a.club_id = (select id from public.clubs where name = 'Swan Akademi')
\gset
select t.id as team_id, t.club_id as club_id,
  coalesce(t.sport_code, c.sport_code) as sport_code
from public.teams t join public.clubs c on c.id = t.club_id
where c.name = 'Swan Akademi' and coalesce(t.sport_code, c.sport_code) = 'futbol'
limit 1
\gset
select m.profile_id as manager_id from public.club_memberships m
where m.club_id = :'club_id' and m.role = 'club_admin' limit 1
\gset
select set_config('request.jwt.claim.sub', :'manager_id', true);
select set_config('test.athlete_id', :'athlete_id', true);
select set_config('test.team_id', :'team_id', true);
set local role authenticated;

do $$
declare v_athlete uuid := current_setting('test.athlete_id')::uuid;
  v_team uuid := current_setting('test.team_id')::uuid;
begin
  begin
    insert into public.team_memberships(athlete_id, team_id)
      values (v_athlete, v_team);
    raise exception 'Unexpected team admission without registration';
  exception when others then
    if sqlerrm not like '%branş kaydı gerekli%' then raise; end if;
  end;
end $$;

insert into public.club_training_registrations
  (athlete_id, club_id, sport_code, membership_kind)
values (:'athlete_id', :'club_id', :'sport_code', 'academy');

do $$
declare v_athlete uuid := current_setting('test.athlete_id')::uuid;
  v_team uuid := current_setting('test.team_id')::uuid;
begin
  begin
    insert into public.team_memberships(athlete_id, team_id)
      values (v_athlete, v_team);
    raise exception 'Unexpected minor admission without guardian';
  exception when others then
    if sqlerrm not like '%Doğrulanmış veli bağı gerekli%' then raise; end if;
  end;
end $$;

update public.athletes set birth_date = '1990-01-01' where id = :'athlete_id';
insert into public.team_memberships(athlete_id, team_id)
  values (:'athlete_id', :'team_id');
select public.club_athlete_training_status(:'athlete_id', :'team_id') as training_status;
delete from public.team_memberships
  where athlete_id = :'athlete_id' and team_id = :'team_id';
update public.club_training_registrations
  set membership_kind = 'trial', valid_until = '2000-01-01'
  where athlete_id = :'athlete_id' and sport_code = :'sport_code';
do $$
declare v_athlete uuid := current_setting('test.athlete_id')::uuid;
  v_team uuid := current_setting('test.team_id')::uuid;
begin
  begin
    insert into public.team_memberships(athlete_id, team_id)
      values (v_athlete, v_team);
    raise exception 'Unexpected team admission with expired trial';
  exception when others then
    if sqlerrm not like '%branş kaydı gerekli%' then raise; end if;
  end;
end $$;
do $$
declare v_athlete uuid := current_setting('test.athlete_id')::uuid;
  v_other uuid := (select id from public.clubs where name = 'Nova Spor');
begin
  begin
    insert into public.club_training_registrations
      (athlete_id, club_id, sport_code, membership_kind)
      values (v_athlete, v_other, 'basketbol', 'academy');
    raise exception 'Unexpected cross-club enrollment';
  exception when others then
    if sqlerrm like '%Unexpected%' then raise; end if;
  end;
end $$;
reset role;
do $$
declare v_athlete uuid := current_setting('test.athlete_id')::uuid;
begin
  if exists (select 1 from public.athlete_sport_registrations
      where athlete_id = v_athlete) then
    raise exception 'Training enrollment manufactured an official license';
  end if;
end $$;
rollback;
