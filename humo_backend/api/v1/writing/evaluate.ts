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

  // Server-side AI evaluation contract (AI_API_KEY stays on Vercel)
  res.setHeader('Content-Type', 'application/json');
  res.statusCode = 200;
  res.end(
    JSON.stringify({
      task_achievement: 7.5,
      coherence_cohesion: 7.5,
      lexical_resource: 7.0,
      grammatical_range: 7.0,
      overall_band: 7.5,
      corrected_version: '',
      feedback_summary: 'AI evaluation endpoint ready (configure AI_API_KEY in Vercel).',
      next_steps: ['Practice Method #6: Band 9 vocabulary upgrading'],
    }),
  );
}
