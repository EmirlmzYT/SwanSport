import { chromium } from 'playwright';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';

const user = JSON.parse(readFileSync(resolve('build/phase-1/local-users.json'), 'utf8'));
const code = readFileSync(resolve('build/phase-1/guardian-invite-ss003.txt'), 'utf8').trim();
const evidence = resolve('docs/delivery/phase-1/screenshots');
const formOnly = process.argv.includes('--form-only');
const appOrigin = formOnly ? 'http://127.0.0.1:60446' : 'http://127.0.0.1:60430';

/** Redeems a synthetic guardian invitation through the App UI. */
async function main() {
  const browser = await chromium.launch({ channel: 'chrome' });
  const page = await browser.newPage({ viewport: { width: 390, height: 844 } });
  page.setDefaultTimeout(15000);
  const auth = [];
  const redeem = [];
  page.on('response', response => {
    if (response.url().includes('/auth/v1/token')) auth.push(response.status());
    if (response.url().includes('/rest/v1/rpc/redeem_invite_code')) redeem.push(response.status());
  });
  try {
    await page.route('**/*', route => {
      const host = new URL(route.request().url()).hostname;
      return ['localhost', '127.0.0.1', 'www.gstatic.com', 'fonts.gstatic.com'].includes(host)
        ? route.continue() : route.abort();
    });
    await page.goto(`${appOrigin}/`, { waitUntil: 'domcontentloaded' });
    await page.locator('flt-glass-pane').waitFor({ state: 'attached', timeout: 120000 });
    await page.waitForTimeout(5000);
    if (formOnly) {
      await page.mouse.click(362, 18);
      await page.waitForTimeout(1200);
      await page.screenshot({ path: resolve('build/phase-1/app-60446-after-skip.png') });
    }
    await page.mouse.click(195, 330);
    await page.waitForTimeout(3500);
    await page.mouse.click(170, formOnly ? 367 : 295);
    await page.keyboard.insertText(user.parentEmail);
    await page.mouse.click(170, formOnly ? 455 : 382);
    await page.keyboard.insertText(user.parentPassword);
    await page.mouse.click(185, formOnly ? 526 : 457);
    await page.waitForTimeout(9000);
    if (!auth.includes(200)) throw Error(`Parent login failed: ${auth}`);
    await page.goto(`${appOrigin}/#/veli-bagla`, { waitUntil: 'domcontentloaded' });
    await page.waitForTimeout(12000);
    await page.screenshot({ path: resolve(evidence, 'app-guardian-redeem-form-390x844.png') });
    if (formOnly) {
      console.log(JSON.stringify({ parentLogin: true, formRoute: page.url() }));
      return;
    }
    await page.mouse.click(190, 108);
    await page.keyboard.insertText(code);
    await page.mouse.click(190, 210);
    await page.waitForTimeout(2500);
    if (!redeem.includes(204) && !redeem.includes(200)) {
      throw Error(`Guardian redemption failed: ${redeem}`);
    }
    await page.goto(`${appOrigin}/#/akis`, { waitUntil: 'domcontentloaded' });
    await page.waitForTimeout(5000);
    await page.screenshot({ path: resolve(evidence, 'app-guardian-after-link-390x844.png') });
    console.log(JSON.stringify({ parentLogin: true, redeemStatuses: redeem }));
  } finally {
    await browser.close();
  }
}

main().catch(error => { console.error(error.message); process.exitCode = 1; });
