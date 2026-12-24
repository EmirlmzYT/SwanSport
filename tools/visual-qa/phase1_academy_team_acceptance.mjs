import { chromium } from 'playwright';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';

const user = JSON.parse(readFileSync(resolve('build/phase-1/local-users.json'), 'utf8'));

/** Inspects the owner's real App team setup route after authentication. */
async function main() {
  const browser = await chromium.launch({ channel: 'chrome' });
  const page = await browser.newPage({ viewport: { width: 390, height: 844 } });
  const auth = [];
  const sportWrites = [];
  const teamWrites = [];
  page.on('response', response => {
    if (response.url().includes('/auth/v1/token')) auth.push(response.status());
    if (response.url().includes('/rest/v1/rpc/set_club_training_sports')) sportWrites.push(response.status());
    if (response.url().includes('/rest/v1/teams') && response.request().method() === 'POST') teamWrites.push(response.status());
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
    await page.waitForTimeout(5000);
    await page.goto(`${origin}/#/auth`, { waitUntil: 'domcontentloaded' });
    await page.waitForTimeout(3500);
    await page.mouse.click(170, 367);
    await page.keyboard.insertText(user.parentEmail);
    await page.mouse.click(170, 455);
    await page.keyboard.insertText(user.parentPassword);
    await page.mouse.click(185, 526);
    await page.waitForTimeout(9000);
    if (!auth.includes(200)) throw Error('Owner login failed');
    const resumeSetup = process.argv.includes('--resume-setup');
    const target = resumeSetup || process.argv.includes('--settings') ? 'settings' : 'teams';
    await page.goto(`${origin}/#/${target}`, { waitUntil: 'domcontentloaded' });
    await page.waitForTimeout(9000);
    await page.screenshot({ path: resolve(`build/phase-1/academy-${target}-route.png`) });
    if (process.argv.includes('--setup-event-inspect')) {
      const writes = [];
      page.on('response', response => {
        if (response.url().endsWith('/rest/v1/events') && response.request().method() === 'POST') {
          writes.push(response.status());
        }
      });
      await page.mouse.click(175, 228);
      await page.waitForTimeout(1200);
      await page.mouse.click(136, 620);
      await page.waitForTimeout(850);
      await page.mouse.click(190, 200);
      await page.waitForTimeout(2500);
      await page.screenshot({ path: resolve('build/phase-1/ss005-setup-calendar.png') });
      if (process.argv.includes('--setup-event-create')) {
        await page.mouse.click(175, 727);
        await page.waitForTimeout(700);
        await page.mouse.click(180, 488);
        await page.keyboard.insertText('SS005 ilk antrenman kabulü');
        await page.screenshot({ path: resolve('build/phase-1/ss005-event-form.png') });
        if (process.argv.includes('--event-inspect-only')) return;
        await page.mouse.click(250, 801);
        await page.waitForTimeout(2200);
        if (writes.length === 0) await page.mouse.click(260, 801);
        await page.waitForTimeout(2200);
        if (!writes.some(status => status >= 200 && status < 300)) {
          throw Error(`Setup event creation failed: ${writes}`);
        }
        await page.screenshot({ path: resolve('build/phase-1/ss005-setup-calendar-saved.png') });
      }
      console.log(JSON.stringify({ route: page.url(), eventWrites: writes }));
      return;
    }
    if (process.argv.includes('--setup-fee-inspect')) {
      const writes = [];
      page.on('response', response => {
        if (response.url().endsWith('/rpc/open_club_season')) writes.push(response.status());
      });
      await page.mouse.click(175, 228);
      await page.waitForTimeout(1200);
      await page.mouse.click(136, 667);
      await page.waitForTimeout(900);
      await page.mouse.click(190, 200);
      await page.waitForTimeout(2500);
      await page.screenshot({ path: resolve('build/phase-1/ss005-setup-fee-screen.png') });
      if (process.argv.includes('--setup-fee-create')) {
        await page.mouse.click(311, 83);
        await page.waitForTimeout(1200);
        await page.mouse.move(190, 690);
        await page.mouse.wheel(0, 620);
        await page.waitForTimeout(700);
        await page.screenshot({ path: resolve('build/phase-1/ss005-fee-plans.png') });
        await page.mouse.click(328, 187);
        await page.waitForTimeout(1000);
        await page.screenshot({ path: resolve('build/phase-1/ss005-fee-create-form.png') });
        if (process.argv.includes('--setup-fee-save')) {
          await page.mouse.click(160, 532);
          await page.keyboard.press('Control+A');
          await page.keyboard.insertText('SS005 deneme planı · pasif');
          await page.mouse.click(150, 614);
          await page.keyboard.press('Control+A');
          await page.keyboard.insertText('1');
          const plans = [];
          page.on('response', response => {
            if (response.url().endsWith('/rest/v1/fee_plans') && response.request().method() === 'POST') {
              plans.push(response.status());
            }
          });
          await page.mouse.click(190, 765);
          await page.waitForTimeout(1800);
          await page.screenshot({ path: resolve('build/phase-1/ss005-fee-plan-saved.png') });
          console.log(JSON.stringify({ planWrites: plans }));
        }
      }
      console.log(JSON.stringify({ route: page.url(), writes }));
      return;
    }
    if (process.argv.includes('--setup-navigation')) {
      const failures = [];
      const consoleErrors = [];
      page.on('console', message => {
        if (message.type() === 'error') consoleErrors.push(message.text().slice(0, 180));
      });
      page.on('pageerror', error => consoleErrors.push(error.message.slice(0, 180)));
      page.on('response', response => {
        if (response.status() >= 400) failures.push({ path: new URL(response.url()).pathname,
          status: response.status() });
      });
      const opened = page.waitForResponse(r => r.url().endsWith('/rpc/club_setup_snapshot'));
      await page.mouse.click(175, 228);
      const initial = await (await opened).json();
      await page.waitForTimeout(700);
      let step = initial.step;
      while (step < 8) {
        const saved = page.waitForResponse(r => r.url().endsWith('/rpc/save_club_setup_step'));
        await page.mouse.click(320, 764);
        const response = await saved;
        if (!response.ok()) throw Error(`Setup step ${step} HTTP ${response.status()}`);
        step++;
        await page.waitForTimeout(500);
      }
      await page.screenshot({ path: resolve('build/phase-1/ss005-setup-summary-navigation.png') });
      await page.mouse.click(185, 200);
      await page.waitForTimeout(3000);
      if (!page.url().endsWith('/kulup-yonetim')) throw Error(`Management route: ${page.url()}`);
      await page.screenshot({ path: resolve('build/phase-1/ss005-management-from-setup.png') });
      console.log(JSON.stringify({ reachedManagement: true, stepNavigation: step, failures, consoleErrors }));
      return;
    }
    if (process.argv.includes('--club-logo-inspect')) {
      await page.mouse.click(175, 228);
      await page.waitForTimeout(1800);
      await page.mouse.click(145, 305);
      await page.waitForTimeout(900);
      await page.mouse.click(190, 200);
      await page.waitForTimeout(1100);
      await page.mouse.click(48, 315);
      await page.waitForTimeout(600);
      await page.screenshot({ path: resolve('build/phase-1/ss005-logo-picker.png') });
      if (process.argv.includes('--club-logo-save')) {
        const picker = page.waitForEvent('filechooser');
        await page.mouse.click(125, 790);
        const chooser = await picker;
        await chooser.setFiles(resolve('apps/swansport_app/web/icons/Icon-192.png'));
        await page.waitForTimeout(900);
        await page.screenshot({ path: resolve('build/phase-1/ss005-logo-selected.png') });
        await page.mouse.click(322, 28);
        await page.waitForTimeout(900);
        await page.screenshot({ path: resolve('build/phase-1/ss005-logo-preview.png') });
        const media = page.waitForResponse(r => r.url().endsWith('/rpc/set_club_media'), { timeout: 25000 });
        await page.mouse.click(336, 116);
        const result = await media;
        if (!result.ok()) throw Error(`Club logo media HTTP ${result.status()}`);
        await page.waitForTimeout(1200);
        await page.screenshot({ path: resolve('build/phase-1/ss005-logo-saved.png') });
        console.log(JSON.stringify({ mediaWrite: result.status() }));
      }
      return;
    }
    if (process.argv.includes('--club-details-inspect')) {
      await page.mouse.click(175, 228);
      await page.waitForTimeout(2000);
      await page.mouse.click(150, 246);
      await page.waitForTimeout(1200);
      await page.mouse.click(190, 200);
      await page.waitForTimeout(1600);
      await page.screenshot({ path: resolve('build/phase-1/ss005-club-details-editor.png') });
      if (process.argv.includes('--club-details-scroll')) {
        await page.mouse.move(190, 680);
        await page.mouse.wheel(0, 520);
        await page.waitForTimeout(700);
        await page.screenshot({ path: resolve('build/phase-1/ss005-club-details-location.png') });
        if (process.argv.includes('--club-details-city')) {
          await page.mouse.click(165, 344);
          await page.waitForTimeout(650);
          await page.screenshot({ path: resolve('build/phase-1/ss005-club-city-picker.png') });
          if (process.argv.includes('--club-details-save')) {
            await page.mouse.click(67, 355);
            await page.waitForTimeout(450);
            for (const [y, value] of [[165, 'SS003 sentetik akademi kabul kulübü'],
              [389, 'Kadıköy'], [449, '05000000000'], [498, 'ss003@example.test']]) {
              await page.mouse.click(130, y);
              await page.keyboard.insertText(value);
            }
            await page.screenshot({ path: resolve('build/phase-1/ss005-club-details-filled.png') });
            await page.mouse.move(180, 330);
            await page.mouse.wheel(0, -700);
            await page.waitForTimeout(500);
            const saved = page.waitForResponse(r => r.url().includes('/rest/v1/clubs') &&
              r.request().method() === 'PATCH');
            await page.mouse.click(336, 116);
            const response = await saved;
            if (!response.ok()) throw Error(`Club details HTTP ${response.status()}`);
            await page.waitForTimeout(1500);
            await page.screenshot({ path: resolve('build/phase-1/ss005-club-details-saved.png') });
            console.log(JSON.stringify({ detailsWrite: response.status() }));
          }
        }
      }
      return;
    }
    if (process.argv.includes('--reopen-rosters')) {
      const rosterResponses = [];
      page.on('response', response => {
        if (response.url().includes('/rest/v1/team_memberships')) rosterResponses.push(response.status());
      });
      await page.mouse.click(91, 270);
      await page.waitForTimeout(4500);
      await page.screenshot({ path: resolve('build/phase-1/ss005-football-reopened.png') });
      await page.mouse.click(25, 28);
      await page.waitForTimeout(1500);
      await page.mouse.click(91, 408);
      await page.waitForTimeout(4500);
      await page.screenshot({ path: resolve('build/phase-1/ss005-basketball-reopened.png') });
      console.log(JSON.stringify({ auth, rosterResponses, route: page.url() }));
      return;
    }
    if (resumeSetup) {
      const openSetup = async () => {
        const response = page.waitForResponse(r => r.url().endsWith('/rpc/club_setup_snapshot'));
        await page.mouse.click(175, 228);
        const snapshot = await response;
        if (!snapshot.ok()) throw Error(`Setup snapshot HTTP ${snapshot.status()}`);
        return snapshot.json();
      };
      const before = await openSetup();
      await page.screenshot({ path: resolve('build/phase-1/setup-before.png') });
      if (process.argv.includes('--setup-inspect')) return;
      const saved = page.waitForResponse(r => r.url().endsWith('/rpc/save_club_setup_step'));
      await page.mouse.click(320, 764);
      const result = await saved;
      if (!result.ok()) throw Error(`Save HTTP ${result.status()}`);
      await page.reload({ waitUntil: 'domcontentloaded' });
      await page.waitForTimeout(7000);
      const after = await openSetup();
      const expected = result.request().postDataJSON().p_step;
      if (after.step !== expected || after.step === before.step || after.name !== before.name) {
        throw Error('Changed setup step did not persist');
      }
      await page.screenshot({ path: resolve('build/phase-1/setup-reopened.png') });
      console.log(JSON.stringify({ initialStep: before.step, persistedStep: after.step }));
      return;
    }
    if (process.argv.includes('--verify-teams')) {
      await page.screenshot({ path: resolve('docs/delivery/phase-1/screenshots/app-academy-two-teams-relogin-390x844.png') });
    }
    if (process.argv.includes('--sports-inspect')) {
      await page.mouse.click(190, 297);
      await page.waitForTimeout(1200);
      await page.screenshot({ path: resolve('build/phase-1/academy-sports-sheet.png') });
    }
    if (process.argv.includes('--save-sports')) {
      await page.mouse.click(190, 297);
      await page.waitForTimeout(900);
      await page.mouse.click(330, 369);
      await page.mouse.click(160, 174);
      await page.keyboard.insertText('Futbol');
      await page.waitForTimeout(600);
      await page.screenshot({ path: resolve('build/phase-1/academy-futbol-filter.png') });
      if (process.argv.includes('--filter-inspect')) return;
      await page.mouse.click(330, 225);
      await page.screenshot({ path: resolve('docs/delivery/phase-1/screenshots/app-academy-sports-390x844.png') });
      await page.mouse.click(195, 811);
      await page.waitForTimeout(1800);
      if (!sportWrites.some(status => status >= 200 && status < 300)) {
        throw Error(`Club sports save failed: ${sportWrites}`);
      }
    }
    if (process.argv.includes('--team-form')) {
      await page.mouse.click(365, 28);
      await page.waitForTimeout(1100);
      await page.screenshot({ path: resolve('build/phase-1/academy-team-form.png') });
      if (process.argv.includes('--team-menu')) {
        await page.mouse.click(200, 529);
        await page.waitForTimeout(500);
        await page.screenshot({ path: resolve('build/phase-1/academy-team-menu.png') });
      }
    }
    if (process.argv.includes('--create-teams')) {
      for (const [name, optionY] of [['SS003 U15 Futbol', 577], ['SS003 U15 Basketbol', 529]]) {
        await page.mouse.click(365, 28);
        await page.waitForTimeout(650);
        await page.mouse.click(130, 445);
        await page.keyboard.insertText(name);
        await page.mouse.click(190, 530);
        await page.waitForTimeout(350);
        await page.mouse.click(140, optionY);
        await page.mouse.click(140, 615);
        await page.keyboard.insertText('U15');
        await page.screenshot({ path: resolve(`docs/delivery/phase-1/screenshots/app-academy-team-${teamWrites.length + 1}-form-390x844.png`) });
        await page.mouse.click(195, 760);
        await page.waitForTimeout(1500);
      }
      await page.screenshot({ path: resolve('docs/delivery/phase-1/screenshots/app-academy-two-teams-390x844.png') });
    }
    console.log(JSON.stringify({ auth, route: page.url(), sportWrites, teamWrites }));
  } finally {
    await browser.close();
  }
}

main().catch(error => { console.error(error.message); process.exitCode = 1; });
