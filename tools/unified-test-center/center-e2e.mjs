import { chromium } from 'playwright';
import { mkdirSync } from 'node:fs';
import { resolve } from 'node:path';
import { privateDir } from './inventory.mjs';

const origin='http://127.0.0.1:60880';
const dir=resolve(privateDir,'evidence');
mkdirSync(dir,{recursive:true});
const browser=await chromium.launch({channel:'chrome',headless:true});
const page=await browser.newPage({viewport:{width:1440,height:900}});
const opened=[];
let token;
async function action(path,data) {
  const response=await fetch(origin+'/api/'+path,{method:'POST',
    headers:{Origin:origin,'Content-Type':'application/json','X-QA-Token':token},body:JSON.stringify(data)});
  const result=await response.json();
  if (!response.ok) throw Error(result.error);
  return result;
}
try {
  await page.goto(origin);
  await page.locator('#cards article').first().waitFor({timeout:120000});
  const state=await (await fetch(origin+'/api/state')).json();
  token=state.token;
  if (state.sessions.length) throw Error('EXISTING_SESSIONS');
  const redact={style:'#cards strong, #cards .avatar { filter: blur(8px) !important; }'};
  await page.screenshot({path:resolve(dir,'center.png'),...redact});
  await page.selectOption('#filter',{label:'Antrenör'});
  await page.locator('#cards').scrollIntoViewIfNeeded();
  await page.screenshot({path:resolve(dir,'filter.png'),...redact});
  await page.locator('#scenarios').scrollIntoViewIfNeeded();
  await page.screenshot({path:resolve(dir,'scenarios.png')});
  const choices=[['ADMIN-01','console'],['CLUB-01','pro'],['CLUB-02','pro'],
    ['COACH-02','app'],['MEMBER-01','app'],['PARENT-01','app']];
  for (const [id,app] of choices) {await action('open',{id,app});opened.push(id);}
  await new Promise(r=>setTimeout(r,15000));
  const first=await action('check',{});
  if (first.sessions.length!==6 || first.sessions.some(s=>!s.consistent)) throw Error('SESSION_MISMATCH');
  await action('capture',{});
  await page.reload();
  await page.locator('#cards article').first().waitFor({timeout:120000});
  await page.screenshot({path:resolve(dir,'six-sessions.png'),...redact});
  await action('close',{id:opened.shift()});
  const remaining=await action('check',{});
  if (remaining.sessions.length!==5 || remaining.sessions.some(s=>!s.consistent)) throw Error('LOGOUT_LEAK');
  let denied=false;
  try {await action('open',{id:'MEMBER-01',app:'console'});} catch(e) {denied=e.message==='APP_ACCESS_DENIED';}
  if (!denied) throw Error('CONSOLE_ACCESS_NOT_DENIED');
  console.log(JSON.stringify({dashboard:true,filter:true,scenarios:state.scenarios.length,
    independentSessions:6,remainingAfterLogout:5,normalConsoleDenied:true}));
} finally {
  for (const id of opened) await action('close',{id}).catch(()=>{});
  await browser.close();
}
