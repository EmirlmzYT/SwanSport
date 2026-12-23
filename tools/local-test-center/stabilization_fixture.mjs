// Disposable local test data only. Never call a hosted API or production SQL.
import assert from 'node:assert/strict';
import {assertLocalDocker,backend,project,statusKey} from '../start_local_test_center.mjs';
import {localCommand} from '../local_command.mjs';

const container=`supabase_db_${project}`;
const cli=process.platform==='win32'?'npx.cmd':'npx';
const clubIds=[
 '53570000-0000-4000-8000-000000000101',
 '53570000-0000-4000-8000-000000000201',
];
const uuid=(club,number)=>`53570000-0000-4000-8000-${String(club*1000+number).padStart(12,'0')}`;
const safeId=value=>{
 assert.match(value,/^[a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}$/i);
 return value;
};
const reviewer=safeId('30361bd8-0bc8-43f2-86d8-fbb0bdc1df51');
const sql=source=>localCommand('docker',[
 'exec','-i',container,'psql','-U','postgres','-d','postgres','-v','ON_ERROR_STOP=1','-At',
],{input:source,stage:'synthetic two-club fixture'});

async function account(slug,key) {
 const email=`ss002-${slug}@test.swansport.invalid`;
 const password='Local-ss002-test-1234';
 await fetch(`${backend}/auth/v1/signup`,{
  method:'POST',headers:{apikey:key,'Content-Type':'application/json'},
  body:JSON.stringify({email,password}),signal:AbortSignal.timeout(15000),
 });
 const response=await fetch(`${backend}/auth/v1/token?grant_type=password`,{
  method:'POST',headers:{apikey:key,'Content-Type':'application/json'},
  body:JSON.stringify({email,password}),signal:AbortSignal.timeout(15000),
 });
 if(!response.ok) throw Error(`Synthetic account login failed: ${slug}; HTTP ${response.status}`);
 return safeId((await response.json()).user.id);
}

