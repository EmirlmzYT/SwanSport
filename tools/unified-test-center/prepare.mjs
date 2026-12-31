import { randomBytes } from 'node:crypto';
import { importExisting, targets, describe, roleReady } from './accounts.mjs';
import { loadVault, saveVault } from './vault.mjs';
import { publicKey, auth, signIn } from './backend.mjs';

const key = publicKey();
let accounts = importExisting();
// Create only missing synthetic Auth identities. Authorization remains subject to normal review.
for (const [id] of targets) {
  if (accounts.some(a=>a.id===id)) continue;
  const account = {id,email:'ssqa002-'+id.toLowerCase()+'@test.swansport.invalid',
    password:randomBytes(24).toString('base64url')};
  accounts.push(account);
  saveVault(accounts);
  try { await auth('signup',key,{email:account.email,password:account.password,
    data:{full_name:'SS QA '+id}}); }
  catch { console.log(id,'SIGNUP_REQUIRES_REVIEW'); }
}
accounts = loadVault();
for (const a of accounts) {
  let login = false;
  try { await signIn(a,key); login=true; } catch {}
  const profile = describe(a);
  console.log(a.id,JSON.stringify({login,ready:login && roleReady(a.id,profile)}));
}
