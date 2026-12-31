import { chromium } from 'playwright';
import { resolve } from 'node:path';
import { mkdirSync } from 'node:fs';
import { privateDir } from './inventory.mjs';
import { api, publicKey, signIn } from './backend.mjs';
import { loadVault } from './vault.mjs';

const dir=resolve(privateDir,'evidence');
mkdirSync(dir,{recursive:true});
const key=publicKey(), vault=loadVault();
const browser=await chromium.launch({channel:'chrome',headless:true});
const sessions=[];
async function visit(id,origin,route,width,height) {
  const session=await signIn(vault.find(a=>a.id===id),key);
  sessions.push(session);
  const page=await browser.newPage({viewport:{width,height}});
  await page.goto(origin+'/__qa_seed');
  await page.evaluate(s=>localStorage.setItem('sb-127-auth-token',JSON.stringify(s)),session);
  await page.goto(origin+'/#'+route);
  await page.waitForTimeout(10000);
  return page;
}
try {
  const admin=await visit('ADMIN-01','http://127.0.0.1:60883','/onaylar',1280,900);
  await admin.mouse.click(110,475);
  await admin.waitForTimeout(5000);
  await admin.screenshot({path:resolve(dir,'admin-approvals.png')});
  const club=await visit('CLUB-01','http://127.0.0.1:60882','/operasyon/kulup-yonetimi',900,1000);
  await club.screenshot({path:resolve(dir,'club-management.png')});
  const teams=await visit('CLUB-01','http://127.0.0.1:60882','/panel',900,1000);
  const placeholder=teams.locator('flt-semantics-placeholder');
  if(await placeholder.count()) await placeholder.evaluate(el=>el.click());
  await teams.waitForTimeout(1000);
  await teams.screenshot({path:resolve(dir,'club-picker-debug.png')});
  await teams.getByText('Swan Akademi').first().click({timeout:15000});
  await teams.getByText('SS003 Test Akademisi').first().click({timeout:15000});
  await teams.evaluate(()=>{location.hash='/operasyon/takimlar';});
  await teams.waitForTimeout(5000);
  await teams.screenshot({path:resolve(dir,'ss003-teams.png')});
  for (const [index,name] of [[0,'football-roster'],[1,'basketball-roster']]) {
    await teams.getByText('Kadroyu İncele').nth(index).click({timeout:15000});
    await teams.waitForTimeout(4000);
    await teams.screenshot({path:resolve(dir,name+'.png')});
    await teams.goBack();
    await teams.waitForTimeout(4000);
  }
  console.log(JSON.stringify({admin:true,club:true,rosters:2,scope:'desktop browser'}));
} finally {
  await browser.close();
  for (const s of sessions) await fetch(api+'/auth/v1/logout?scope=local',{
    method:'POST',headers:{apikey:key,Authorization:'Bearer '+s.access_token}
  }).catch(()=>{});
}
