import { chromium } from 'playwright';
import { readFileSync, mkdirSync, writeFileSync } from 'node:fs';
import { resolve, dirname } from 'node:path';

/** Sign in to App through its real form using only the isolated local account. */
async function main() {
  const credentials = JSON.parse(readFileSync(resolve('build/visual-qa/local-users.json'), 'utf8'));
  const browser = await chromium.launch({ channel: 'chrome' });
  try {
    const page = await browser.newPage({ viewport: { width: 390, height: 844 } });
    await page.route('**/*', route => {
      const target = new URL(route.request().url());
      return ['localhost', '127.0.0.1', 'www.gstatic.com', 'fonts.gstatic.com'].includes(target.hostname) ? route.continue() : route.abort();
    });
    const auth = [];
    page.on('response', response => { if (response.url().includes('/auth/v1/token')) auth.push({ origin: new URL(response.url()).origin, status: response.status() }); });
    await page.goto('http://127.0.0.1:60430/', { waitUntil: 'domcontentloaded' });
    await page.locator('flt-glass-pane').waitFor({ state: 'attached', timeout: 120000 });
    await page.waitForTimeout(5000);
    await page.mouse.click(195, 330);
    await page.waitForTimeout(3500);
    await page.mouse.click(170, 295);
    await page.keyboard.insertText(credentials.managerEmail);
    await page.mouse.click(170, 382);
    await page.keyboard.insertText(credentials.managerPassword);
    await page.mouse.click(185, 457);
    await page.waitForTimeout(10000);
    if (!auth.some(x => x.origin === 'http://127.0.0.1:59421' && x.status === 200)) throw Error('App UI login did not reach isolated local Auth');
    const output = resolve('docs/qa/phase-0-visual/screenshots/02-app-home/F036-app-feed-manager-390x844.png');
    mkdirSync(dirname(output), { recursive: true });
    await page.screenshot({ path: output, animations: 'disabled' });
    const result = { auth, finalUrl: page.url(), screenshot: output };
    writeFileSync(resolve('build/visual-qa/app-login-result.json'), JSON.stringify(result, null, 2));
    console.log(JSON.stringify(result));
  } finally { await browser.close(); }
}
main().catch(error => { console.error(error.message); process.exitCode = 1; });
