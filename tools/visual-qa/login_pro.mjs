import { chromium } from 'playwright';
import { readFileSync, mkdirSync, writeFileSync } from 'node:fs';
import { resolve, dirname } from 'node:path';

/** Exercise the local Pro sign-in form and capture the resulting screen. */
async function main() {
  const credentials = JSON.parse(readFileSync(resolve('build/visual-qa/local-users.json'), 'utf8'));
  const browser = await chromium.launch({ channel: 'chrome' });
  try {
    const page = await browser.newPage({ viewport: { width: 390, height: 844 } });
    await page.route('**/*', route => {
      const url = new URL(route.request().url());
      return ['localhost', '127.0.0.1', 'www.gstatic.com', 'fonts.gstatic.com'].includes(url.hostname) ? route.continue() : route.abort();
    });
    const auth = [];
    const attendanceResponses = [];
    page.on('response', response => { if (response.url().includes('/auth/v1/token')) auth.push(response.status()); });
    page.on('response', response => { if (response.url().includes('attendance')) attendanceResponses.push(response.status()); });
    await page.goto('http://127.0.0.1:60431/panel', { waitUntil: 'domcontentloaded' });
    await page.locator('flt-glass-pane').waitFor({ state: 'attached', timeout: 120000 });
    await page.waitForTimeout(2000);
    await page.mouse.click(170, 421);
    await page.keyboard.insertText(credentials.managerEmail);
    await page.mouse.click(170, 485);
    await page.keyboard.insertText(credentials.managerPassword);
    await page.mouse.click(180, 549);
    await page.waitForTimeout(10000);
    if (!auth.includes(200)) throw Error(`Local Pro UI login did not succeed: ${auth.join(',') || 'no auth response'}`);
    const output = resolve('docs/qa/phase-0-visual/screenshots/21-pro-dashboard/F118-pro-dashboard-manager-390x844.png');
    mkdirSync(dirname(output), { recursive: true });
    await page.screenshot({ path: output, animations: 'disabled' });
    const result = { authStatuses: auth, finalUrl: page.url(), screenshot: output };
    if (process.argv.includes('--attendance')) {
      await page.mouse.click(80, 568);
      await page.waitForTimeout(8000);
      const attendance = resolve('docs/qa/phase-0-visual/screenshots/24-pro-attendance/F124-pro-attendance-manager-390x844.png');
      mkdirSync(dirname(attendance), { recursive: true });
      await page.screenshot({ path: attendance, animations: 'disabled' });
      result.attendanceUrl = page.url();
      result.attendanceScreenshot = attendance;
      if (process.argv.includes('--mark-first-present')) {
        await page.mouse.click(70, 732);
        await page.waitForTimeout(1500);
        await page.screenshot({ path: resolve('build/visual-qa/attendance-first-marked.png') });
        await page.mouse.click(180, 532);
        await page.waitForTimeout(8000);
        const saved = resolve('docs/qa/phase-0-visual/screenshots/24-pro-attendance/F124-pro-attendance-saved-390x844.png');
        await page.screenshot({ path: saved, animations: 'disabled' });
        result.savedScreenshot = saved;
        result.attendanceResponses = attendanceResponses;
      }
    }
    writeFileSync(resolve('build/visual-qa/pro-login-result.json'), JSON.stringify(result, null, 2));
    console.log(JSON.stringify(result));
  } finally { await browser.close(); }
}
main().catch(error => { console.error(error.message); process.exitCode = 1; });
