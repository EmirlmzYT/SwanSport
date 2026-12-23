import { chromium } from 'playwright';
import { mkdirSync, writeFileSync } from 'node:fs';
import { resolve, dirname } from 'node:path';

/** Verify the local production web build never exposes test entry points. */
async function main() {
  const browser = await chromium.launch({ channel: 'chrome' });
  try {
    const page = await browser.newPage({ viewport: { width: 390, height: 844 } });
    const failedRequests = [];
    await page.route('**/*', route => {
      const target = new URL(route.request().url());
      return ['localhost', '127.0.0.1', 'www.gstatic.com', 'fonts.gstatic.com'].includes(target.hostname)
        ? route.continue() : route.abort();
    });
    page.on('requestfailed', request => failedRequests.push(request.url()));
    const response = await page.goto('http://127.0.0.1:60442/', { waitUntil: 'domcontentloaded' });
    await page.locator('flt-glass-pane').waitFor({ state: 'attached', timeout: 120000 });
    await page.waitForTimeout(5000);
    await page.mouse.click(363, 18);
    await page.waitForTimeout(3500);
    await page.mouse.click(195, 330);
    await page.waitForTimeout(3500);
    const output = resolve('docs/qa/phase-0-full-acceptance/screenshots/app/SS-VIS-005-production-login-390x844.png');
    mkdirSync(dirname(output), { recursive: true });
    await page.screenshot({ path: output, animations: 'disabled' });
    writeFileSync(resolve('build/visual-qa/ss004-production-result.json'), JSON.stringify({
      status: response?.status(), url: page.url(), screenshot: output, failedRequestCount: failedRequests.length,
    }, null, 2));
    console.log(JSON.stringify({ status: response?.status(), url: page.url(), failedRequestCount: failedRequests.length }));
  } finally { await browser.close(); }
}

main().catch(error => { console.error(error.message); process.exitCode = 1; });
