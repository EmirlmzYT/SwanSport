import { chromium } from 'playwright';

/** Inspect accessibility nodes in a local running app without touching data. */
async function main() {
  const target = new URL(process.argv[2]);
  if (!['localhost', '127.0.0.1'].includes(target.hostname)) throw Error('local URL required');
  const browser = await chromium.launch({ channel: 'chrome' });
  try {
    const page = await browser.newPage({ viewport: { width: 390, height: 844 } });
    await page.route('**/*', route => {
      const url = new URL(route.request().url());
      return ['localhost', '127.0.0.1', 'www.gstatic.com', 'fonts.gstatic.com'].includes(url.hostname) ? route.continue() : route.abort();
    });
    await page.goto(target.toString(), { waitUntil: 'domcontentloaded' });
    await page.waitForTimeout(15000);
    const placeholder = page.locator('flt-semantics-placeholder');
    if (await placeholder.count()) await placeholder.click();
    await page.waitForTimeout(1000);
    const tabs = [];
    for (let i = 0; i < 4; i++) {
      await page.keyboard.press('Tab');
      tabs.push(await page.evaluate(() => ({ tag: document.activeElement?.tagName, label: document.activeElement?.getAttribute('aria-label'), inputCount: document.querySelectorAll('input').length })));
    }
    console.log(JSON.stringify({ placeholders: await placeholder.count(), roles: await page.locator('[role]').evaluateAll(nodes => nodes.slice(0, 30).map(n => ({ role: n.getAttribute('role'), label: n.getAttribute('aria-label'), text: n.textContent?.slice(0, 80) }))), tabs }));
  } finally { await browser.close(); }
}
main().catch(error => { console.error(error.message); process.exitCode = 1; });
