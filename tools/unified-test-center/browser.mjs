import { chromium } from 'playwright';
import { resolve } from 'node:path';
import { privateDir } from './inventory.mjs';

export const origins = {
  app:'http://127.0.0.1:60881', pro:'http://127.0.0.1:60882', console:'http://127.0.0.1:60883'
};
const contexts = new Map();
export function openSessions() { return [...contexts.keys()]; }
export async function openAccount(account, session, app, route='/', slot=0) {
  let context = contexts.get(account.id);
  if (!context) {
    context = await chromium.launchPersistentContext(resolve(privateDir,'browser-profiles',account.id),{
      channel:'chrome', headless:process.env.QA_BROWSER_HEADLESS==='1', viewport:null,
      args:['--no-first-run','--no-default-browser-check',
        '--window-size=700,850','--window-position='+((slot%3)*450)+','+(Math.floor(slot/3)*80)]
    });
    contexts.set(account.id,context);
    context.on('close',()=>contexts.delete(account.id));
  }
  const origin = origins[app];
  if (!origin) throw Error('UNKNOWN_APP');
  // Seed only this isolated browser profile and origin with a real Auth session.
  const page = await context.newPage();
  await page.goto(origin+'/__qa_seed');
  await page.evaluate(({session})=>{
    localStorage.setItem('flutter.sb-127-auth-token',JSON.stringify(JSON.stringify(session)));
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
      await page.evaluate(()=>localStorage.removeItem('flutter.sb-127-auth-token'));
      await page.close();
    }
    await context.close();
  }
}
export async function closeAll() {
  await Promise.all([...contexts.values()].map(c=>c.close()));
}
