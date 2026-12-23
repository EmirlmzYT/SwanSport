import { chromium } from 'playwright';
import { readFileSync, mkdirSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';

/** Exercise the existing Console roster's CSV import with synthetic data. */
async function main() {
  const user = JSON.parse(readFileSync(resolve('build/phase-1/local-users.json'), 'utf8'));
  const browser = await chromium.launch({ channel: 'chrome' });
  const evidence = resolve('docs/delivery/phase-1/screenshots');
  mkdirSync(evidence, { recursive: true });
  const page = await browser.newPage({ viewport: { width: 1366, height: 768 } });
  const auth = [];
  page.on('response', response => {
    if (response.url().includes('/auth/v1/token')) auth.push(response.status());
  });
  try {
    await page.route('**/*', route => {
      const host = new URL(route.request().url()).hostname;
      return ['localhost', '127.0.0.1', 'www.gstatic.com', 'fonts.gstatic.com'].includes(host)
        ? route.continue() : route.abort();
    });
    await page.goto('http://127.0.0.1:60444/', { waitUntil: 'domcontentloaded' });
    await page.locator('flt-glass-pane').waitFor({ state: 'attached', timeout: 120000 });
    await page.waitForTimeout(3000);
    await page.mouse.click(996, 321);
    await page.keyboard.insertText(user.managerEmail);
    await page.mouse.click(998, 377);
    await page.keyboard.insertText(user.managerPassword);
    await page.mouse.click(998, 441);
    await page.waitForTimeout(7000);
    if (!auth.includes(200)) throw Error('Synthetic manager login failed');
    await page.mouse.click(75, 560);
    await page.waitForTimeout(3500);
    if (!page.url().endsWith('/sporcular')) throw Error(`Roster not open: ${page.url()}`);
    await page.screenshot({ path: resolve(evidence, 'console-csv-button-1366x768.png') });
    await page.mouse.click(1060, 101);
    await page.waitForTimeout(700);
    await page.screenshot({ path: resolve(evidence, 'console-csv-dialog-1366x768.png') });
    const sample = resolve('build/phase-1/athlete-import-sample.csv');
    writeFileSync(sample, '\uFEFFreferans_kodu;ad;soyad;mevki\nP1-CSV-01;Merve;Işık;Kaleci\nP1-CSV-02;Deniz;Çağlar;Forvet\n');
    const chooserPromise = page.waitForEvent('filechooser', { timeout: 5000 }).catch(() => null);
    await page.mouse.click(458, 403);
    const chooser = await chooserPromise;
    if (chooser) {
      await chooser.setFiles(sample);
    } else {
      const input = page.locator('input[type="file"]');
      if (await input.count() === 0) throw Error('CSV file picker did not open');
      await input.setInputFiles(sample);
    }
    await page.waitForTimeout(1000);
    await page.screenshot({ path: resolve(evidence, 'console-csv-preview-1366x768.png') });
    await page.mouse.click(888, 581);
    await page.waitForTimeout(3000);
    await page.screenshot({ path: resolve(evidence, 'console-csv-result-1366x768.png') });
    console.log(JSON.stringify({ auth, rosterUrl: page.url() }));
  } finally { await browser.close(); }
}

main().catch(error => { console.error(error.message); process.exitCode = 1; });
