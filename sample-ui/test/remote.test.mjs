import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { test } from 'node:test';

test('publishes independently loadable routes and widgets', async () => {
  const { name, exposes } = JSON.parse(await readFile('dist/sample/browser/remoteEntry.json', 'utf8'));
  assert.equal(name, 'sample');
  for (const key of ['./routes', './widgets']) {
    const entry = exposes.find(({ key: exposedKey }) => exposedKey === key);
    assert.ok(entry?.outFileName, `Missing ${key}`);
    await readFile(`dist/sample/browser/${entry.outFileName}`);
  }
});
