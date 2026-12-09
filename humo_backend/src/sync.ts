export interface SyncEventInput {
  event_id: string;
  event_type: string;
  skill?: string;
  question_type?: string;
  method_number?: number;
  score?: number;
  payload?: Record<string, unknown>;
}

export interface SyncStore {
  hasEvent(eventId: string): Promise<boolean>;
  insertEvent(userId: number, event: SyncEventInput): Promise<void>;
}

/**
 * Processes a batch of learner events idempotently.
 * Rejects any payload containing raw audio/voice data.
 */
export async function processSyncBatch(
  userId: number,
  events: SyncEventInput[],
  store: SyncStore,
): Promise<{ accepted: number; skippedDuplicates: number }> {
  let accepted = 0;
  let skippedDuplicates = 0;

  for (const event of events) {
    if (!event.event_id || !event.event_type) continue;
    // Privacy guard: never store voice recordings
    if (event.payload && ('audio_base64' in event.payload || 'voice_data' in event.payload)) {
      continue;
    }
    const exists = await store.hasEvent(event.event_id);
    if (exists) {
      skippedDuplicates++;
      continue;
    }
    await store.insertEvent(userId, event);
    accepted++;
  }

  return { accepted, skippedDuplicates };
}
