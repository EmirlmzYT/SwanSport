import { chromium } from 'playwright';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';

const user = JSON.parse(readFileSync(resolve('build/phase-1/local-users.json'), 'utf8'));
const evidence = resolve('docs/delivery/phase-1/screenshots');
const academyOwner = process.argv.includes('--academy-owner');
const imageName = (suffix) => academyOwner ? `console-ss003-bulk-${suffix}-1366x768.png` : `console-bulk-${suffix}-1366x768.png`;

/** Exercises selected-athlete team assignment in the built Console UI. */
async function main() {
  const browser = await chromium.launch({ channel: 'chrome' });
  const page = await browser.newPage({ viewport: { width: 1366, height: 768 } });
  page.setDefaultTimeout(15000);
  const auth = [];
  const assignments = [];
  const invites = [];
  const inviteTest = process.argv.includes('--invite-test');
  page.on('response', response => {
    if (response.url().includes('/auth/v1/token')) auth.push(response.status());
    if (response.url().endsWith('/rpc/create_guardian_invite')) invites.push(response.status());
    if (response.url().includes('/rest/v1/team_memberships') &&
        response.request().method() === 'POST') assignments.push(response.status());
  });
  try {
    await page.route('**/*', route => {
      const host = new URL(route.request().url()).hostname;
      return ['localhost', '127.0.0.1', 'www.gstatic.com', 'fonts.gstatic.com'].includes(host)
        ? route.continue() : route.abort();
    });
    await page.goto('http://127.0.0.1:60444/', { waitUntil: 'domcontentloaded' });
    await page.locator('flt-glass-pane').waitFor({ state: 'attached', timeout: 120000 });
    await page.waitForTimeout(3500);
    await page.mouse.click(996, 321);
    await page.keyboard.insertText(academyOwner ? user.parentEmail : user.managerEmail);
    await page.mouse.click(998, 377);
    await page.keyboard.insertText(academyOwner ? user.parentPassword : user.managerPassword);
    await page.mouse.click(998, 441);
    await page.waitForTimeout(7000);
    if (!auth.includes(200)) throw Error(`Manager login failed: ${auth}`);
    await page.mouse.click(75, 560);
    await page.waitForTimeout(3500);
    if (!page.url().endsWith('/sporcular')) throw Error(`Roster did not open: ${page.url()}`);
    await page.screenshot({ path: resolve('build/phase-1/bulk-roster-before.png') });
    if (process.argv.includes('--inspect')) return;
    if (process.argv.includes('--select-aras')) {
      await page.mouse.click(282, 280);
    } else if (process.argv.includes('--select-last-ten')) {
      await page.mouse.click(1180, 101);
      await page.waitForTimeout(400);
      for (let index = 0; index < 10; index++) {
        await page.mouse.click(282, 240 + index * 43);
      }
    } else if (process.argv.includes('--select-first-ten')) {
      await page.mouse.click(282, 194);
      await page.waitForTimeout(900);
      await page.screenshot({ path: resolve('build/phase-1/ss005-first-selected.png') });
      if (process.argv.includes('--first-only')) return;
      for (let index = 1; index < 10; index++) {
        await page.mouse.click(282, 240 + index * 43);
      }
    } else {
      await page.mouse.click(1180, 101);
    }
    await page.waitForTimeout(900);
    if (process.argv.includes('--select-first-ten') || process.argv.includes('--select-last-ten')) {
      await page.screenshot({ path: resolve('build/phase-1/ss005-first-ten-selected.png') });
      if (process.argv.includes('--selection-only')) return;
    }
    if (process.argv.includes('--team-add') || process.argv.includes('--team-remove')) {
      const writes = [];
      page.on('response', response => {
        if (response.url().endsWith('/rpc/manage_training_team')) writes.push(response.status());
      });
      await page.mouse.click(420, 155);
      await page.waitForTimeout(700);
      await page.mouse.click(680, 182);
      await page.waitForTimeout(400);
      await page.mouse.click(470, process.argv.includes('--team-remove') ? 470 : 423);
      await page.waitForTimeout(500);
      await page.mouse.click(680, 223);
      await page.waitForTimeout(300);
      await page.mouse.click(470, process.argv.includes('--basketball') ? 270 : 222);
      await page.mouse.click(942, 654);
      await page.waitForTimeout(25000);
      await page.screenshot({ path: resolve('build/phase-1/ss005-team-add-results.png') });
      console.log(JSON.stringify({ selected: process.argv.includes('--select-last-ten') ? 'last-ten' : 'first-ten',
        writes: writes.length, statuses: [...new Set(writes)] }));
      return;
    }
    if (process.argv.includes('--label-check')) {
      await page.mouse.click(420, 155);
      await page.waitForTimeout(1800);
      await page.screenshot({ path: resolve('build/phase-1/ss005-bulk-athlete-labels.png') });
      console.log(JSON.stringify({ auth, route: page.url(), dialog: 'bulk athlete labels' }));
      return;
    }
    if (process.argv.includes('--registration-inspect')) {
      await page.mouse.click(420, 155);
      await page.waitForTimeout(900);
      await page.mouse.click(680, 182);
      await page.waitForTimeout(700);
      await page.screenshot({ path: resolve('build/phase-1/ss005-registration-menu.png') });
      if (process.argv.includes('--registration-target')) {
        await page.mouse.click(470, 326);
        await page.waitForTimeout(600);
        await page.mouse.click(670, 230);
        await page.waitForTimeout(500);
        await page.screenshot({ path: resolve('build/phase-1/ss005-registration-target.png') });
        if (process.argv.includes('--registration-run')) {
          await page.mouse.click(470, process.argv.includes('--basketball') ? 270 : 222);
          const registrations = [];
          page.on('response', response => {
            if (response.url().includes('/rest/v1/club_training_registrations') &&
                response.request().method() === 'POST') registrations.push(response.status());
          });
          await page.mouse.click(942, 654);
          await page.waitForTimeout(25000);
          await page.screenshot({ path: resolve('build/phase-1/ss005-registration-results.png') });
          console.log(JSON.stringify({ registrations: registrations.length,
            statuses: [...new Set(registrations)] }));
        }
      }
      return;
    }
    if (inviteTest) {
      await page.mouse.click(420, 155);
      await page.waitForTimeout(1000);
      await page.mouse.click(945, 654);
      await page.waitForTimeout(17000);
      if (invites.length === 0 || invites.some(status => status >= 300)) {
        throw Error(`Guardian invite responses: ${invites}`);
      }
      await page.screenshot({ path: resolve('build/phase-1/ss005-bulk-invites.png') });
      console.log(JSON.stringify({ successfulInvites: invites.length }));
      return;
    }
    await page.screenshot({ path: resolve(evidence, imageName('selected')) });
    await page.mouse.click(565, 155);
    await page.waitForTimeout(1200);
    await page.screenshot({ path: resolve(evidence, imageName('team-dialog')) });
    if (process.argv.includes('--dialog-only')) return;
    await page.mouse.click(680, 230);
    await page.waitForTimeout(500);
    await page.screenshot({ path: resolve('build/phase-1/bulk-team-menu.png') });
    if (process.argv.includes('--team-inspect')) return;
    await page.mouse.click(553, 230);
    await page.mouse.click(885, 620);
    await page.waitForTimeout(16000);
    await page.screenshot({ path: resolve(evidence, imageName('team-results')) });
    console.log(JSON.stringify({ auth, route: page.url(), assignments }));
  } finally {
    await browser.close();
  }
}

main().catch(error => { console.error(error.message); process.exitCode = 1; });
