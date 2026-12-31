import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { privateDir } from './inventory.mjs';

const file = resolve(privateDir, 'accounts.dpapi');
function transform(value, decrypt) {
  if (process.platform !== 'win32') throw Error('WINDOWS_DPAPI_REQUIRED');
  const script = `$ErrorActionPreference='Stop'; $ProgressPreference='SilentlyContinue'
    [Console]::InputEncoding=[Text.UTF8Encoding]::new()
    [Console]::OutputEncoding=[Text.UTF8Encoding]::new()
    Add-Type -AssemblyName System.Security
    $bytes=[Convert]::FromBase64String([Console]::In.ReadToEnd())
    $result=[Security.Cryptography.ProtectedData]::${decrypt ? 'Unprotect' : 'Protect'}(
      $bytes,$null,[Security.Cryptography.DataProtectionScope]::CurrentUser)
    [Console]::Write([Convert]::ToBase64String($result))`;
  const encoded = Buffer.from(script, 'utf16le').toString('base64');
  return execFileSync('powershell.exe', ['-NoProfile','-NonInteractive','-EncodedCommand',encoded],
    { input: Buffer.from(value).toString('base64'), encoding:'utf8', windowsHide:true }).trim();
}
export function loadVault() {
  if (!existsSync(file)) return [];
  return JSON.parse(Buffer.from(transform(Buffer.from(readFileSync(file,'utf8').trim(),'base64'),true),'base64').toString('utf8'));
}
export function saveVault(accounts) {
  mkdirSync(privateDir, {recursive:true});
  const encrypted = transform(Buffer.from(JSON.stringify(accounts)), false);
  writeFileSync(file, encrypted, {mode:0o600});
}
