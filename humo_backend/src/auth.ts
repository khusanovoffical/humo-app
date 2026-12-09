import crypto from 'node:crypto';

export interface JwtPayload {
  sub: string; // telegramId
  sid: string; // sessionId
  exp: number;
}

export function signToken(payload: JwtPayload, secret: string): string {
  const header = Buffer.from(JSON.stringify({ alg: 'HS256', typ: 'JWT' })).toString('base64url');
  const body = Buffer.from(JSON.stringify(payload)).toString('base64url');
  const sig = crypto
    .createHmac('sha256', secret)
    .update(`${header}.${body}`)
    .digest('base64url');
  return `${header}.${body}.${sig}`;
}

export function verifyToken(token: string, secret: string): JwtPayload | null {
  const parts = token.split('.');
  if (parts.length !== 3) return null;
  const [header, body, sig] = parts;
  const expected = crypto
    .createHmac('sha256', secret)
    .update(`${header}.${body}`)
    .digest('base64url');
  if (!crypto.timingSafeEqual(Buffer.from(sig), Buffer.from(expected))) {
    return null;
  }
  const parsed = JSON.parse(Buffer.from(body, 'base64url').toString('utf8')) as JwtPayload;
  if (Date.now() / 1000 > parsed.exp) return null;
  return parsed;
}

export function generateOneTimeToken(): string {
  return crypto.randomBytes(24).toString('base64url');
}
