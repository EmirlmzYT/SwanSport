import { chromium } from 'playwright';
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { resolve } from 'node:path';
import { createHash } from 'node:crypto';

/** Attempt each Console deep link with one local synthetic manager session. */
async function main() {
  const user = JSON.parse(readFileSync(resolve('build/visual-qa/local-users.json'), 'utf8'));
  const entries = JSON.parse(readFileSync(resolve('docs/qa/phase-0-visual/ACCEPTANCE_MATRIX.json'), 'utf8'))
    .entries.filter(entry => entry.application === 'Console');
  const browser = await chromium.launch({ channel: 'chrome' });
  const output = resolve('build/visual-qa/console-sweep');
  mkdirSync(output, { recursive: true });
  const results = [];
  try {
    const page = await browser.newPage({ viewport: { width: 1366, height: 768 } });
    await page.route('**/*', route => {
      const target = new URL(route.request().url());
      return ['localhost', '127.0.0.1', 'www.gstatic.com', 'fonts.gstatic.com'].includes(target.hostname)
        ? route.continue() : route.abort();
    });
    const auth = [];
    page.on('response', response => {
      if (response.url().includes('/auth/v1/token')) auth.push(response.status());
    });
    await page.goto('http://127.0.0.1:60443/', { waitUntil: 'domcontentloaded' });
    await page.locator('flt-glass-pane').waitFor({ state: 'attached', timeout: 120000 });
    await page.waitForTimeout(3000);
    await page.mouse.click(996, 321);
    await page.keyboard.insertText(user.managerEmail);
    await page.mouse.click(998, 377);
    await page.keyboard.insertText(user.managerPassword);
    await page.mouse.click(998, 441);
    await page.waitForTimeout(8000);
    if (!auth.includes(200)) throw Error('Local manager UI login failed');
    for (const entry of entries) {
      const target = `http://127.0.0.1:60443${entry.route}`;
      try {
        const response = await page.goto(target, { waitUntil: 'domcontentloaded', timeout: 60000 });
        await page.locator('flt-glass-pane').waitFor({ state: 'attached', timeout: 30000 });
        await page.waitForTimeout(1600);
        const path = resolve(output, `${entry.route_id}.png`);
        const bytes = await page.screenshot({ path, animations: 'disabled' });
        const hash = createHash('sha256').update(bytes).digest('hex').slice(0, 16);
        results.push({ route_id: entry.route_id, route: entry.route, http_status: response?.status(), final_url: page.url(), screenshot: path, image_hash: hash, status: 'OPENED_UNREVIEWED' });
      } catch (error) {
        results.push({ route_id: entry.route_id, route: entry.route, status: 'BLOCKED', error: String(error).slice(0, 250) });
      }
      console.log(`${entry.route_id} ${results.at(-1).status}`);
    }
    writeFileSync(resolve(output, 'results.json'), JSON.stringify({ source_commit: 'eaa25dc38863b2900068b15d89a0bcfc09834f48', results }, null, 2));
    console.log(JSON.stringify({ attempted: results.length, opened: results.filter(r => r.status === 'OPENED_UNREVIEWED').length, blocked: results.filter(r => r.status === 'BLOCKED').length }));
  } finally { await browser.close(); }
}

main().catch(error => { console.error(error.message); process.exitCode = 1; });
