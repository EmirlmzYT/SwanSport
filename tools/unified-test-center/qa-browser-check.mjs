import { chromium } from 'playwright';
import { networkInterfaces } from 'node:os';
import { resolve } from 'node:path';
import { mkdirSync } from 'node:fs';
import { privateDir } from './inventory.mjs';
import { publicKey } from './backend.mjs';
import { loadVault } from './vault.mjs';

const key=publicKey();
let gateway;
for (const entries of Object.values(networkInterfaces())) {
  for (const item of entries||[]) {
    if(item.internal || item.family!=='IPv4' || !/^(10\.|192\.168\.|172\.(1[6-9]|2\d|3[01])\.)/.test(item.address)) continue;
    const url='http://'+item.address+':59421';
    try {
      const r=await fetch(url+'/auth/v1/settings',{headers:{apikey:key},signal:AbortSignal.timeout(1500)});
      if(r.ok) gateway=url;
    } catch {}
  }
}
if(!gateway) throw Error('PRIVATE_QA_GATEWAY_UNREACHABLE');
const dir=resolve(privateDir,'evidence');
mkdirSync(dir,{recursive:true});
const browser=await chromium.launch({channel:'chrome',headless:true});
const page=await browser.newPage({viewport:{width:390,height:844},isMobile:true,hasTouch:true});
const accounts=loadVault();
let lastUser;
const authEvents=[];
page.on('response',async response=>{
  if(!response.url().includes('/auth/v1/token?')) return;
  try {
    const data=await response.json();
    const id=accounts.find(a=>a.email===data.user?.email)?.id;
    authEvents.push({status:response.status(),id:id||'unknown'});
    if(data.user?.email) lastUser=data.user.email;
  } catch {}
});
async function semantics() {
  const placeholder=page.locator('flt-semantics-placeholder');
  try {if(await placeholder.count()) await placeholder.evaluate(el=>el.click(),null,{timeout:2000});} catch {}
  await page.waitForTimeout(1000);
}
async function go(path) {
  await page.goto('http://127.0.0.1:60884/#/'+path,{waitUntil:'domcontentloaded',timeout:30000});
}
async function field(index,value) {
  const box=page.getByRole('textbox').nth(index);
  await box.waitFor({timeout:30000});
  await box.click();
  await page.keyboard.insertText(value);
}
async function authenticated(id) {
  const expected=accounts.find(a=>a.id==='COACH-'+id).email;
  for(let i=0;i<60;i++) {
    if(lastUser===expected) return;
    await page.waitForTimeout(250);
  }
  throw Error('AUTH_USER_MISMATCH');
}
let stage='connection';
try {
  await page.goto('http://127.0.0.1:60884');
  await page.waitForTimeout(5000);
  await semantics();
  stage='connection_fields';
  await field(0,gateway);await field(1,key);
  await page.getByRole('button',{name:'Bağlantıyı test et ve aç'}).click();
  stage='login';
  await page.waitForTimeout(10000);
  await semantics();
  await go('auth');
  await page.waitForTimeout(6000);await semantics();
  await page.screenshot({path:resolve(dir,'mobile-login-preview.png')});
  const account=loadVault().find(a=>a.id==='COACH-01');
  await field(0,account.email);await field(1,account.password);
  await page.getByRole('button',{name:'Giriş Yap',exact:true}).last().click();
  await page.waitForTimeout(10000);
  await go('profil');
  await page.waitForTimeout(6000);await semantics();
  await page.screenshot({path:resolve(dir,'mobile-profile-preview.png')});
  stage='sheet';
  await page.mouse.move(55,120);await page.mouse.down();
  await page.waitForTimeout(1100);await page.mouse.up();
  await page.waitForTimeout(1500);
  await page.getByText('QA Test Merkezi').waitFor({timeout:15000});
  await page.screenshot({path:resolve(dir,'mobile-switcher-preview.png')});
  stage='add_account';
  await page.getByText('Hesap ekle').click();
  await page.waitForTimeout(1000);
  const second=loadVault().find(a=>a.id==='COACH-03');
  await field(0,second.email);await field(1,second.password);
  await page.getByRole('button',{name:'Giriş',exact:true}).click();
  await page.waitForTimeout(8000);
  await go('profil');
  await page.waitForTimeout(6000);await semantics();
  await authenticated('03');
  await page.screenshot({path:resolve(dir,'mobile-switched-preview.png')});
  stage='reopen';
  await page.mouse.move(55,120);await page.mouse.down();
  await page.waitForTimeout(1100);await page.mouse.up();
  await page.waitForTimeout(1500);
  await page.getByText('QA Test Merkezi').waitFor({timeout:15000});
  await page.screenshot({path:resolve(dir,'mobile-multiple-accounts-preview.png')});
  await page.mouse.click(150,253);
  stage='verify_return';
  await authenticated('01');
  await go('profil');
  await page.waitForTimeout(3000);await semantics();
  await page.reload({waitUntil:'domcontentloaded',timeout:30000});
  await page.waitForTimeout(3000);await semantics();
  let switches=2;
  const count=Number(process.env.QA_MOBILE_SWITCH_COUNT||2);
  for (;switches<count;switches++) {
    const next=switches%2===0?'03':'01';
    const y=next==='03'?325:253;
    await page.mouse.move(55,120);await page.mouse.down();
    await page.waitForTimeout(850);await page.mouse.up();
    await page.getByText('QA Test Merkezi').waitFor({timeout:15000});
    await page.mouse.click(150,y);
    await authenticated(next);
    await page.evaluate(()=>{location.hash='/profil';});
    await page.waitForTimeout(1800);
    await authenticated(next);
  }
  console.log(JSON.stringify({login:true,switcher:true,secondLogin:true,storedSwitch:true,
    switches,scope:'mobile browser'}));
} catch {
  await page.screenshot({path:resolve(dir,'mobile-debug.png')}).catch(()=>{});
  console.error('MOBILE_BROWSER_FLOW_INCOMPLETE',stage,JSON.stringify(authEvents));
  process.exitCode=1;
} finally {await browser.close();}
