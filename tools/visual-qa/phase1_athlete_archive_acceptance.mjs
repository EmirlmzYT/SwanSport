import { chromium } from 'playwright';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';

const user = JSON.parse(readFileSync(resolve('build/phase-1/local-users.json'), 'utf8'));
const evidence = resolve('docs/delivery/phase-1/screenshots');

/** Checks the existing reversible inactive/active roster actions in Chrome. */
async function main() {
  const browser = await chromium.launch({ channel: 'chrome' });
  const page = await browser.newPage({ viewport: { width: 1366, height: 768 } });
  const auth = [];
  const writes = [];
  page.on('response', response => {
    if (response.url().includes('/auth/v1/token')) auth.push(response.status());
    if (response.url().includes('/rest/v1/athletes') &&
        response.request().method() === 'PATCH') writes.push(response.status());
  });
  try {
    await page.route('**/*', route => {
      const host = new URL(route.request().url()).hostname;
      return ['localhost', '127.0.0.1', 'www.gstatic.com', 'fonts.gstatic.com'].includes(host)
        ? route.continue() : route.abort();
    });
    await page.goto('http://127.0.0.1:60444/', { waitUntil: 'domcontentloaded' });
    await page.locator('flt-glass-pane').waitFor({ state: 'attached', timeout: 120000 });
    await page.waitForTimeout(3500);
    await page.mouse.click(996, 321);
    await page.keyboard.insertText(user.managerEmail);
    await page.mouse.click(998, 377);
    await page.keyboard.insertText(user.managerPassword);
    await page.mouse.click(998, 441);
    await page.waitForTimeout(7000);
    if (!auth.includes(200)) throw Error('Manager login failed');
    await page.mouse.click(75, 560);
    await page.waitForTimeout(3500);
    await page.mouse.click(282, 194);
    await page.waitForTimeout(500);
    await page.screenshot({ path: resolve('build/phase-1/archive-action-menu.png') });
    if (process.argv.includes('--inspect')) return;
    if (process.argv.includes('--reactivate-only')) {
      await page.mouse.click(533, 158);
      await page.waitForTimeout(1600);
      await page.screenshot({ path: resolve(evidence, 'console-athlete-reactivated-1366x768.png') });
      console.log(JSON.stringify({ auth, writes, route: page.url() }));
      return;
    }
    await page.mouse.click(660, 158);
    await page.waitForTimeout(1600);
    await page.screenshot({ path: resolve(evidence, 'console-athlete-inactive-1366x768.png') });
    if (process.argv.includes('--inactive-only')) {
      console.log(JSON.stringify({ auth, writes, route: page.url() }));
      return;
    }
    await page.mouse.click(282, 194);
    await page.waitForTimeout(500);
    await page.mouse.click(533, 158);
    await page.waitForTimeout(1600);
    await page.screenshot({ path: resolve(evidence, 'console-athlete-reactivated-1366x768.png') });
    console.log(JSON.stringify({ auth, writes, route: page.url() }));
  } finally {
    await browser.close();
  }
}

main().catch(error => { console.error(error.message); process.exitCode = 1; });
