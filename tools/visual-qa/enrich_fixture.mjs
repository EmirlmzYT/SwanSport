// Improves only the disposable ss002qb visual fixture; never targets hosted data.
import assert from 'node:assert/strict';
import { mkdirSync, writeFileSync } from 'node:fs';
import { localCommand } from '../local_command.mjs';

const container = 'supabase_db_ss002qb';
const project = 'ss002qb';
const names = [
  ['Ada', 'Yalın'], ['Efe', 'Arman'], ['Duru', 'Koral'], ['Mert', 'Sümer'],
  ['Lina', 'Derin'], ['Bora', 'Akın'], ['İdil', 'Eren'], ['Can', 'Özkan'],
  ['Sude', 'Arel'], ['Emir', 'Güven'], ['Mina', 'Sezer'], ['Kerem', 'Baran'],
  ['Ela', 'Tuna'], ['Aras', 'Yüce'], ['Defne', 'Tan'], ['Umut', 'Deniz'],
  ['Ece', 'Altay'], ['Kaan', 'Işık'], ['Asya', 'Poyraz'], ['Ozan', 'Sarp'],
];

const sql = source => localCommand('docker', [
  'exec', '-i', container, 'psql', '-U', 'postgres', '-d', 'postgres', '-v', 'ON_ERROR_STOP=1', '-At',
], { input: source, stage: 'visual fixture enrichment' });
const escaped = value => value.replaceAll("'", "''");

/** Keep every update inside the known local project and fixed synthetic IDs. */
function main() {
  const endpoint = JSON.parse(localCommand('docker', [
    'context', 'inspect', '--format', '{{json .Endpoints.docker.Host}}',
  ], { stage: 'Docker context check' }));
  assert.match(endpoint, /^(?:npipe:\/{4}\.\/pipe\/[A-Za-z0-9_.-]+|unix:\/\/\/[^\s]+)$/);
  const inspect = JSON.parse(localCommand('docker', ['inspect', container], { stage: 'Docker owner check' }))[0];
  assert.equal(inspect.Config.Labels['com.supabase.cli.project'], project);
  assert.equal(sql('select project from public._local_test_center_install'), project);

  const statements = ['begin;', "set local lock_timeout='15s';"];
  for (let group = 1; group <= 2; group++) {
    const clubId = group === 1 ? '53570000-0000-4000-8000-000000000101' : '53570000-0000-4000-8000-000000000201';
    const people = [
      ['manager', group === 1 ? 'Deniz Koral' : 'Selin Arman'],
      ['accountant', group === 1 ? 'Ekin Yalın' : 'Mahir Tan'],
      ['coach-1', group === 1 ? 'Barış Akın' : 'Eda Sarp'],
      ['coach-2', group === 1 ? 'Derya Sezer' : 'Tuna Poyraz'],
    ];
    for (let i = 1; i <= 20; i++) people.push([`parent-${i}`, `${names[i - 1][0]} ${names[i - 1][1]}`]);
    for (const [slug, fullName] of people) {
      statements.push(`update public.profiles p set full_name='${escaped(fullName)}' from auth.users u where p.id=u.id and u.email='ss002-club-${group}-${slug}@test.swansport.invalid';`);
    }
    for (let i = 1; i <= 20; i++) {
      const [first, last] = names[(i + (group === 2 ? 7 : 0) - 1) % names.length];
      const athleteId = `53570000-0000-4000-8000-${String(group * 1000 + 200 + i).padStart(12, '0')}`;
      statements.push(`update public.athletes set first_name='${escaped(first)}',last_name='${escaped(last)}' where id='${athleteId}' and club_id='${clubId}';`);
    }
    statements.push(`select set_config('request.jwt.claim.sub',(select id::text from auth.users where email='ss002-club-${group}-manager@test.swansport.invalid'),true);`);
    statements.push('set local role authenticated;');
    statements.push(`update public.teams set name='${group === 1 ? 'Swan Akademi' : 'Nova Spor'} U15 Futbol' where id='53570000-0000-4000-8000-${String(group * 1000 + 100).padStart(12, '0')}' and club_id='${clubId}';`);
    statements.push(`update public.teams set name='${group === 1 ? 'Swan Akademi' : 'Nova Spor'} U15 Basketbol' where id='53570000-0000-4000-8000-${String(group * 1000 + 101).padStart(12, '0')}' and club_id='${clubId}';`);
    statements.push(`update public.events set title='U15 Futbol Antrenmanı' where id='53570000-0000-4000-8000-${String(group * 1000 + 104).padStart(12, '0')}' and club_id='${clubId}';`);
    statements.push(`update public.announcements set title='Hafta Sonu Hazırlık Buluşması',body='Cumartesi saat 10.00’da kulüp sahasında takım çalışması yapılacak.' where id='53570000-0000-4000-8000-${String(group * 1000 + 105).padStart(12, '0')}' and club_id='${clubId}';`);
    statements.push('reset role;');
  }
  statements.push('commit;');
  mkdirSync('build/visual-qa', { recursive: true });
  writeFileSync('build/visual-qa/enrich_fixture.sql', statements.join('\n'));
  sql(statements.join('\n'));
  assert.equal(sql("select count(*) from public.athletes where first_name='Sporcu' and club_id in ('53570000-0000-4000-8000-000000000101','53570000-0000-4000-8000-000000000201')"), '0');
  console.log('Two isolated clubs have readable synthetic display names.');
}

main();
