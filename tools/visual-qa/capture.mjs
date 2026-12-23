import { chromium } from 'playwright';
import { mkdirSync, writeFileSync } from 'node:fs';
import { resolve, dirname, basename } from 'node:path';

/** Capture a rendered local Flutter screen and its browser errors. */
async function main() {
  const [urlText, outputText, widthText = '390', heightText = '844', waitText = '12000'] = process.argv.slice(2);
  if (!urlText || !outputText) throw new Error('usage: node capture.mjs <local-url> <output.png> [width] [height]');
  const url = new URL(urlText);
  if (!['127.0.0.1', 'localhost'].includes(url.hostname)) throw new Error('Only a local test app may be captured');
  const width = Number(widthText), height = Number(heightText);
  if (!Number.isInteger(width) || !Number.isInteger(height) || width < 300 || height < 500) throw new Error('Invalid viewport');
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  const page = await browser.newPage({ viewport: { width, height }, deviceScaleFactor: 1 });
  const errors = [];
  const requestsFailed = [];
  const blockedExternal = [];
  await page.route('**/*', route => {
    const target = new URL(route.request().url());
    if (['127.0.0.1', 'localhost', 'www.gstatic.com', 'fonts.gstatic.com'].includes(target.hostname) || ['data:', 'blob:'].includes(target.protocol)) return route.continue();
    blockedExternal.push(target.origin);
    return route.abort();
  });
  page.on('requestfailed', request => requestsFailed.push(`${request.method()} ${request.url()} ${request.failure()?.errorText}`));
  page.on('pageerror', error => errors.push(error.message));
  page.on('console', message => { if (message.type() === 'error') errors.push(message.text()); });
  const response = await page.goto(url.toString(), { waitUntil: 'domcontentloaded', timeout: 60000 });
  await page.locator('flt-glass-pane').waitFor({ state: 'attached', timeout: 120000 });
  await page.waitForTimeout(Number(waitText));
  const output = resolve(outputText);
  mkdirSync(dirname(output), { recursive: true });
  await page.screenshot({ path: output, fullPage: false, animations: 'disabled' });
  const bodyText = await page.locator('body').innerText();
  const elements = await page.locator('flt-glass-pane, flutter-view, canvas').count();
  const diagnostic = resolve('build/visual-qa/diagnostics', basename(output) + '.json');
  mkdirSync(dirname(diagnostic), { recursive: true });
  writeFileSync(diagnostic, JSON.stringify({ url: url.toString(), status: response?.status(), title: await page.title(), viewport: { width, height }, bodyText: bodyText.slice(0, 2000), flutterElements: elements, errors, requestsFailed, blockedExternal: [...new Set(blockedExternal)] }, null, 2));
  console.log(JSON.stringify({ output, status: response?.status(), errorCount: errors.length, failedRequests: requestsFailed.length, blockedExternal: blockedExternal.length, flutterElements: elements, bodyLength: bodyText.length }));
  await browser.close();
}

main().catch(error => { console.error(error.message); process.exitCode = 1; });
