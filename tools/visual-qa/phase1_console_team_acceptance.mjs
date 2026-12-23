import { chromium } from 'playwright';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';

const user = JSON.parse(readFileSync(resolve('build/phase-1/local-users.json'), 'utf8'));
const evidence = resolve('docs/delivery/phase-1/screenshots');

/** Opens an imported athlete's team tab in the real Console build. */
async function main() {
  const browser = await chromium.launch({ channel: 'chrome' });
  const page = await browser.newPage({ viewport: { width: 1366, height: 768 } });
  page.setDefaultTimeout(15000);
  const statuses = [];
  const teamFailures = [];
  page.on('response', r => {
    if (r.url().includes('/auth/v1/token')) statuses.push(r.status());
    if (r.url().includes('/rest/v1/team_memberships') && r.status() >= 400) {
      r.json().then(body => teamFailures.push({ status: r.status(), code: body.code, message: body.message }));
    }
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
    await page.waitForTimeout(3000);
    if (!page.url().endsWith('/sporcular')) throw Error('Roster did not open');
    await page.screenshot({ path: resolve(evidence, 'console-team-roster-1366x768.png') });
    await page.mouse.click(330, 285);
    await page.waitForTimeout(1500);
    await page.screenshot({ path: resolve(evidence, 'console-team-detail-1366x768.png') });
    await page.mouse.click(1039, 344);
    await page.waitForTimeout(1600);
    await page.screenshot({ path: resolve(evidence, 'console-team-memberships-1366x768.png') });
    await page.mouse.click(1272, 415);
    await page.waitForTimeout(1100);
    await page.screenshot({ path: resolve(evidence, 'console-team-license-blocked-1366x768.png') });
    if (!teamFailures.some(f => f.code === 'P0001' && f.message.includes('branş lisans kaydı gerekli'))) {
      throw Error('Expected license gate was not observed');
    }
    console.log(JSON.stringify({ login: true, route: page.url(), teamFailures }));
  } finally {
    await browser.close();
  }
}

main().catch(error => { console.error(error.message); process.exitCode = 1; });
