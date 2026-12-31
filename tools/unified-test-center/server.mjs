import { createServer } from 'node:http';
import { randomBytes } from 'node:crypto';
import { readFileSync, existsSync, statSync } from 'node:fs';
import { resolve, extname, sep } from 'node:path';
import { execFileSync } from 'node:child_process';
import { root, verify } from './inventory.mjs';
import { loadVault, saveVault } from './vault.mjs';
import { targets, describe, roleReady } from './accounts.mjs';
import { publicKey, signIn } from './backend.mjs';
import { openAccount, openSessions, checkSessions, captureWindows, closeAccount, closeAll, origins } from './browser.mjs';
import { scenarios } from './scenarios.mjs';
import { shortcuts, scenarioDestination } from './navigation.mjs';

const token = randomBytes(32).toString('hex');
const center = 'http://127.0.0.1:60880';
const key = publicKey();
const sessions = new Map();
const mime = {'.html':'text/html','.js':'text/javascript','.mjs':'text/javascript','.css':'text/css',
  '.json':'application/json','.wasm':'application/wasm','.png':'image/png','.jpg':'image/jpeg',
  '.svg':'image/svg+xml','.ttf':'font/ttf','.otf':'font/otf','.webp':'image/webp'};
function json(res, status, data) {
  res.writeHead(status,{'Content-Type':'application/json','Cache-Control':'no-store'});
  res.end(JSON.stringify(data));
}
function file(res, base, name) {
  let path = resolve(base,'.'+name);
  if (path !== base && !path.startsWith(base+sep)) return json(res,403,{error:'PATH'});
  if (!existsSync(path) || !statSync(path).isFile()) path=resolve(base,'index.html');
  if (!existsSync(path)) return json(res,503,{error:'BUILD_MISSING'});
  res.writeHead(200,{'Content-Type':mime[extname(path)]||'application/octet-stream'});
  res.end(readFileSync(path));
}
for (const [app,origin] of Object.entries(origins)) {
  const base=resolve(root,'apps','swansport_'+app,'build/web');
  createServer((req,res)=>{
    if (req.headers.host !== new URL(origin).host) return json(res,403,{error:'HOST'});
    const path=new URL(req.url,origin).pathname;
    if(path==='/__qa_seed') {res.writeHead(200,{'Content-Type':'text/html'});return res.end('<!doctype html>');}
    file(res,base,decodeURIComponent(path));
  }).listen(Number(new URL(origin).port),'127.0.0.1');
}
async function body(req) {
  let s='';
  for await (const chunk of req) {s+=chunk;if(s.length>8192) throw Error('BODY_TOO_LARGE');}
  return JSON.parse(s||'{}');
}
function allowed(p, app) {
  if (!p) return false;
  if (app==='app') return true;
  if (app==='console') return p.admin;
  const today=new Date(Date.now()+3*60*60*1000).toISOString().slice(0,10);
  return app==='pro' && (p.memberships.some(m=>m.status==='active' &&
    (m.role==='club_admin' || m.role==='coach' && p.credentials.some(c=>
      c.kind==='coach' && c.status==='approved' && c.level===m.level &&
      (!c.expires || c.expires>=today)))) || p.accountant);
}
async function open(id, app='app', route='/', slot=openSessions().length, requireReady=false) {
  const account=loadVault().find(a=>a.id===id);
  if (!account) throw Error('ACCOUNT_MISSING');
  const p=describe(account);
  if (!allowed(p,app)) throw Error('APP_ACCESS_DENIED');
  if (requireReady && !roleReady(id,p)) throw Error('ROLE_PREREQUISITE_MISSING');
  const session=await signIn(account,key);
  await openAccount(account,session,app,route,slot);
  sessions.set(id,session);
}
createServer(async(req,res)=>{
  try {
    if(req.headers.host!==new URL(center).host) return json(res,403,{error:'HOST'});
    const url=new URL(req.url,center);
    if(req.method==='GET' && url.pathname==='/health') return json(res,200,{service:'swansport-unified-qa'});
    if(req.method==='GET' && url.pathname==='/api/state') {
      const accounts=loadVault().map(a=>{
        const p=describe(a);
        const target=targets.find(t=>t[0]===a.id);
        return {id:a.id,label:target?.[1]||'Yerel hesap',group:target?.[2]||'Yerel',
          name:p?.name||'Profil bekleniyor',profile:p?{admin:p.admin,memberships:p.memberships,
            credentials:p.credentials,guardians:p.guardians,athlete:p.athlete}:null,
          ready:roleReady(a.id,p),shortcuts:shortcuts(p).filter(x=>allowed(p,x.app)),
          apps:['app','pro','console'].filter(app=>allowed(p,app))};
      });
      return json(res,200,{token,accounts,targets,scenarios,sessions:openSessions(),integrity:verify(),
        backend:'ss002qb',apps:Object.keys(origins)});
    }
    if(req.method==='POST' && url.pathname.startsWith('/api/')) {
      if(req.headers.origin!==center || req.headers['x-qa-token']!==token)
        return json(res,403,{error:'REQUEST_ORIGIN'});
      const data=await body(req);
      if(url.pathname==='/api/open') await open(data.id,data.app,data.route);
      else if(url.pathname==='/api/check') return json(res,200,{sessions:await checkSessions(sessions)});
      else if(url.pathname==='/api/capture') await captureWindows();
      else if(url.pathname==='/api/close') {
        const session=sessions.get(data.id);
        if(session) await fetch('http://127.0.0.1:59421/auth/v1/logout?scope=local',{
          method:'POST',headers:{apikey:key,Authorization:'Bearer '+session.access_token}
        });
        await closeAccount(data.id);sessions.delete(data.id);
      }
      else if(url.pathname==='/api/scenario') {
        const s=scenarios.find(x=>x.id===data.id);
        if(!s) throw Error('SCENARIO_UNKNOWN');
        const opened=[],skipped=[];
        for (const [i,id] of s.accounts.entries()) {
          try {const dest=scenarioDestination(s,id);
            await open(id,dest.app,dest.route,i,true);opened.push(id);}
          catch {skipped.push(id);}
        }
        return json(res,200,{opened,skipped});
      } else if(url.pathname==='/api/add') {
        const account={id:'LOCAL-'+randomBytes(5).toString('hex'),email:String(data.email||'').trim(),
          password:String(data.password||'')};
        const session=await signIn(account,key);
        if(!session.user.id) throw Error('AUTH_SESSION_MISSING');
        const accounts=loadVault();
        if(accounts.some(a=>a.email.toLowerCase()===account.email.toLowerCase())) throw Error('ACCOUNT_EXISTS');
        accounts.push(account);saveVault(accounts);
      } else throw Error('UNKNOWN_ACTION');
      return json(res,200,{ok:true});
    }
    if(req.method==='GET') return file(res,resolve(root,'tools/unified-test-center/ui'),url.pathname);
    return json(res,405,{error:'METHOD'});
  } catch(e) {return json(res,400,{error:/^[A-Z0-9_]+$/.test(e.message)?e.message:'LOCAL_ACTION_FAILED'});}
}).listen(60880,'127.0.0.1',()=>console.log('SwanSport QA Control Center hazır.'));
process.on('SIGINT',async()=>{await closeAll();process.exit(0);});
