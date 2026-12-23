import { chromium } from 'playwright';
import { readFileSync, mkdirSync, writeFileSync } from 'node:fs';
import { resolve, dirname } from 'node:path';

/** Revisit Console modules through its real sidebar with a synthetic manager. */
async function main() {
  const user = JSON.parse(readFileSync(resolve('build/visual-qa/local-users.json'), 'utf8'));
  const port = process.argv[2] ?? '60432';
  const retest = process.argv.includes('--attendance-only');
  const browser = await chromium.launch({ channel: 'chrome' });
  const result = { authStatuses: [], screens: [] };
  try {
    const page = await browser.newPage({ viewport: { width: 1366, height: 768 } });
    await page.route('**/*', route => {
      const url = new URL(route.request().url());
      return ['localhost', '127.0.0.1', 'www.gstatic.com', 'fonts.gstatic.com'].includes(url.hostname)
        ? route.continue() : route.abort();
    });
    page.on('response', response => {
      if (response.url().includes('/auth/v1/token')) result.authStatuses.push(response.status());
    });
    await page.goto(`http://127.0.0.1:${port}/`, { waitUntil: 'domcontentloaded' });
    await page.locator('flt-glass-pane').waitFor({ state: 'attached', timeout: 120000 });
    await page.waitForTimeout(3000);
    await page.mouse.click(996, 321);
    await page.keyboard.insertText(user.managerEmail);
    await page.mouse.click(998, 377);
    await page.keyboard.insertText(user.managerPassword);
    await page.mouse.click(998, 441);
    await page.waitForTimeout(9000);
    if (!result.authStatuses.includes(200)) throw Error('Console local login failed');
    for (const item of [
      { id: 'F176', name: 'athletes', x: 75, y: 560 },
      { id: 'F178', name: 'calendar', x: 75, y: 302 },
      { id: 'F179', name: 'attendance', x: 75, y: 345 },
      { id: 'F180', name: 'facilities', x: 75, y: 387 },
    ].filter(item => !retest || item.id === 'F179')) {
      await page.mouse.click(item.x, item.y);
      await page.waitForTimeout(3500);
      const output = resolve(`docs/qa/phase-0-full-acceptance/screenshots/console/${item.id}-${item.name}${retest ? '-after' : ''}-1366x768.png`);
      mkdirSync(dirname(output), { recursive: true });
      await page.screenshot({ path: output, animations: 'disabled' });
      result.screens.push({ ...item, url: page.url(), path: output });
    }
    writeFileSync(resolve(`build/visual-qa/ss004-console-${retest ? 'retest' : 'result'}.json`), JSON.stringify(result, null, 2));
    console.log(JSON.stringify({ auth: result.authStatuses, screens: result.screens.map(s => [s.id, s.url]) }));
  } finally { await browser.close(); }
}

main().catch(error => { console.error(error.message); process.exitCode = 1; });
