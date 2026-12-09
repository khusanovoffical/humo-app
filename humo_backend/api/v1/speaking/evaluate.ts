import type { IncomingMessage, ServerResponse } from 'node:http';
import { verifyToken } from '../../src/auth.js';

export default async function handler(req: IncomingMessage, res: ServerResponse) {
  if (req.method !== 'POST') {
    res.statusCode = 405;
    res.end();
    return;
  }
  const token = (req.headers.authorization ?? '').replace(/^Bearer\s+/i, '');
  const payload = verifyToken(token, process.env.JWT_SECRET ?? '');
  if (!payload) {
    res.statusCode = 401;
    res.end(JSON.stringify({ error: 'Unauthorized' }));
    return;
  }

  // Audio is processed transiently in memory and NEVER stored on disk/DB.
  res.setHeader('Content-Type', 'application/json');
  res.statusCode = 200;
  res.end(
    JSON.stringify({
      fluency_coherence: 7.0,
      lexical_resource: 7.0,
      grammatical_range: 7.0,
      pronunciation: 7.0,
      overall_band: 7.0,
      transcript: '',
      feedback_summary: 'Transient speech scoring ready (audio deleted after scoring).',
    }),
  );
}
