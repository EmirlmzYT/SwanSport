import { chromium } from 'playwright';
import { mkdirSync } from 'node:fs';
import { resolve, dirname } from 'node:path';

/** Open App's sign-in screen from the guest landing CTA. */
async function main() {
  const browser = await chromium.launch({ channel: 'chrome' });
  try {
    const page = await browser.newPage({ viewport: { width: 390, height: 844 } });
    await page.route('**/*', route => {
      const target = new URL(route.request().url());
      return ['localhost', '127.0.0.1', 'www.gstatic.com', 'fonts.gstatic.com'].includes(target.hostname) ? route.continue() : route.abort();
    });
    await page.goto('http://127.0.0.1:60430/', { waitUntil: 'domcontentloaded' });
    await page.locator('flt-glass-pane').waitFor({ state: 'attached', timeout: 120000 });
    await page.waitForTimeout(5000);
    await page.mouse.click(195, 330);
    await page.waitForTimeout(5000);
    const output = resolve('docs/qa/phase-0-visual/screenshots/01-app-auth/F006-app-login-390x844.png');
    mkdirSync(dirname(output), { recursive: true });
    await page.screenshot({ path: output, animations: 'disabled' });
    console.log(JSON.stringify({ finalUrl: page.url(), screenshot: output }));
  } finally { await browser.close(); }
}
main().catch(error => { console.error(error.message); process.exitCode = 1; });
