import { existsSync, readFileSync } from 'node:fs';
import { resolve, dirname } from 'node:path';
import { localCommand } from '../local_command.mjs';
import { root, assertLocal, docker } from './inventory.mjs';

export const api = 'http://127.0.0.1:59421';
export function publicKey() {
  assertLocal();
  const file = resolve(root,'build/qa-environment/flutter-defines.json');
  if (existsSync(file)) {
    const config = JSON.parse(readFileSync(file,'utf8').replace(/^\uFEFF/,''));
    if (config.SUPABASE_URL === api && config.SUPABASE_ANON_KEY) return config.SUPABASE_ANON_KEY;
  }
  const workdir = process.env.SWANSPORT_SS002QB_WORKDIR ||
    resolve(root,'../ss002db/tools/local-test-center');
  const raw = localCommand(process.platform==='win32'?'npx.cmd':'npx',
    ['--yes','supabase@2.121.0','status','--workdir',workdir,'--output','json']);
  const status = JSON.parse(raw);
  if (status.API_URL!==api || !status.ANON_KEY) throw Error('LOCAL_API_MISMATCH');
  return status.ANON_KEY;
}
export async function auth(path, key, body) {
  const response = await fetch(api+'/auth/v1/'+path,{
    method:'POST',headers:{apikey:key,'Content-Type':'application/json'},
    body:JSON.stringify(body),signal:AbortSignal.timeout(15000),redirect:'error'
  });
  if (!response.ok) throw Error('AUTH_HTTP_'+response.status);
  return response.json();
}
export async function signIn(account, key) {
  const session = await auth('token?grant_type=password',key,{email:account.email,password:account.password});
  if (!session.access_token || !session.user?.id) throw Error('AUTH_SESSION_MISSING');
  return session;
}
export function ensureServices() {
  assertLocal();
  const ids = docker(['ps','-aq','--filter','label=com.supabase.cli.project=ss002qb']).split(/\s+/).filter(Boolean);
  const items = JSON.parse(docker(['inspect',...ids]));
  for (const item of items) {
    if (item.Config.Labels['com.docker.compose.project'] !== 'ss002qb') throw Error('CONTAINER_SCOPE_MISMATCH');
    if (item.State.Status !== 'running') docker(['start',item.Name.slice(1)]);
  }
}
export async function waitForApi() {
  for (let i=0;i<45;i++) {
    try { if ((await fetch(api+'/auth/v1/health',{signal:AbortSignal.timeout(2000)})).ok) return; } catch {}
    await new Promise(r=>setTimeout(r,2000));
  }
  throw Error('LOCAL_AUTH_NOT_READY');
}
