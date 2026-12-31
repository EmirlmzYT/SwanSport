import { spawn, spawnSync } from 'node:child_process';
import { existsSync, mkdirSync, writeFileSync, readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { root, privateDir, assertLocal, docker, capture } from './inventory.mjs';
import { ensureServices, waitForApi, publicKey, api } from './backend.mjs';
import { loadVault } from './vault.mjs';
import { localCommand } from '../local_command.mjs';

const center='http://127.0.0.1:60880';
async function running() {
  try { return (await (await fetch(center+'/health',{signal:AbortSignal.timeout(1000)})).json()).service==='swansport-unified-qa'; }
  catch { return false; }
}
function openCenter() {
  if(process.platform==='win32') spawn('powershell.exe',['-NoProfile','-NonInteractive','-Command',
    "Start-Process 'http://127.0.0.1:60880'"],{windowsHide:true,stdio:'ignore',detached:true}).unref();
  else console.log(center);
}
async function main() {
  if(await running()) {openCenter();return;}
  if(spawnSync('docker',['info'],{stdio:'ignore',windowsHide:true}).status!==0) {
    const desktop='C:/Program Files/Docker/Docker/Docker Desktop.exe';
    if(!existsSync(desktop)) throw Error('DOCKER_DESKTOP_MISSING');
    spawn(desktop,[],{windowsHide:true,detached:true,stdio:'ignore'}).unref();
    for(let i=0;i<45;i++) {
      if(spawnSync('docker',['info'],{stdio:'ignore',windowsHide:true}).status===0) break;
      await new Promise(r=>setTimeout(r,2000));
    }
  }
  assertLocal();ensureServices();await waitForApi();capture();
  if(!loadVault().length) {
    const result=spawnSync(process.execPath,[resolve(root,'tools/unified-test-center/prepare.mjs')],{stdio:'inherit',windowsHide:true});
    if(result.status!==0) throw Error('ACCOUNT_PREPARATION_FAILED');
  }
  mkdirSync(privateDir,{recursive:true});
  const defines=resolve(privateDir,'flutter-defines.json');
  writeFileSync(defines,JSON.stringify({SUPABASE_URL:api,SUPABASE_ANON_KEY:publicKey()}),{mode:0o600});
  const stamp=resolve(privateDir,'web-build-stamp.txt');
  const revision=localCommand('git',['rev-parse','HEAD']);
  if(!existsSync(stamp)||readFileSync(stamp,'utf8')!==revision) {
    for(const app of ['app','pro','console']) {
      console.log('Building '+app+' web preview...');
      localCommand(process.platform==='win32'?'flutter.bat':'flutter',
        ['build','web','--release','--no-pub','--no-wasm-dry-run','-t','lib/main_development.dart',
          '--dart-define=APP_ENV=development','--dart-define=ENABLE_DEBUG_TOOLS=false',
          '--dart-define-from-file='+defines],
        {cwd:resolve(root,'apps/swansport_'+app),stage:'BUILD_'+app});
    }
    writeFileSync(stamp,revision);
  }
  await import('./server.mjs');
  for(let i=0;i<20&&!await running();i++) await new Promise(r=>setTimeout(r,250));
  if(!await running()) throw Error('CENTER_START_FAILED');
  openCenter();
}
main().catch(e=>{console.error(e.message);process.exitCode=1});
