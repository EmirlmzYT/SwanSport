import { readFileSync, existsSync } from 'node:fs';
import { resolve } from 'node:path';
import { root, sql } from './inventory.mjs';
import { loadVault, saveVault } from './vault.mjs';

export const targets = [
  ['ADMIN-01','Platform yöneticisi','Yönetici'],['CLUB-01','SS003 kulüp yöneticisi','Yönetici'],
  ['CLUB-02','İkinci kulüp yöneticisi','Yönetici'],
  ...[1,2,3,4,5].map(n=>['COACH-0'+n,n+'. kademe antrenör','Antrenör']),
  ['ATHLETE-01','Lisanslı sporcu','Sporcu'],['ATHLETE-02','Ferdi sporcu','Sporcu'],
  ...[1,2,3].map(n=>['PARENT-0'+n,'Veli '+n,'Veli']),
  ['ACCOUNTANT-01','Muhasebeci','Finans'],['MEMBER-01','Normal kullanıcı','Üye'],
];
const read = path => existsSync(path) ? JSON.parse(readFileSync(path,'utf8').replace(/^\uFEFF/,'')) : {};

// Import only the explicitly selected local QA identities. Existing passwords are never changed.
export function importExisting() {
  const list = loadVault().filter(a=>a.id && a.email);
  const qa = read(resolve(root,'build/qa-environment/accounts.json'));
  const old = read(resolve(root,'build/phase-1/local-users.json'));
  const selected = [
    ['ADMIN-01',qa.admin],
    ['CLUB-01',{email:old.parentEmail,password:old.parentPassword}],
    ['CLUB-02',{email:old.novaManagerEmail,password:old.novaManagerPassword}],
    ['COACH-02',qa.coachBasketball],['PARENT-01',qa.parentA],['PARENT-02',qa.parentB],['PARENT-03',qa.parentC],
    ['ACCOUNTANT-01',{email:old.accountantEmail,password:old.accountantPassword}],
  ];
  for (const [id, account] of selected) {
    if (account?.email && account?.password && !list.some(a=>a.id===id || a.email===account.email)) {
      list.push({...account, id});
    }
  }
  saveVault(list);
  return list;
}
const quote = s => "'"+s.replaceAll("'","''")+"'";
export function describe(account) {
  if (!account?.email) return null;
  const raw = sql(`select jsonb_build_object('id',p.id,'name',p.full_name,'admin',p.is_platform_admin,
    'memberships',coalesce((select jsonb_agg(jsonb_build_object('role',m.role,'level',m.coach_level,
      'status',m.status,'club',c.name,'team',t.name) order by m.id) from public.club_memberships m
      join public.clubs c on c.id=m.club_id left join public.teams t on t.id=m.team_id where m.profile_id=p.id),'[]'),
    'credentials',coalesce((select jsonb_agg(jsonb_build_object('kind',v.kind,'status',v.status,
      'level',v.coach_level,'expires',v.expires_on,'sport',v.sport_code))
      from public.profile_credentials v where v.profile_id=p.id),'[]'),
    'guardians', (select count(*) from public.guardians g where g.profile_id=p.id),
    'accountant',exists(select 1 from public.club_accountants ca where ca.profile_id=p.id and ca.status='active'),
    'athlete',exists(select 1 from public.athletes a where a.profile_id=p.id))
    from public.profiles p join auth.users u on u.id=p.id where lower(u.email)=lower(${quote(account.email)});`);
  return raw ? JSON.parse(raw) : null;
}
export function roleReady(id, p) {
  if (!p) return false;
  const active = p.memberships.filter(m=>m.status==='active');
  if (id==='ADMIN-01') return p.admin;
  if (id==='CLUB-01') return active.some(m=>m.role==='club_admin' && m.club==='SS003 Test Akademisi');
  if (id==='CLUB-02') return active.some(m=>m.role==='club_admin' && m.club!=='SS003 Test Akademisi');
  const today=new Date(Date.now()+3*60*60*1000).toISOString().slice(0,10);
  const valid=c=>c.status==='approved' && (!c.expires || c.expires>=today);
  if (id.startsWith('COACH-')) return active.some(m=>m.role==='coach' && m.level===Number(id.slice(-2))) &&
    p.credentials.some(c=>c.kind==='coach' && valid(c) && c.level===Number(id.slice(-2)));
  if (id.startsWith('ATHLETE-')) return p.athlete && p.credentials.some(c=>valid(c) &&
    c.kind===(id==='ATHLETE-01'?'athlete_licensed':'athlete_individual'));
  if (id.startsWith('PARENT-')) return p.guardians >= (id==='PARENT-02'?2:1);
  if (id.startsWith('ACCOUNTANT-')) return p.accountant;
  return true;
}
