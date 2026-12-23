import { chromium } from 'playwright';
import { readFileSync, mkdirSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';

const verifyOnly = process.argv.includes('--verify-only');

/** Capture the real Console roster flow against the isolated local backend. */
async function main() {
  const user = JSON.parse(readFileSync(resolve('build/phase-1/local-users.json'), 'utf8'));
  const browser = await chromium.launch({ channel: 'chrome' });
  const evidence = resolve('docs/delivery/phase-1/screenshots');
  mkdirSync(evidence, { recursive: true });
  const page = await browser.newPage({ viewport: { width: 1366, height: 768 } });
  const statuses = [];
  page.on('response', response => {
    if (response.url().includes('/auth/v1/token')) statuses.push(response.status());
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
    if (!statuses.includes(200)) throw Error('Synthetic manager login failed');
    await page.mouse.click(75, 560);
    await page.waitForTimeout(4000);
    if (!page.url().endsWith('/sporcular')) throw Error(`Roster navigation failed: ${page.url()}`);
    await page.screenshot({ path: resolve(evidence, 'console-roster-before-1366x768.png') });
    if (!verifyOnly) {
      await page.mouse.click(992, 101);
      await page.waitForTimeout(800);
      await page.screenshot({ path: resolve(evidence, 'console-add-athlete-form-1366x768.png') });
      await page.mouse.click(562, 336);
      await page.keyboard.insertText('Pelin');
      await page.mouse.click(562, 379);
      await page.keyboard.insertText('Işık');
      await page.mouse.click(841, 479);
      await page.waitForTimeout(3500);
      await page.screenshot({ path: resolve(evidence, 'console-roster-after-save-1366x768.png') });
    }
    await page.mouse.click(555, 100);
    await page.keyboard.press('Control+A');
    await page.keyboard.insertText('Pelin');
    await page.keyboard.press('Enter');
    await page.waitForTimeout(2500);
    await page.screenshot({ path: resolve(evidence, 'console-athlete-search-1366x768.png') });
    await page.goto('http://127.0.0.1:60444/', { waitUntil: 'domcontentloaded' });
    await page.waitForTimeout(4500);
    await page.mouse.click(75, 560);
    await page.waitForTimeout(2500);
    if (!page.url().endsWith('/sporcular')) throw Error(`Roster reopen failed: ${page.url()}`);
    await page.mouse.click(555, 100);
    await page.keyboard.press('Control+A');
    await page.keyboard.insertText('Pelin');
    await page.keyboard.press('Enter');
    await page.waitForTimeout(2500);
    await page.screenshot({ path: resolve(evidence, 'console-athlete-after-reload-1366x768.png') });
    writeFileSync(resolve('build/phase-1/console-ui-result.json'), JSON.stringify({ auth: statuses, rosterUrl: page.url() }, null, 2));
    console.log(JSON.stringify({ auth: statuses, rosterUrl: page.url() }));
  } finally { await browser.close(); }
}

main().catch(error => { console.error(error.message); process.exitCode = 1; });
