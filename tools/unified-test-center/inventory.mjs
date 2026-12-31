import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { mkdirSync, readFileSync, writeFileSync, existsSync } from 'node:fs';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

export const root = resolve(dirname(fileURLToPath(import.meta.url)), '../..');
export const privateDir = resolve(root, 'build/unified-qa');
export const baselineFile = resolve(privateDir, 'baseline.json');
export function docker(args, input) {
  return execFileSync('docker', args, { encoding: 'utf8', input, windowsHide: true }).trim();
}
export function assertLocal() {
  const endpoint = JSON.parse(docker(['context','inspect','--format','{{json .Endpoints.docker.Host}}']));
  if (!/^(npipe:\/\/\/\/\.\/pipe\/|unix:\/\/\/)/.test(endpoint)) throw Error('LOCAL_DOCKER_REQUIRED');
  const db = JSON.parse(docker(['inspect','supabase_db_ss002qb']))[0];
  if (db.Config.Labels['com.supabase.cli.project'] !== 'ss002qb' ||
      !db.Mounts.some(m => m.Type === 'volume' && m.Name === 'supabase_db_ss002qb'))
    throw Error('SS002QB_VOLUME_REQUIRED');
}
export function sql(statement) {
  assertLocal();
  return docker(['exec','-i','supabase_db_ss002qb','psql','-U','postgres','-d','postgres',
    '-v','ON_ERROR_STOP=1','-At'], statement);
}
export function snapshot() {
  return JSON.parse(sql(`select jsonb_build_object(
    'club',jsonb_build_object('id',c.id,'owner',c.created_by,'logo',c.logo_path,'name',c.name),
    'athletes',coalesce((select jsonb_agg(jsonb_build_object('id',a.id,'status',a.status,'branch',a.branch) order by a.id)
      from public.athletes a where a.club_id=c.id),'[]'),
    'teams',coalesce((select jsonb_agg(jsonb_build_object('id',t.id,'name',t.name,'sport',t.sport_code,
      'members',coalesce((select jsonb_agg(jsonb_build_object('id',m.id,'athlete',m.athlete_id) order by m.id)
        from public.team_memberships m where m.team_id=t.id),'[]')) order by t.id)
      from public.teams t where t.club_id=c.id),'[]'),
    'guardians',coalesce((select jsonb_agg(jsonb_build_object('id',g.id,'athlete',g.athlete_id,'profile',g.profile_id) order by g.id)
      from public.guardians g join public.athletes a on a.id=g.athlete_id where a.club_id=c.id),'[]'),
    'events',coalesce((select jsonb_agg(e.id order by e.id) from public.events e where e.club_id=c.id),'[]'),
    'training',coalesce((select jsonb_agg(e.id order by e.id) from public.training_sessions e where e.club_id=c.id),'[]'),
    'fees',coalesce((select jsonb_agg(e.id order by e.id) from public.fee_plans e where e.club_id=c.id),'[]'),
    'applications',coalesce((select jsonb_agg(jsonb_build_object('id',a.id,'status',a.status,'profile',a.profile_id) order by a.id)
      from public.club_applications a),'[]')
  ) from public.clubs c where c.name='SS003 Test Akademisi';`));
}
export function verify() {
  const current = snapshot();
  if (!existsSync(baselineFile)) throw Error('BASELINE_NOT_CAPTURED');
  const saved = JSON.parse(readFileSync(baselineFile, 'utf8'));
  const matches = JSON.stringify(saved) === JSON.stringify(current);
  return {matches, club: current.club.name, athletes: current.athletes.length,
    teams: current.teams.map(t => ({name:t.name, count:t.members.length})),
    guardians: current.guardians.length, applications: current.applications.length,
    digest: createHash('sha256').update(JSON.stringify(current)).digest('hex')};
}
export function capture() {
  assertLocal();
  mkdirSync(privateDir, {recursive:true});
  if (existsSync(baselineFile)) return verify();
  const data = snapshot();
  if (data.athletes.filter(a=>a.status==='active').length !== 20 ||
      data.teams.length !== 2 || data.teams.some(t=>t.members.length!==10))
    throw Error('UNEXPECTED_SS003_BASELINE');
  writeFileSync(baselineFile, JSON.stringify(data,null,2), {mode:0o600});
  const stamp = new Date().toISOString().replace(/[^0-9]/g,'');
  const inside = '/tmp/ssqa002-'+stamp+'.dump';
  const target = resolve(privateDir, 'ss002qb-'+stamp+'.dump');
  docker(['exec','supabase_db_ss002qb','pg_dump','-U','postgres','-d','postgres','-Fc','-f',inside]);
  docker(['cp','supabase_db_ss002qb:'+inside,target]);
  if (!docker(['exec','supabase_db_ss002qb','pg_restore','--list',inside]).includes('TABLE DATA'))
    throw Error('BACKUP_VALIDATION_FAILED');
  docker(['exec','supabase_db_ss002qb','rm',inside]);
  return {...verify(), backupSha256:createHash('sha256').update(readFileSync(target)).digest('hex')};
}
if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  console.log(JSON.stringify(process.argv[2] === 'capture' ? capture() : verify(),null,2));
}
