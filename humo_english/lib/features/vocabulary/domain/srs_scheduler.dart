import 'vocab_models.dart';

/// Spaced repetition scheduler (SM-2 + Leitner 5-box hybrid) for IELTS vocabulary.
class SrsScheduler {
  const SrsScheduler({
    this.dailyNewLimit = 20,
    this.dailyReviewCap = 120,
    this.leechThreshold = 4,
  });

  final int dailyNewLimit;
  final int dailyReviewCap;
  final int leechThreshold;

  SrsCardState review(
    SrsCardState current,
    ReviewRating rating, {
    required DateTime now,
    int confidenceBeforeReveal = 2,
  }) {
    var ease = current.easeFactor;
    var reps = current.repetitions;
    var interval = current.intervalDays;
    var box = current.leitnerBox;
    var lapses = current.lapses;

    switch (rating) {
      case ReviewRating.again:
        reps = 0;
        interval = 1;
        box = 1;
        lapses += 1;
        ease = (ease - 0.20).clamp(1.3, 3.0);
      case ReviewRating.hard:
        reps += 1;
        interval = interval <= 1 ? 1 : (interval * 1.2).round();
        box = (box).clamp(1, 5);
        ease = (ease - 0.15).clamp(1.3, 3.0);
      case ReviewRating.good:
        reps += 1;
        if (reps == 1) {
          interval = 1;
        } else if (reps == 2) {
          interval = 6;
        } else {
          interval = (interval * ease).round();
        }
        box = (box + 1).clamp(1, 5);
      case ReviewRating.easy:
        reps += 1;
        if (reps == 1) {
          interval = 4;
        } else {
          interval = (interval * ease * 1.3).round();
        }
        box = (box + 1).clamp(1, 5);
        ease = (ease + 0.15).clamp(1.3, 3.0);
    }

    return SrsCardState(
      wordId: current.wordId,
      leitnerBox: box,
      easeFactor: ease,
      intervalDays: interval.clamp(1, 365),
      repetitions: reps,
      lapses: lapses,
      isLeech: lapses >= leechThreshold,
      nextReviewAt: now.add(Duration(days: interval.clamp(1, 365))),
      lastConfidence: confidenceBeforeReveal,
    );
  }

  /// Selects due cards first (oldest overdue first), capped by [dailyReviewCap].
  List<SrsCardState> dueCards(List<SrsCardState> all, DateTime now) {
    final due = all.where((c) => !c.nextReviewAt.isAfter(now)).toList()
      ..sort((a, b) => a.nextReviewAt.compareTo(b.nextReviewAt));
    return due.take(dailyReviewCap).toList();
  }
}
