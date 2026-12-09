import type { IncomingMessage, ServerResponse } from 'node:http';
import { generateOneTimeToken } from '../../../src/auth.js';

export default async function handler(req: IncomingMessage, res: ServerResponse) {
  if (req.method !== 'POST') {
    res.statusCode = 405;
    res.end();
    return;
  }
  const token = generateOneTimeToken();
  res.setHeader('Content-Type', 'application/json');
  res.statusCode = 200;
  res.end(JSON.stringify({ token, expires_in_seconds: 600 }));
}