async function main() {
 assert.equal(new URL(backend).hostname,'127.0.0.1');
 if(process.env.DOCKER_HOST) assertLocalDocker(process.env.DOCKER_HOST);
 assertLocalDocker(JSON.parse(localCommand('docker',[
  'context','inspect','--format','{{json .Endpoints.docker.Host}}',
 ],{stage:'Docker context check'})));
 const inspect=JSON.parse(localCommand('docker',['inspect',container],{stage:'Docker owner check'}))[0];
 assert.equal(inspect.Config.Labels['com.supabase.cli.project'],project);
 assert.equal(sql('select project from public._local_test_center_install'),project);
 const status=JSON.parse(localCommand(cli,[
  '--yes','supabase@2.121.0','status','--workdir','tools/local-test-center','--output','json',
 ],{stage:'Supabase status'}));
 const key=statusKey(status);

 for(let group=1;group<=2;group++) {
  const name=group===1?'Swan Akademi':'Nova Spor';
  const club=clubIds[group-1];
  const manager=await account(`club-${group}-manager`,key);
  const accountant=await account(`club-${group}-accountant`,key);
  const coaches=[
   await account(`club-${group}-coach-1`,key),
   await account(`club-${group}-coach-2`,key),
  ];
  const parents=[];
  for(let i=1;i<=20;i++) parents.push(await account(`club-${group}-parent-${i}`,key));
  const teamA=uuid(group,100),teamB=uuid(group,101),season=uuid(group,102);
  const statements=[
   'begin;',
   "set local lock_timeout='15s';",
   `select set_config('request.jwt.claim.sub','${reviewer}',true);`,
   `update public.profiles set is_platform_admin=true where id='${reviewer}';`,
   ...[manager,accountant,...coaches,...parents].flatMap((id,index)=>[
    `insert into public.profile_credentials(profile_id,kind) values('${id}','identity') on conflict(profile_id) where kind='identity' do nothing;`,
    `update public.profile_credentials set status='approved',verified_national_id='9${String(group*100+index).padStart(10,'0')}',reviewed_by='${reviewer}',reviewed_at=now() where profile_id='${id}' and kind='identity' and status<>'approved';`,
   ]),
   ...[manager,...coaches].flatMap((id,index)=>{
    const sport=index===2?'basketbol':'futbol';
    return [
     `insert into public.profile_credentials(profile_id,kind,sport_code,coach_level,expires_on) select '${id}','coach','${sport}',3,current_date+365 where not exists(select 1 from public.profile_credentials where profile_id='${id}' and kind='coach' and sport_code='${sport}');`,
     `update public.profile_credentials set status='approved',reviewed_by='${reviewer}',reviewed_at=now() where profile_id='${id}' and kind='coach' and sport_code='${sport}' and status<>'approved';`,
    ];
   }),
   `update public.profiles set is_platform_admin=false where id='${reviewer}';`,
   `insert into public.clubs(id,name,status,sport_code) values('${club}','${name}','active','futbol') on conflict(id) do nothing;`,
   `insert into public.seasons(id,club_id,label,starts_on,ends_on,is_active) values('${season}','${club}','[TEST] Sezon',current_date,current_date+365,true) on conflict(id) do nothing;`,
   `insert into public.teams(id,club_id,name,sport_code) values('${teamA}','${club}','[TEST] Futbol','futbol'),('${teamB}','${club}','[TEST] Basketbol','basketbol') on conflict(id) do nothing;`,
   `insert into public.club_memberships(club_id,profile_id,role,status) values('${club}','${manager}','club_admin','active') on conflict do nothing;`,
   `insert into public.club_accountants(club_id,profile_id,status,added_by) values('${club}','${accountant}','active','${manager}') on conflict(club_id,profile_id) do nothing;`,
   ...coaches.map((id,index)=>`insert into public.club_memberships(club_id,profile_id,role,status,team_id) values('${club}','${id}','coach','active','${index?teamB:teamA}') on conflict do nothing;`),
   `insert into public.fee_plans(id,club_id,name,amount,period_kind,due_day) values('${uuid(group,103)}','${club}','[TEST] Aylık Aidat',1000,'monthly',10) on conflict(id) do nothing;`,
   `insert into public.events(id,club_id,team_id,title,kind,starts_at,ends_at) values('${uuid(group,104)}','${club}','${teamA}','[TEST] Futbol antrenmanı','training',now()+interval '1 day',now()+interval '1 day 2 hours') on conflict(id) do nothing;`,
   `insert into public.announcements(id,club_id,title,body) values('${uuid(group,105)}','${club}','[TEST] Duyuru','Sentetik kulüp duyurusu') on conflict(id) do nothing;`,
   `select set_config('request.jwt.claim.sub','${manager}',true);`,
  ];
  for(let i=1;i<=20;i++) {
   const athlete=uuid(group,200+i),invoice=uuid(group,300+i);
   statements.push(
    `insert into public.athletes(id,club_id,first_name,last_name,birth_date) values('${athlete}','${club}','Sporcu','${group}-${i}','2010-01-01') on conflict(id) do nothing;`,
    `insert into public.invite_codes(id,code,purpose,athlete_id,created_by) values('${uuid(group,400+i)}','SS002-${group}-${i}','guardian_link','${athlete}','${manager}') on conflict(id) do nothing;`,
    `update public.invite_codes set used_at=now(),used_by='${parents[i-1]}' where id='${uuid(group,400+i)}' and used_at is null;`,
    `insert into public.guardians(id,athlete_id,profile_id,display_name,relationship) values('${uuid(group,600+i)}','${athlete}','${parents[i-1]}','Sentetik Veli ${group}-${i}','Veli') on conflict(id) do nothing;`,
    `insert into public.athlete_sport_registrations(athlete_id,sport_code,club_id,license_number,expires_on) values('${athlete}','futbol','${club}','LOCAL-F-${group}-${i}',current_date+365) on conflict(athlete_id,sport_code) do nothing;`,
    `insert into public.team_memberships(athlete_id,team_id,season_id) values('${athlete}','${teamA}','${season}') on conflict do nothing;`,
    ...(i>10?[
      `insert into public.athlete_sport_registrations(athlete_id,sport_code,club_id,license_number,expires_on) values('${athlete}','basketbol','${club}','LOCAL-B-${group}-${i}',current_date+365) on conflict(athlete_id,sport_code) do nothing;`,
      `insert into public.team_memberships(athlete_id,team_id,season_id) values('${athlete}','${teamB}','${season}') on conflict do nothing;`,
    ]:[]),
    `insert into public.invoices(id,club_id,athlete_id,label,amount,status,period) values('${invoice}','${club}','${athlete}','[TEST] Aidat',1000,'pending',to_char(current_date,'YYYY-MM')) on conflict(id) do nothing;`,
   );
   if(i<=16) statements.push(
    `insert into public.payments(id,club_id,invoice_id,athlete_id,amount,status,declared_by,confirmed_by,confirmed_at) values('${uuid(group,500+i)}','${club}','${invoice}','${athlete}',${i===16?500:1000},'confirmed','${parents[i-1]}','${manager}',now()) on conflict(id) do nothing;`,
   );
  }
  statements.push('commit;');
  sql(statements.join('\n'));
  const counts=sql(`select count(*)||','||(select count(*) from public.teams where club_id='${club}')||','||(select count(*) from public.guardians g join public.athletes a on a.id=g.athlete_id where a.club_id='${club}') from public.athletes where club_id='${club}'`);
  const [athletes,teams,guardians]=counts.split(',').map(Number);
  assert.ok(athletes>=20&&teams>=2&&guardians>=20);
  const finances=sql(`select (select sum(amount) from public.invoices where club_id='${club}' and label='[TEST] Aidat')||','||(select sum(amount) from public.payments where club_id='${club}' and status='confirmed' and invoice_id in (select id from public.invoices where label='[TEST] Aidat'))`);
  const [debt,collected]=finances.split(',').map(Number);
  assert.equal(debt,20000);
  assert.equal(collected,15500);
  const other=clubIds[group===1?1:0];
  const foreign=sql(`begin;select set_config('request.jwt.claim.sub','${manager}',true);set role authenticated;select count(*) from public.athletes where club_id='${other}';reset role;rollback;`).split(/\r?\n/).find(line=>line==='0');
  assert.equal(foreign,'0','manager must not read the other club roster');
  console.log(`${name}: ${athletes} athletes, ${teams} teams, ${guardians} guardian links; debt ${debt}, collected ${collected}, remaining ${debt-collected}`);
 }
}

main().catch(error=>{console.error(error.message);process.exitCode=1;});
