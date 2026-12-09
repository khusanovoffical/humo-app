import type { IncomingMessage, ServerResponse } from 'node:http';
import { verifyToken } from '../../src/auth.js';
import { processSyncBatch, type SyncEventInput } from '../../src/sync.js';

export default async function handler(req: IncomingMessage, res: ServerResponse) {
  if (req.method !== 'POST') {
    res.statusCode = 405;
    res.end(JSON.stringify({ error: 'Method not allowed' }));
    return;
  }

  const authHeader = req.headers.authorization ?? '';
  const token = authHeader.replace(/^Bearer\s+/i, '');
  const secret = process.env.JWT_SECRET ?? '';
  const payload = verifyToken(token, secret);
  if (!payload) {
    res.statusCode = 401;
    res.end(JSON.stringify({ error: 'Unauthorized' }));
    return;
  }

  const chunks: Buffer[] = [];
  for await (const chunk of req) chunks.push(chunk as Buffer);
  const body = JSON.parse(Buffer.concat(chunks).toString('utf8')) as {
    events?: SyncEventInput[];
  };

  // In production, backed by Neon Postgres via @neondatabase/serverless
  const seen = new Set<string>();
  const result = await processSyncBatch(Number(payload.sub) || 0, body.events ?? [], {
    hasEvent: async (id) => seen.has(id),
    insertEvent: async (_uid, ev) => {
      seen.add(ev.event_id);
    },
  });

  res.setHeader('Content-Type', 'application/json');
  res.statusCode = 200;
  res.end(JSON.stringify({ ok: true, ...result }));
}
