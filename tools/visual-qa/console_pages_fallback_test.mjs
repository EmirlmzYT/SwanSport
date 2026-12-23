import test from 'node:test';
import assert from 'node:assert/strict';
import { onRequest } from '../../apps/swansport_app/functions/konsol/[[path]].js';

function context(path, { method = 'GET', shellStatus = 200 } = {}) {
  const requests = [];
  const marker = new Response('next', { status: 299 });
  return {
    requests,
    marker,
    request: new Request(`https://example.test${path}`, { method }),
    env: {
      ASSETS: {
        fetch: async (request) => {
          requests.push(request.url);
          return new Response('CONSOLE_SHELL', { status: shellStatus });
        },
      },
    },
    next: async () => marker,
  };
}

test('Cloudflare Console deep links and refresh receive its shell', async () => {
  for (const path of ['/konsol/sporcular', '/konsol/sporcular/athlete-id', '/konsol/bilinmeyen']) {
    const input = context(path);
    const first = await onRequest(input);
    const refreshed = await onRequest(input);
    assert.equal(first.status, 200);
    assert.equal(refreshed.status, 200);
    assert.equal(await first.text(), 'CONSOLE_SHELL');
    assert.deepEqual(input.requests, [
      'https://example.test/konsol/index.html',
      'https://example.test/konsol/index.html',
    ]);
  }
});

test('asset requests and non-navigation methods use normal routing', async () => {
  for (const input of [
    context('/konsol/main.dart.js'),
    context('/konsol/sporcular', { method: 'POST' }),
  ]) {
    assert.equal(await onRequest(input), input.marker);
    assert.deepEqual(input.requests, []);
  }
});

test('missing Console shell retains error status', async () => {
  const input = context('/konsol/sporcular', { shellStatus: 404 });
  const response = await onRequest(input);
  assert.equal(response.status, 404);
});
