import { chromium } from 'playwright';
import { resolve } from 'node:path';
import { mkdirSync } from 'node:fs';
import { privateDir } from './inventory.mjs';

export const origins = {
  app:'http://127.0.0.1:60881', pro:'http://127.0.0.1:60882', console:'http://127.0.0.1:60883'
};
const contexts = new Map();
export function openSessions() { return [...contexts.keys()]; }
export async function checkSessions(expected) {
  const results=[];
  for (const [id,context] of contexts) {
    const users=[];
    for (const page of context.pages()) {
      if (!Object.values(origins).some(origin=>page.url().startsWith(origin+'/'))) continue;
      try {
        const user=await page.evaluate(()=>{
          const raw=localStorage.getItem('sb-127-auth-token');
          return raw ? JSON.parse(raw).user?.id : null;
        });
        if (user) users.push(user);
      } catch {}
    }
    results.push({id,authenticated:users.length>0,
      consistent:users.length>0 && users.every(user=>user===expected.get(id)?.user.id)});
  }
  return results;
}
export async function captureWindows() {
  const dir=resolve(privateDir,'evidence');
  mkdirSync(dir,{recursive:true});
  for (const [id,context] of contexts) {
    const page=context.pages().findLast(p=>Object.values(origins).some(o=>
      p.url().startsWith(o+'/') && !p.url().includes('/__qa_seed')));
    if (page) await page.screenshot({path:resolve(dir,id+'.png')});
  }
}
export async function openAccount(account, session, app, route='/', slot=0) {
  let context = contexts.get(account.id);
  if (!context) {
    context = await chromium.launchPersistentContext(resolve(privateDir,'browser-profiles',account.id),{
      channel:'chrome', headless:process.env.QA_BROWSER_HEADLESS==='1', viewport:null,
      args:['--no-first-run','--no-default-browser-check',
        '--window-size='+(app==='console'?'1200,900':'900,900'),
        '--window-position='+((slot%3)*450)+','+(Math.floor(slot/3)*80)]
    });
    contexts.set(account.id,context);
    context.on('close',()=>contexts.delete(account.id));
  }
  const origin = origins[app];
  if (!origin) throw Error('UNKNOWN_APP');
  // Seed only this isolated browser profile and origin with a real Auth session.
  const page = await context.newPage();
  if (app==='console') await page.setViewportSize({width:1100,height:850});
  await page.goto(origin+'/__qa_seed');
  await page.evaluate(({session})=>{
    localStorage.setItem('sb-127-auth-token',JSON.stringify(session));
  },{session});
  const path = route.startsWith('/') ? route : '/';
  await page.goto(origin+'/#'+path);
  await page.bringToFront();
}
export async function closeAccount(id) {
  const context = contexts.get(id);
  if (context) {
    for (const origin of Object.values(origins)) {
      const page=await context.newPage();
      await page.goto(origin+'/__qa_seed');
      await page.evaluate(()=>localStorage.removeItem('sb-127-auth-token'));
      await page.close();
    }
    await context.close();
  }
}
export async function closeAll() {
  await Promise.all([...contexts.values()].map(c=>c.close()));
}
