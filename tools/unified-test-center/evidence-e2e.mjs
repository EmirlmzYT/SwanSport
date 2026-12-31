import { copyFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { privateDir } from './inventory.mjs';

const origin='http://127.0.0.1:60880';
const state=await (await fetch(origin+'/api/state')).json();
if(state.sessions.length) throw Error('EXISTING_SESSIONS');
async function action(path,data) {
  const response=await fetch(origin+'/api/'+path,{method:'POST',
    headers:{Origin:origin,'Content-Type':'application/json','X-QA-Token':state.token},
    body:JSON.stringify(data)});
  const result=await response.json();
  if(!response.ok) throw Error(result.error);
  return result;
}
const dir=resolve(privateDir,'evidence');
const views=[
  ['ADMIN-01','console','/onaylar','admin-approvals'],
  ['CLUB-01','pro','/operasyon/kulup-yonetimi','club-management'],
  ['COACH-02','pro','/operasyon/takimlar','basketball-team'],
];
for (const [id,app,route,name] of views) {
  try {
    await action('open',{id,app,route});
    await new Promise(r=>setTimeout(r,12000));
    await action('capture',{});
    copyFileSync(resolve(dir,id+'.png'),resolve(dir,name+'.png'));
  } finally {await action('close',{id}).catch(()=>{});}
}
const scenario=await action('scenario',{id:'08'});
try {
  const checked=await action('check',{});
  if(scenario.opened.length!==2 || checked.sessions.some(s=>!s.consistent)) throw Error('SCENARIO_FAILED');
  console.log(JSON.stringify({scenario:'08',opened:2,verified:true}));
} finally {
  for(const id of scenario.opened) await action('close',{id}).catch(()=>{});
}
