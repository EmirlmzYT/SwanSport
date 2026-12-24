import { chromium } from 'playwright';
import { readFileSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';

const user = JSON.parse(readFileSync(resolve('build/phase-1/local-users.json'), 'utf8'));
const evidence = resolve('docs/delivery/phase-1/screenshots');
const enroll = process.argv.includes('--enroll');
const invite = process.argv.includes('--invite');
const assign = process.argv.includes('--assign');
const second = process.argv.includes('--second');
const academyOwner = process.argv.includes('--academy-owner');

/** Opens an imported athlete's team tab in the real Console build. */
async function main() {
  const browser = await chromium.launch({ channel: 'chrome' });
  const page = await browser.newPage({ viewport: { width: 1366, height: 768 } });
  page.setDefaultTimeout(15000);
  const statuses = [];
  const teamFailures = [];
  const registrationStatuses = [];
  const inviteStatuses = [];
  const teamWriteStatuses = [];
  page.on('response', r => {
    if (r.url().includes('/auth/v1/token')) statuses.push(r.status());
    if (r.url().includes('/rest/v1/team_memberships') && r.status() >= 400) {
      r.json().then(body => teamFailures.push({ status: r.status(), code: body.code, message: body.message }));
    }
    if (r.url().includes('/rest/v1/team_memberships') &&
        r.request().method() !== 'GET') teamWriteStatuses.push(r.status());
    if (r.url().includes('/rest/v1/club_training_registrations') &&
        r.request().method() !== 'GET') registrationStatuses.push(r.status());
    if (r.url().includes('/rest/v1/rpc/create_guardian_invite')) {
      inviteStatuses.push(r.status());
      if (r.ok()) r.json().then(code => writeFileSync(resolve('build/phase-1/guardian-invite-ss003.txt'), code));
    }
  });
  try {
    await page.route('**/*', route => {
      const host = new URL(route.request().url()).hostname;
      return ['localhost', '127.0.0.1', 'www.gstatic.com', 'fonts.gstatic.com'].includes(host)
        ? route.continue() : route.abort();
    });
    await page.goto('http://127.0.0.1:60444/', { waitUntil: 'domcontentloaded' });
    await page.locator('flt-glass-pane').waitFor({ state: 'attached', timeout: 120000 });
    await page.waitForTimeout(3000);
    await page.mouse.click(996, 321);
    await page.keyboard.insertText(academyOwner ? user.parentEmail : user.managerEmail);
    await page.mouse.click(998, 377);
    await page.keyboard.insertText(academyOwner ? user.parentPassword : user.managerPassword);
    await page.mouse.click(998, 441);
    await page.waitForTimeout(7000);
    if (!statuses.includes(200)) throw Error('Synthetic manager login failed');
    await page.mouse.click(75, 560);
    await page.waitForTimeout(3000);
    if (!page.url().endsWith('/sporcular')) throw Error('Roster did not open');
    await page.screenshot({ path: resolve(academyOwner ? 'build/phase-1/ss003-team-roster.png' : 'docs/delivery/phase-1/screenshots/console-team-roster-1366x768.png') });
    await page.mouse.click(330, 285);
    await page.waitForTimeout(1500);
    await page.screenshot({ path: resolve(academyOwner ? 'build/phase-1/ss003-team-detail.png' : 'docs/delivery/phase-1/screenshots/console-team-detail-1366x768.png') });
    await page.mouse.click(1039, 344);
    await page.waitForTimeout(1600);
    await page.screenshot({ path: resolve(academyOwner ? 'build/phase-1/ss003-team-tab.png' : 'docs/delivery/phase-1/screenshots/console-ss003-team-before-1366x768.png') });
    if (process.argv.includes('--inspect')) return;
    if (second) {
      await page.mouse.click(1272, 480);
      await page.waitForTimeout(550);
      await page.mouse.click(837, 471);
      await page.waitForTimeout(1300);
      if (!registrationStatuses.some(status => status >= 200 && status < 300)) {
        throw Error(`Second sport registration failed: ${registrationStatuses}`);
      }
      await page.mouse.click(1272, 480);
      await page.waitForTimeout(1300);
      if (!teamWriteStatuses.some(status => status >= 200 && status < 300)) {
        throw Error(`Second team assignment failed: ${JSON.stringify({ teamWriteStatuses, teamFailures })}`);
      }
      await page.screenshot({ path: resolve(evidence, academyOwner ? 'console-ss003-athlete-two-teams-1366x768.png' : 'console-academy-two-teams-1366x768.png') });
      console.log(JSON.stringify({ login: true, secondSport: registrationStatuses, secondTeam: teamWriteStatuses }));
      return;
    }
    if (assign) {
      await page.mouse.click(1272, 415);
      await page.waitForTimeout(1400);
      await page.screenshot({ path: resolve(evidence, academyOwner ? 'console-ss003-team-assigned-1366x768.png' : 'console-academy-team-assigned-1366x768.png') });
      if (!teamWriteStatuses.some(status => status >= 200 && status < 300)) {
        throw Error(`Team assignment failed: ${JSON.stringify({ teamWriteStatuses, teamFailures })}`);
      }
      await page.mouse.click(1331, 36);
      await page.waitForTimeout(450);
      await page.mouse.click(330, 285);
      await page.waitForTimeout(700);
      await page.mouse.click(1039, 344);
      await page.waitForTimeout(1000);
      await page.screenshot({ path: resolve(evidence, academyOwner ? 'console-ss003-team-reopen-1366x768.png' : 'console-academy-team-reopen-1366x768.png') });
      console.log(JSON.stringify({ login: true, teamWriteStatuses, reopened: true }));
      return;
    }
    if (invite) {
      await page.mouse.click(1272, 415);
      await page.waitForTimeout(1500);
      if (!inviteStatuses.includes(200)) throw Error(`Guardian invite failed: ${inviteStatuses}`);
      console.log(JSON.stringify({ login: true, guardianInviteStatus: inviteStatuses }));
      return;
    }
    await page.mouse.click(1272, 415);
    await page.waitForTimeout(1100);
    if (enroll) {
      await page.screenshot({ path: resolve(evidence, academyOwner ? 'console-ss003-registration-dialog-1366x768.png' : 'console-club-registration-dialog-1366x768.png') });
      await page.mouse.click(837, 471);
      await page.waitForTimeout(1800);
      await page.screenshot({ path: resolve(evidence, academyOwner ? 'console-ss003-registration-saved-1366x768.png' : 'console-club-registration-saved-1366x768.png') });
      if (!registrationStatuses.some(status => status >= 200 && status < 300)) {
        throw Error(`Club training registration failed: ${registrationStatuses}`);
      }
      console.log(JSON.stringify({ login: true, route: page.url(), registrationStatuses }));
      return;
    }
    await page.screenshot({ path: resolve(evidence, 'console-team-license-blocked-1366x768.png') });
    if (!teamFailures.some(f => f.code === 'P0001' && f.message.includes('branş lisans kaydı gerekli'))) {
      throw Error('Expected license gate was not observed');
    }
    console.log(JSON.stringify({ login: true, route: page.url(), teamFailures }));
  } finally {
    await browser.close();
  }
}

main().catch(error => { console.error(error.message); process.exitCode = 1; });
