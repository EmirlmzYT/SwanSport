import test from 'node:test';
import assert from 'node:assert/strict';
import { chromium } from 'playwright';
import { pathToFileURL } from 'node:url';
import { resolve } from 'node:path';
import { readFileSync } from 'node:fs';

test('offline gallery filters, opens images and compares a fix', async () => {
  const browser = await chromium.launch({ channel: 'chrome' });
  try {
    const page = await browser.newPage();
    await page.goto(pathToFileURL(resolve('../../docs/qa/phase-0-visual/gallery/index.html')).toString());
    const index = JSON.parse(readFileSync(resolve('../../docs/qa/phase-0-visual/SCREENSHOT_INDEX.json'), 'utf8'));
    assert.equal(await page.locator('.card').count(), index.screenshots.length);
    assert.equal(await page.locator('.compare-grid img').count(), 2);
    await page.locator('#search').fill('F124');
    assert.equal(await page.locator('.card').count(), 2);
    await page.locator('.card').first().click();
    assert.equal(await page.locator('#dialog').evaluate(node => node.open), true);
    await page.locator('#next').click();
    assert.equal(await page.locator('#viewer-image').evaluate(img => img.complete && img.naturalWidth > 0), true);
    await page.locator('#close').click();
    await page.locator('#search').fill('');
    await page.locator('#app').selectOption('Console');
    assert.equal(await page.locator('.card').count(), 2);
  } finally { await browser.close(); }
});
