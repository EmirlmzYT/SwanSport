import { chromium } from 'playwright';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';

const user = JSON.parse(readFileSync(resolve('build/phase-1/local-users.json'), 'utf8'));
const invites = JSON.parse(readFileSync(resolve('build/phase-1/guardian-invites-ss005.json'), 'utf8'));
const limit = Number(process.env.SS005_INVITE_LIMIT || invites.length);

/** Redeems local synthetic guardian invitations through the real App form. */
async function main() {
  const browser = await chromium.launch({ channel: 'chrome' });
  const page = await browser.newPage({ viewport: { width: 390, height: 844 } });
  const auth = [];
  const redeemed = [];
  page.on('response', response => {
    if (response.url().includes('/auth/v1/token')) auth.push(response.status());
    if (response.url().endsWith('/rpc/redeem_invite_code')) redeemed.push(response.status());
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
    await page.waitForTimeout(4000);
    await page.goto(`${origin}/#/auth`, { waitUntil: 'domcontentloaded' });
    await page.waitForTimeout(3000);
    await page.mouse.click(170, 367);
    await page.keyboard.insertText(user.parentEmail);
    await page.mouse.click(170, 455);
    await page.keyboard.insertText(user.parentPassword);
    await page.mouse.click(185, 526);
    await page.waitForTimeout(7000);
    if (!auth.includes(200)) throw Error(`Guardian authentication failed: ${auth}`);
    for (const invite of invites.slice(0, limit)) {
      await page.goto(`${origin}/#/veli-bagla`, { waitUntil: 'domcontentloaded' });
      await page.waitForTimeout(2500);
      await page.mouse.click(190, 108);
      await page.keyboard.insertText(invite.code);
      const response = page.waitForResponse(r => r.url().endsWith('/rpc/redeem_invite_code'), { timeout: 20000 });
      await page.mouse.click(190, 210);
      const status = (await response).status();
      if (status < 200 || status >= 300) throw Error(`Redeem HTTP ${status} at item ${redeemed.length}`);
      await page.waitForTimeout(400);
    }
    await page.goto(`${origin}/#/veli-bagla`, { waitUntil: 'domcontentloaded' });
    await page.waitForTimeout(2000);
    await page.screenshot({ path: resolve('build/phase-1/ss005-guardian-bulk-after.png') });
    console.log(JSON.stringify({ guardianAuthenticated: true, accepted: redeemed.length,
      statuses: [...new Set(redeemed)], route: page.url() }));
  } finally {
    await browser.close();
  }
}

main().catch(error => { console.error(error.message); process.exitCode = 1; });
