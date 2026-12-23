import { chromium } from 'playwright';
import { readFileSync, mkdirSync, writeFileSync } from 'node:fs';
import { resolve, dirname } from 'node:path';

/** Capture the locally authenticated Pro navigation and attendance surfaces. */
async function main() {
  const credentials = JSON.parse(readFileSync(resolve('build/visual-qa/local-users.json'), 'utf8'));
  const browser = await chromium.launch({ channel: 'chrome' });
  const root = 'docs/qa/phase-0-full-acceptance/screenshots';
  const result = { authStatuses: [], screenshots: [], eventIds: [] };
  try {
    const page = await browser.newPage({ viewport: { width: 390, height: 844 } });
    await page.route('**/*', route => {
      const url = new URL(route.request().url());
      return ['localhost', '127.0.0.1', 'www.gstatic.com', 'fonts.gstatic.com'].includes(url.hostname)
        ? route.continue() : route.abort();
    });
    page.on('response', async response => {
      if (response.url().includes('/auth/v1/token')) result.authStatuses.push(response.status());
      if (response.url().includes('/rest/v1/events') && response.status() === 200) {
        try {
          const data = await response.json();
          if (Array.isArray(data)) result.eventIds.push(...data.map(row => ({ id: row.id, title: row.title })));
        } catch { /* A non-JSON response is not event evidence. */ }
      }
    });
    async function save(name) {
      const output = resolve(root, name);
      mkdirSync(dirname(output), { recursive: true });
      await page.screenshot({ path: output, animations: 'disabled' });
      result.screenshots.push(output);
    }
    await page.goto('http://127.0.0.1:60441/panel', { waitUntil: 'domcontentloaded' });
    await page.locator('flt-glass-pane').waitFor({ state: 'attached', timeout: 120000 });
    await page.waitForTimeout(3000);
    await page.mouse.click(170, 421);
    await page.keyboard.insertText(credentials.managerEmail);
    await page.mouse.click(170, 485);
    await page.keyboard.insertText(credentials.managerPassword);
    await page.mouse.click(180, 549);
    await page.waitForTimeout(9000);
    if (!result.authStatuses.includes(200)) throw Error('Local Pro login did not return HTTP 200');
    await save('pro/SS-VIS-003-after-390x844.png');
    await page.mouse.click(80, 568);
    await page.waitForTimeout(6000);
    await save('pro/SS-VIS-002-after-390x844.png');
    await page.setViewportSize({ width: 320, height: 568 });
    await page.waitForTimeout(1000);
    await save('pro/F124-attendance-320x568.png');
    writeFileSync(resolve('build/visual-qa/ss004-pro-result.json'), JSON.stringify(result, null, 2));
    console.log(JSON.stringify({ authStatuses: result.authStatuses, screenshots: result.screenshots.length, events: result.eventIds.length }));
  } finally { await browser.close(); }
}

main().catch(error => { console.error(error.message); process.exitCode = 1; });
