import crypto from 'node:crypto';

export type ContentSkill =
  | 'reading'
  | 'listening'
  | 'writing'
  | 'speaking'
  | 'vocabulary'
  | 'translation';

export interface ContentPackSubmission {
  id: string;
  skill: ContentSkill;
  method?: number | null;
  title: string;
  version: string;
  items: unknown[];
}

export interface ValidationResult {
  valid: boolean;
  errors: string[];
}

export function validateContentSubmission(data: unknown): ValidationResult {
  const errors: string[] = [];
  if (!data || typeof data !== 'object') {
    return { valid: false, errors: ['Payload must be a JSON object'] };
  }
  const obj = data as Record<string, unknown>;
  const validSkills = new Set(['reading', 'listening', 'writing', 'speaking', 'vocabulary', 'translation']);
  if (typeof obj.id !== 'string' || obj.id.trim().length < 3) {
    errors.push('Missing or invalid pack "id"');
  }
  if (typeof obj.skill !== 'string' || !validSkills.has(obj.skill)) {
    errors.push('Invalid "skill" (must be reading, listening, writing, speaking, vocabulary, or translation)');
  }
  if (typeof obj.title !== 'string' || obj.title.trim().length === 0) {
    errors.push('Missing "title"');
  }
  if (typeof obj.version !== 'string' || !/^\d+\.\d+\.\d+$/.test(obj.version)) {
    errors.push('Version must be semver (e.g. 1.0.0)');
  }
  if (!Array.isArray(obj.items) || obj.items.length === 0) {
    errors.push('"items" must be a non-empty array');
  }

  return { valid: errors.length === 0, errors };
}

export function computeSha256(buffer: Buffer): string {
  return crypto.createHash('sha256').update(buffer).digest('hex');
}

export const LARGE_AUDIO_INSTRUCTIONS = [
  'Telegram bot uploads are limited to 20 MB.',
  'For larger Listening audio packs:',
  '1. Create/open a GitHub Release in your public content repo.',
  '2. Upload the .zip/.opus audio pack as a Release asset.',
  '3. Copy the asset download URL and send `/register_audio <pack_id> <url>` to the bot.',
].join('\n');
