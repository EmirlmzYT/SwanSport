import test from 'node:test';
import assert from 'node:assert/strict';
import { chromium } from 'playwright';
import { pathToFileURL } from 'node:url';
import { resolve } from 'node:path';
import { readFileSync } from 'node:fs';

test('SS-P0-004 offline gallery shows indexed images and four comparisons', async () => {
  const root = resolve('docs/qa/phase-0-full-acceptance');
  const rows = JSON.parse(readFileSync(resolve(root, 'SCREENSHOT_INDEX.json'), 'utf8')).screenshots;
  const browser = await chromium.launch({ channel: 'chrome' });
  try {
    const page = await browser.newPage();
    await page.goto(pathToFileURL(resolve(root, 'gallery/index.html')).toString());
    assert.equal(await page.locator('.card').count(), rows.length);
    assert.equal(await page.locator('.compare-grid').count(), 4);
    assert.equal(await page.locator('.compare-grid img').count(), 8);
    await page.locator('#search').fill('F124');
    assert.equal(await page.locator('.card').count(), 3);
    await page.locator('.card').first().click();
    assert.equal(await page.locator('#viewer-image').evaluate(img => img.complete && img.naturalWidth > 0), true);
  } finally { await browser.close(); }
});
