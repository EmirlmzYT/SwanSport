import { chromium } from 'playwright';
import { readFileSync, mkdirSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';

const user = JSON.parse(readFileSync(resolve('build/phase-1/local-users.json'), 'utf8'));
const evidence = resolve('docs/delivery/phase-1/screenshots');
const names = [
  ['Ada', 'Yalın'], ['Ada', 'Yalın'], ['Aras', 'Yüce'], ['Asya', 'Poyraz'],
  ['Bora', 'Akın'], ['Çağla', 'Işık'], ['Can', 'Özkan'], ['Defne', 'Tan'],
  ['Duru', 'Koral'], ['Ece', 'Altay'], ['Efe', 'Arman'], ['Ela', 'Tuna'],
  ['Emir', 'Güven'], ['İdil', 'Eren'], ['Kaan', 'Işık'], ['Merve', 'Çelik'],
  ['Nehir', 'Şen'], ['Oğuz', 'Demir'], ['Selin', 'Uçar'], ['Yağmur', 'Kılıç'],
];
const repeat = process.argv.includes('--repeat');
const nova = process.argv.includes('--nova');
const invalid = process.argv.includes('--invalid');
const academyOwner = process.argv.includes('--academy-owner');
const prefix = academyOwner ? 'console-ss003-csv20' : nova ? 'console-nova-csv20' : 'console-csv20';

/** Import one 20-person synthetic CSV through real Console controls. */
async function main() {
  mkdirSync(evidence, { recursive: true });
  const csv = resolve('build/phase-1/athlete-import-20.csv');
  writeFileSync(csv, invalid
    ? '\uFEFFreferans_kodu;ad;soyad;mevki\nERR-01;Ada;Yalın;\nERR-01;Ada;Yalın;\nERR-03;Asya;;Saha\n'
    : '\uFEFFreferans_kodu;ad;soyad;mevki\n' + names.map(([first, last], i) =>
      `SSP1002-A-${String(i + 1).padStart(2, '0')};${first};${last};${i < 2 ? 'Kaleci' : 'Saha'}`).join('\n') + '\n');
  const browser = await chromium.launch({ channel: 'chrome' });
  const page = await browser.newPage({ viewport: { width: 1366, height: 768 } });
  page.setDefaultTimeout(15000);
  const authStatuses = [];
  page.on('response', response => {
    if (response.url().includes('/auth/v1/token')) authStatuses.push(response.status());
  });
  try {
    await page.route('**/*', route => {
      const host = new URL(route.request().url()).hostname;
      return ['localhost', '127.0.0.1', 'www.gstatic.com', 'fonts.gstatic.com'].includes(host)
        ? route.continue() : route.abort();
    });
    await page.goto('http://127.0.0.1:60444/', { waitUntil: 'domcontentloaded' });
    console.log('Console loaded');
    await page.locator('flt-glass-pane').waitFor({ state: 'attached', timeout: 120000 });
    await page.waitForTimeout(3000);
    await page.mouse.click(996, 321);
    await page.keyboard.insertText(academyOwner ? user.parentEmail : nova ? user.novaManagerEmail : user.managerEmail);
    await page.mouse.click(998, 377);
    await page.keyboard.insertText(academyOwner ? user.parentPassword : nova ? user.novaManagerPassword : user.managerPassword);
    await page.mouse.click(998, 441);
    await page.waitForTimeout(7000);
    console.log('Login attempted', authStatuses);
    if (!authStatuses.includes(200)) throw Error('Synthetic manager login failed');
    if (process.argv.includes('--owner-inspect')) {
      await page.screenshot({ path: resolve('build/phase-1/ss003-console-after-login.png') });
      console.log(JSON.stringify({ authStatuses, route: page.url() }));
      return;
    }
    await page.mouse.click(75, 560);
    await page.waitForTimeout(3000);
    if (!page.url().endsWith('/sporcular')) throw Error('Roster did not open');
    console.log('Roster opened');
    await page.mouse.click(academyOwner ? 975 : 1060, 101);
    await page.waitForTimeout(600);
    if (academyOwner) await page.screenshot({ path: resolve('build/phase-1/ss003-csv-dialog.png') });
    if (process.argv.includes('--dialog-inspect')) return;
    const chooserPromise = page.waitForEvent('filechooser', { timeout: 5000 }).catch(() => null);
    await page.mouse.click(458, 403);
    const chooser = await chooserPromise;
    if (chooser) await chooser.setFiles(csv);
    else await page.locator('input[type="file"]').setInputFiles(csv);
    console.log('CSV selected');
    await page.waitForTimeout(1000);
    if (invalid) {
      await page.screenshot({ path: resolve(evidence, 'console-csv-invalid-1366x768.png') });
      console.log(JSON.stringify({ authStatuses, route: page.url(), invalidPreview: true }));
      return;
    }
    if (!repeat) await page.screenshot({ path: resolve(evidence, `${prefix}-preview-1366x768.png`) });
    await page.mouse.click(888, 581);
    await page.waitForTimeout(13000);
    await page.screenshot({ path: resolve(evidence,
      `${prefix}-${repeat ? 'repeat' : 'result'}-1366x768.png`) });
    console.log(JSON.stringify({ authStatuses, route: page.url(), csvRows: names.length }));
  } finally { await browser.close(); }
}

main().catch(error => { console.error(error.message); process.exitCode = 1; });
