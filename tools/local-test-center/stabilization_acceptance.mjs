// Real GoTrue/PostgREST checks against the disposable two-club fixture.
import assert from 'node:assert/strict';
import {randomUUID} from 'node:crypto';
import {assertLocalDocker,backend,project,statusKey} from '../start_local_test_center.mjs';
import {localCommand} from '../local_command.mjs';

const cli=process.platform==='win32'?'npx.cmd':'npx';
const clubs=[
 '53570000-0000-4000-8000-000000000101',
 '53570000-0000-4000-8000-000000000201',
];

async function main() {
 assert.equal(new URL(backend).hostname,'127.0.0.1');
 if(process.env.DOCKER_HOST) assertLocalDocker(process.env.DOCKER_HOST);
 assertLocalDocker(JSON.parse(localCommand('docker',[
  'context','inspect','--format','{{json .Endpoints.docker.Host}}',
 ],{stage:'Docker context check'})));
 const container=`supabase_db_${project}`;
 const inspect=JSON.parse(localCommand('docker',['inspect',container],{stage:'Docker owner check'}))[0];
 assert.equal(inspect.Config.Labels['com.supabase.cli.project'],project);
 assert.equal(localCommand('docker',[
  'exec',container,'psql','-U','postgres','-d','postgres','-At','-c',
  'select project from public._local_test_center_install',
 ],{stage:'local marker check'}),project);
 const status=JSON.parse(localCommand(cli,[
  '--yes','supabase@2.121.0','status','--workdir','tools/local-test-center','--output','json',
 ],{stage:'Supabase status'}));
 const key=statusKey(status);
 async function login(slug) {
  const response=await fetch(`${backend}/auth/v1/token?grant_type=password`,{
   method:'POST',headers:{apikey:key,'Content-Type':'application/json'},
   body:JSON.stringify({email:`ss002-${slug}@test.swansport.invalid`,password:'Local-ss002-test-1234'}),
   signal:AbortSignal.timeout(15000),
  });
  assert.equal(response.status,200,`local login ${slug}`);
  return response.json();
 }
 async function get(token,table,query='') {
  const response=await fetch(`${backend}/rest/v1/${table}?select=*&${query}`,{
   headers:{apikey:key,Authorization:`Bearer ${token.access_token}`},
   signal:AbortSignal.timeout(15000),
  });
  assert.equal(response.status,200,`${table} local read`);
  return response.json();
 }
 async function rpc(session,name,body) {
  const response=await fetch(`${backend}/rest/v1/rpc/${name}`,{
   method:'POST',headers:{apikey:key,Authorization:`Bearer ${session.access_token}`,'Content-Type':'application/json'},
   body:JSON.stringify(body),signal:AbortSignal.timeout(15000),
  });
  const data=await response.json();
  assert.equal(response.status,200,`${name}: HTTP ${response.status} ${data?.code||''}`);
  return data;
 }

 for(let group=1;group<=2;group++) {
  const own=clubs[group-1],other=clubs[group===1?1:0];
  const manager=await login(`club-${group}-manager`);
  const accountant=await login(`club-${group}-accountant`);
  const parent=await login(`club-${group}-parent-1`);
  const ownRoster=await get(manager,'athletes',`club_id=eq.${own}`);
  const foreignRoster=await get(manager,'athletes',`club_id=eq.${other}`);
  assert.equal(ownRoster.length,20);
  assert.equal(foreignRoster.length,0);
  assert.equal((await get(accountant,'athletes',`club_id=eq.${own}`)).length,0);
  const childRows=await get(parent,'athletes',`club_id=eq.${own}`);
  assert.equal(childRows.length,1);
  assert.equal((await get(parent,'athletes',`club_id=eq.${other}`)).length,0);
  const invoices=await get(manager,'invoices',`club_id=eq.${own}&label=eq.%5BTEST%5D%20Aidat`);
  const payments=await get(manager,'payments',`club_id=eq.${own}&status=eq.confirmed`);
  assert.equal(invoices.length,20);
  assert.equal(payments.length,16);
  assert.equal(invoices.reduce((sum,row)=>sum+Number(row.amount),0),20000);
  assert.equal(payments.reduce((sum,row)=>sum+Number(row.amount),0),15500);
  console.log(`Club ${group}: manager/guardian/accountant isolation and 20000/15500/4500 finance passed`);
 }
 const coach=await login('club-1-coach-1');
 const event='53570000-0000-4000-8000-000000001104';
 const snapshot=await rpc(coach,'prepare_attendance_offline',{p_event:event});
 assert.equal(snapshot.rows.length,20);
 const marks=snapshot.rows.map((row,index)=>({
  athlete_id:row.athlete_id,status:index<18?'present':'absent',version:row.version,
 }));
 const command={p_actor:coach.user.id,p_event:event,p_op_id:randomUUID(),p_marks:marks};
 const saved=await rpc(coach,'save_attendance_offline',command);
 assert.equal(saved.applied,20);
 assert.equal(saved.conflicts.length,0);
 assert.equal((await rpc(coach,'save_attendance_offline',command)).replayed,true);
 const after=await rpc(coach,'prepare_attendance_offline',{p_event:event});
 assert.equal(after.rows.filter(row=>row.status==='present').length,18);
 assert.equal(after.rows.filter(row=>row.status==='absent').length,2);
 console.log('20-person training attendance: 18 present, 2 absent, replay idempotent');
 const secondSession=await login('club-1-coach-1');
 const target=after.rows[0];
 const concurrent=await Promise.all(['absent','excused'].map((state,index)=>
  rpc(index?secondSession:coach,'save_attendance_offline',{
   p_actor:coach.user.id,p_event:event,p_op_id:randomUUID(),
   p_marks:[{athlete_id:target.athlete_id,status:state,version:target.version}],
  }),
 ));
 assert.equal(concurrent.reduce((sum,result)=>sum+result.applied,0),1);
 assert.equal(concurrent.reduce((sum,result)=>sum+result.conflicts.length,0),1);
 console.log('Two independent coach sessions: one update and one visible conflict');
}

main().catch(error=>{console.error(error.message);process.exitCode=1;});
