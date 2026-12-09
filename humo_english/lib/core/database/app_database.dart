import 'package:drift/drift.dart';

/// Local-first database schema (Drift / SQLite) for Humo English.
///
/// Stores downloaded content packs, download resume state, SRS vocabulary progress,
/// skill attempts, mistake journal, daily plans, and offline sync queue.
/// Voice recordings are NEVER stored in the sync queue.

class UserProfiles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get telegramId => text().nullable()();
  TextColumn get displayName => text().withDefault(const Constant('Learner'))();
  TextColumn get languageCode => text().withDefault(const Constant('uz'))();
  RealColumn get targetBand => real().withDefault(const Constant(8.0))();
  RealColumn get readingBand => real().withDefault(const Constant(6.0))();
  RealColumn get listeningBand => real().withDefault(const Constant(6.0))();
  RealColumn get writingBand => real().withDefault(const Constant(6.0))();
  RealColumn get speakingBand => real().withDefault(const Constant(6.0))();
  IntColumn get dailyMinutes => integer().withDefault(const Constant(30))();
  IntColumn get streakDays => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastActiveAt => dateTime().nullable()();
  BoolColumn get consentAccepted => boolean().withDefault(const Constant(false))();
  BoolColumn get kidsSkinEnabled => boolean().withDefault(const Constant(false))();
  BoolColumn get reduceEffects => boolean().withDefault(const Constant(false))();
  BoolColumn get reduceMotion => boolean().withDefault(const Constant(false))();
}

class DownloadedPacks extends Table {
  TextColumn get packId => text()();
  TextColumn get skill => text()();
  IntColumn get methodNumber => integer().nullable()();
  TextColumn get title => text()();
  TextColumn get version => text()();
  IntColumn get sizeBytes => integer()();
  TextColumn get sha256 => text()();
  TextColumn get localPath => text()();
  DateTimeColumn get installedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {packId};
}

class DownloadTasks extends Table {
  TextColumn get packId => text()();
  TextColumn get url => text()();
  TextColumn get expectedSha256 => text()();
  IntColumn get totalBytes => integer().withDefault(const Constant(0))();
  IntColumn get downloadedBytes => integer().withDefault(const Constant(0))();
  TextColumn get partFilePath => text()();
  TextColumn get status => text()(); // queued, downloading, paused, failed, completed
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {packId};
}

class VocabProgress extends Table {
  TextColumn get wordId => text()();
  IntColumn get leitnerBox => integer().withDefault(const Constant(1))();
  RealColumn get easeFactor => real().withDefault(const Constant(2.5))();
  IntColumn get intervalDays => integer().withDefault(const Constant(0))();
  IntColumn get repetitions => integer().withDefault(const Constant(0))();
  IntColumn get lapses => integer().withDefault(const Constant(0))();
  BoolColumn get isLeech => boolean().withDefault(const Constant(false))();
  BoolColumn get isBookmarked => boolean().withDefault(const Constant(false))();
  IntColumn get lastConfidence => integer().withDefault(const Constant(2))(); // 1..3
  DateTimeColumn get nextReviewAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {wordId};
}

class SkillAttempts extends Table {
  TextColumn get attemptId => text()();
  TextColumn get skill => text()(); // reading, listening, writing, speaking, vocab, translation
  IntColumn get methodNumber => integer().nullable()();
  TextColumn get itemId => text()();
  TextColumn get questionType => text().nullable()();
  RealColumn get score => real()(); // 0..1 accuracy or 0..9 band
  IntColumn get durationSeconds => integer()();
  TextColumn get errorCategory => text().nullable()();
  TextColumn get writtenText => text().nullable()();
  TextColumn get criteriaJson => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {attemptId};
}

class MistakeJournal extends Table {
  TextColumn get mistakeId => text()();
  TextColumn get skill => text()();
  TextColumn get itemId => text()();
  TextColumn get questionType => text()();
  TextColumn get promptSnippet => text()();
  TextColumn get userAnswer => text()();
  TextColumn get correctAnswer => text()();
  TextColumn get explanation => text()();
  IntColumn get reviewCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextReviewAt => dateTime()();
  BoolColumn get resolved => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {mistakeId};
}

class PhrasebankEntries extends Table {
  TextColumn get phraseId => text()();
  TextColumn get skill => text()(); // writing, speaking
  TextColumn get basicForm => text()();
  TextColumn get band9Form => text()();
  TextColumn get topic => text()();
  DateTimeColumn get savedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {phraseId};
}

class SyncQueue extends Table {
  TextColumn get eventId => text()();
  TextColumn get eventType => text()(); // attempt, profile, feedback
  TextColumn get payloadJson => text()();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {eventId};
}
