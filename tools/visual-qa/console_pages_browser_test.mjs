import test from 'node:test';
import assert from 'node:assert/strict';
import { createServer } from 'node:http';
import { readFile } from 'node:fs/promises';
import { existsSync } from 'node:fs';
import { resolve } from 'node:path';
import { chromium } from 'playwright';
import { onRequest } from '../../apps/swansport_app/functions/konsol/[[path]].js';

const root = resolve('build/phase-1/console-konsol');
const base = 'http://127.0.0.1:60446';

async function asset(url) {
  const target = url instanceof Request ? url.url : url;
  const name = new URL(target).pathname.replace(/^\/konsol\//, '') || 'index.html';
  if (name.includes('..')) return new Response('Not found', { status: 404 });
  try {
    const bytes = await readFile(resolve(root, name));
    const type = name.endsWith('.html') ? 'text/html; charset=utf-8'
      : name.endsWith('.js') ? 'text/javascript'
      : name.endsWith('.json') ? 'application/json'
      : name.endsWith('.wasm') ? 'application/wasm'
      : 'application/octet-stream';
    return new Response(bytes, { status: 200, headers: { 'content-type': type } });
  } catch (_) {
    return new Response('Not found', { status: 404 });
  }
}

async function startServer() {
  const server = createServer(async (req, res) => {
    const url = new URL(req.url, base);
    const response = url.pathname === '/konsol/'
      ? await asset(url)
      : await onRequest({
          request: new Request(url, { method: req.method }),
          env: { ASSETS: { fetch: asset } },
          next: () => asset(url),
        });
    res.writeHead(response.status, Object.fromEntries(response.headers));
    res.end(Buffer.from(await response.arrayBuffer()));
  });
  await new Promise(done => server.listen(60446, '127.0.0.1', done));
  return server;
}

test('Console deployed base path survives direct route, reload, navigation and invalid route', async () => {
  const server = await startServer();
  const browser = await chromium.launch({ channel: 'chrome' });
  try {
    const page = await browser.newPage({ viewport: { width: 1366, height: 768 } });
    await page.route('**/*', route => {
      const host = new URL(route.request().url()).hostname;
      return ['localhost', '127.0.0.1', 'www.gstatic.com', 'fonts.gstatic.com'].includes(host)
        ? route.continue() : route.abort();
    });
    const direct = await page.goto(`${base}/konsol/sporcular`, { waitUntil: 'domcontentloaded' });
    assert.equal(direct.status(), 200);
    await page.locator('flt-glass-pane').waitFor({ state: 'attached', timeout: 120000 });
    await page.waitForTimeout(2000);
    assert.ok(page.url().includes('/konsol/giris'));
    const refreshed = await page.reload({ waitUntil: 'domcontentloaded' });
    assert.equal(refreshed.status(), 200);
    await page.locator('flt-glass-pane').waitFor({ state: 'attached', timeout: 120000 });
    const invalid = await page.goto(`${base}/konsol/bilinmeyen`, { waitUntil: 'domcontentloaded' });
    assert.equal(invalid.status(), 200);
    await page.waitForTimeout(1500);
    assert.ok(page.url().includes('/konsol/giris'));
    await page.goBack({ waitUntil: 'domcontentloaded' });
    await page.goForward({ waitUntil: 'domcontentloaded' });
    assert.ok(page.url().includes('/konsol/giris'));

    const localUsers = resolve('build/phase-1/local-users.json');
    if (existsSync(localUsers)) {
      const user = JSON.parse(await readFile(localUsers, 'utf8'));
      const authStatuses = [];
      page.on('response', response => {
        if (response.url().includes('/auth/v1/token')) authStatuses.push(response.status());
      });
      await page.waitForTimeout(1800);
      await page.mouse.click(996, 321);
      await page.keyboard.insertText(user.managerEmail);
      await page.mouse.click(998, 377);
      await page.keyboard.insertText(user.managerPassword);
      await page.mouse.click(998, 441);
      await page.waitForTimeout(6000);
      assert.ok(authStatuses.includes(200), 'isolated manager login must return HTTP 200');
      const protectedPage = await page.goto(`${base}/konsol/sporcular`, { waitUntil: 'domcontentloaded' });
      assert.equal(protectedPage.status(), 200);
      await page.waitForTimeout(2500);
      assert.ok(page.url().endsWith('/konsol/sporcular'));
      const protectedReload = await page.reload({ waitUntil: 'domcontentloaded' });
      assert.equal(protectedReload.status(), 200);
      await page.waitForTimeout(2500);
      assert.ok(page.url().endsWith('/konsol/sporcular'));
    }
  } finally {
    await browser.close();
    await new Promise(done => server.close(done));
  }
});
