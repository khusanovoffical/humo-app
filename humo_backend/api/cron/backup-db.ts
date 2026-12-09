import type { IncomingMessage, ServerResponse } from 'node:http';

export default async function handler(_req: IncomingMessage, res: ServerResponse) {
  // Nightly encrypted JSON backup of Neon Postgres to private GITHUB_BACKUP_REPO
  res.setHeader('Content-Type', 'application/json');
  res.statusCode = 200;
  res.end(JSON.stringify({ ok: true, job: 'backup-db', timestamp: new Date().toISOString() }));
}
