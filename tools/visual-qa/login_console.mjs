import { chromium } from 'playwright';
import { readFileSync, mkdirSync, writeFileSync } from 'node:fs';
import { resolve, dirname } from 'node:path';

/** Exercise Console sign-in against isolated local Auth and capture its result. */
async function main() {
  const credentials = JSON.parse(readFileSync(resolve('build/visual-qa/local-users.json'), 'utf8'));
  const browser = await chromium.launch({ channel: 'chrome' });
  try {
    const page = await browser.newPage({ viewport: { width: 1366, height: 768 } });
    await page.route('**/*', route => {
      const target = new URL(route.request().url());
      return ['localhost', '127.0.0.1', 'www.gstatic.com', 'fonts.gstatic.com'].includes(target.hostname) ? route.continue() : route.abort();
    });
    const auth = [];
    page.on('response', response => { if (response.url().includes('/auth/v1/token')) auth.push(response.status()); });
    await page.goto('http://127.0.0.1:60432/', { waitUntil: 'domcontentloaded' });
    await page.locator('flt-glass-pane').waitFor({ state: 'attached', timeout: 120000 });
    await page.waitForTimeout(3000);
    await page.mouse.click(996, 321);
    await page.keyboard.insertText(credentials.managerEmail);
    await page.mouse.click(998, 377);
    await page.keyboard.insertText(credentials.managerPassword);
    await page.mouse.click(998, 441);
    await page.waitForTimeout(12000);
    if (!auth.includes(200)) throw Error(`Local Console UI login did not succeed: ${auth.join(',') || 'no auth response'}`);
    const output = resolve('docs/qa/phase-0-visual/screenshots/41-console-dashboard/console-manager-1366x768.png');
    mkdirSync(dirname(output), { recursive: true });
    await page.screenshot({ path: output, animations: 'disabled' });
    const result = { authStatuses: auth, finalUrl: page.url(), screenshot: output };
    writeFileSync(resolve('build/visual-qa/console-login-result.json'), JSON.stringify(result, null, 2));
    console.log(JSON.stringify(result));
  } finally { await browser.close(); }
}
main().catch(error => { console.error(error.message); process.exitCode = 1; });
