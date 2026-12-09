import assert from 'node:assert/strict';
import test from 'node:test';
import { ADMIN_FUNCTIONS, isWhitelistedAdmin } from '../src/admin_panel.ts';
import { generateOneTimeToken, signToken, verifyToken } from '../src/auth.ts';
import { computeSha256, validateContentSubmission } from '../src/content_publisher.ts';
import { processSyncBatch } from '../src/sync.ts';

test('JWT sign and verify roundtrip', () => {
  const secret = 'test-secret-key-32-chars-minimum!';
  const tok = signToken(
    { sub: '12345', sid: 'sess-1', exp: Math.floor(Date.now() / 1000) + 300 },
    secret,
  );
  const verified = verifyToken(tok, secret);
  assert.equal(verified?.sub, '12345');
  assert.equal(verifyToken(tok, 'wrong-secret'), null);
  assert.ok(generateOneTimeToken().length >= 20);
});

test('Sync batch is idempotent and strips voice payloads', async () => {
  const stored = new Set<string>();
  const store = {
    hasEvent: async (id: string) => stored.has(id),
    insertEvent: async (_uid: number, ev: { event_id: string }) => {
      stored.add(ev.event_id);
    },
  };

  const events = [
    { event_id: 'e1', event_type: 'attempt', skill: 'reading', score: 0.85 },
    { event_id: 'e1', event_type: 'attempt', skill: 'reading', score: 0.85 }, // duplicate
    { event_id: 'e2', event_type: 'speaking', payload: { audio_base64: 'AAA' } }, // rejected
  ];

  const res = await processSyncBatch(1, events, store);
  assert.equal(res.accepted, 1);
  assert.equal(res.skippedDuplicates, 1);
});

test('Content submission validation & sha256', () => {
  const ok = validateContentSubmission({
    id: 'reading-m01',
    skill: 'reading',
    method: 1,
    title: 'Skimming',
    version: '1.0.0',
    items: [{ id: 'p1' }],
  });
  assert.equal(ok.valid, true);

  const bad = validateContentSubmission({ id: 'x', skill: 'unknown' });
  assert.equal(bad.valid, false);
  assert.ok(bad.errors.length >= 2);
  assert.equal(computeSha256(Buffer.from('humo')).length, 64);
});

test('Admin panel defines all 30 functions and checks whitelist', () => {
  assert.equal(ADMIN_FUNCTIONS.length, 30);
  assert.equal(isWhitelistedAdmin(111, '111,222'), true);
  assert.equal(isWhitelistedAdmin(999, '111,222'), false);
});
