import { loadVault } from './vault.mjs';
import { publicKey, auth, signIn, api } from './backend.mjs';
import { sql } from './inventory.mjs';
import { randomUUID } from 'node:crypto';

const key=publicKey(), accounts=loadVault(), sessions=new Map();
const ids=['CLUB-01','CLUB-02'];
let switches=0, isolation=0;
try {
  for (const id of ids) sessions.set(id,await signIn(accounts.find(a=>a.id===id),key));
  const clubs=JSON.parse(sql(`select jsonb_agg(jsonb_build_object('profile',m.profile_id,'club',m.club_id))
    from public.club_memberships m where m.status='active' and m.role='club_admin';`));
  for (let i=0;i<20;i++) {
    const id=ids[i%2], other=ids[(i+1)%2];
    const session=await auth('token?grant_type=refresh_token',key,{refresh_token:sessions.get(id).refresh_token});
    sessions.set(id,session);
    const headers={apikey:key,Authorization:'Bearer '+session.access_token};
    const me=await fetch(api+'/auth/v1/user',{headers});
    if (!me.ok || (await me.json()).id!==session.user.id) throw Error('USER_MISMATCH');
    const otherClub=clubs.find(c=>c.profile===sessions.get(other).user.id)?.club;
    if (!otherClub) throw Error('OTHER_CLUB_MISSING');
    const response=await fetch(api+'/rest/v1/athletes?select=id&club_id=eq.'+otherClub,{headers});
    if (!response.ok || (await response.json()).length!==0) throw Error('CROSS_CLUB_ACCESS');
    switches++;isolation++;
  }
  const member=await signIn(accounts.find(a=>a.id==='MEMBER-01'),key);
  try {
    const denied=await fetch(api+'/rest/v1/rpc/review_credential',{
      method:'POST',headers:{apikey:key,Authorization:'Bearer '+member.access_token,
        'Content-Type':'application/json'},
      body:JSON.stringify({p_cred:randomUUID(),p_approve:false})
    });
    if(denied.status!==403 || (await denied.json()).code!=='42501') throw Error('ADMIN_GATE_FAILED');
    await fetch(api+'/auth/v1/logout?scope=local',{
      method:'POST',headers:{apikey:key,Authorization:'Bearer '+member.access_token}
    });
    let expired=false;
    try {await auth('token?grant_type=refresh_token',key,{refresh_token:member.refresh_token});}
    catch {expired=true;}
    if(!expired) throw Error('REVOKED_SESSION_ACCEPTED');
  } finally {
    await fetch(api+'/auth/v1/logout?scope=local',{
      method:'POST',headers:{apikey:key,Authorization:'Bearer '+member.access_token}
    }).catch(()=>{});
  }
  console.log(JSON.stringify({authRefreshSwitches:switches,crossClubRlsChecks:isolation,
    normalAdminRpcDenied:true,revokedRefreshRejected:true,scope:'API sessions and RLS'}));
} finally {
  for (const session of sessions.values()) await fetch(api+'/auth/v1/logout?scope=local',{
    method:'POST',headers:{apikey:key,Authorization:'Bearer '+session.access_token}
  }).catch(()=>{});
}
