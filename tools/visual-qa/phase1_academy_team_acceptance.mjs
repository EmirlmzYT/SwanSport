import { chromium } from 'playwright';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';

const user = JSON.parse(readFileSync(resolve('build/phase-1/local-users.json'), 'utf8'));

/** Inspects the owner's real App team setup route after authentication. */
async function main() {
  const browser = await chromium.launch({ channel: 'chrome' });
  const page = await browser.newPage({ viewport: { width: 390, height: 844 } });
  const auth = [];
  const sportWrites = [];
  const teamWrites = [];
  page.on('response', response => {
    if (response.url().includes('/auth/v1/token')) auth.push(response.status());
    if (response.url().includes('/rest/v1/rpc/set_club_training_sports')) sportWrites.push(response.status());
    if (response.url().includes('/rest/v1/teams') && response.request().method() === 'POST') teamWrites.push(response.status());
  });
  try {
    await page.route('**/*', route => {
      const host = new URL(route.request().url()).hostname;
      return ['localhost', '127.0.0.1', 'www.gstatic.com', 'fonts.gstatic.com'].includes(host)
        ? route.continue() : route.abort();
    });
    const origin = 'http://127.0.0.1:60446';
    await page.goto(`${origin}/`, { waitUntil: 'domcontentloaded' });
    await page.locator('flt-glass-pane').waitFor({ state: 'attached', timeout: 120000 });
    await page.waitForTimeout(5000);
    await page.goto(`${origin}/#/auth`, { waitUntil: 'domcontentloaded' });
    await page.waitForTimeout(3500);
    await page.mouse.click(170, 367);
    await page.keyboard.insertText(user.parentEmail);
    await page.mouse.click(170, 455);
    await page.keyboard.insertText(user.parentPassword);
    await page.mouse.click(185, 526);
    await page.waitForTimeout(9000);
    if (!auth.includes(200)) throw Error('Owner login failed');
    const target = process.argv.includes('--settings') ? 'settings' : 'teams';
    await page.goto(`${origin}/#/${target}`, { waitUntil: 'domcontentloaded' });
    await page.waitForTimeout(9000);
    await page.screenshot({ path: resolve(`build/phase-1/academy-${target}-route.png`) });
    if (process.argv.includes('--verify-teams')) {
      await page.screenshot({ path: resolve('docs/delivery/phase-1/screenshots/app-academy-two-teams-relogin-390x844.png') });
    }
    if (process.argv.includes('--sports-inspect')) {
      await page.mouse.click(190, 297);
      await page.waitForTimeout(1200);
      await page.screenshot({ path: resolve('build/phase-1/academy-sports-sheet.png') });
    }
    if (process.argv.includes('--save-sports')) {
      await page.mouse.click(190, 297);
      await page.waitForTimeout(900);
      await page.mouse.click(330, 369);
      await page.mouse.click(160, 174);
      await page.keyboard.insertText('Futbol');
      await page.waitForTimeout(600);
      await page.screenshot({ path: resolve('build/phase-1/academy-futbol-filter.png') });
      if (process.argv.includes('--filter-inspect')) return;
      await page.mouse.click(330, 225);
      await page.screenshot({ path: resolve('docs/delivery/phase-1/screenshots/app-academy-sports-390x844.png') });
      await page.mouse.click(195, 811);
      await page.waitForTimeout(1800);
      if (!sportWrites.some(status => status >= 200 && status < 300)) {
        throw Error(`Club sports save failed: ${sportWrites}`);
      }
    }
    if (process.argv.includes('--team-form')) {
      await page.mouse.click(365, 28);
      await page.waitForTimeout(1100);
      await page.screenshot({ path: resolve('build/phase-1/academy-team-form.png') });
      if (process.argv.includes('--team-menu')) {
        await page.mouse.click(200, 529);
        await page.waitForTimeout(500);
        await page.screenshot({ path: resolve('build/phase-1/academy-team-menu.png') });
      }
    }
    if (process.argv.includes('--create-teams')) {
      for (const [name, optionY] of [['SS003 U15 Futbol', 577], ['SS003 U15 Basketbol', 529]]) {
        await page.mouse.click(365, 28);
        await page.waitForTimeout(650);
        await page.mouse.click(130, 445);
        await page.keyboard.insertText(name);
        await page.mouse.click(190, 530);
        await page.waitForTimeout(350);
        await page.mouse.click(140, optionY);
        await page.mouse.click(140, 615);
        await page.keyboard.insertText('U15');
        await page.screenshot({ path: resolve(`docs/delivery/phase-1/screenshots/app-academy-team-${teamWrites.length + 1}-form-390x844.png`) });
        await page.mouse.click(195, 760);
        await page.waitForTimeout(1500);
      }
      await page.screenshot({ path: resolve('docs/delivery/phase-1/screenshots/app-academy-two-teams-390x844.png') });
    }
    console.log(JSON.stringify({ auth, route: page.url(), sportWrites, teamWrites }));
  } finally {
    await browser.close();
  }
}

main().catch(error => { console.error(error.message); process.exitCode = 1; });
