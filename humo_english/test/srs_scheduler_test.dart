import 'package:flutter_test/flutter_test.dart';
import 'package:humo_english/features/vocabulary/domain/srs_scheduler.dart';
import 'package:humo_english/features/vocabulary/domain/vocab_models.dart';

void main() {
  group('SrsScheduler', () {
    test('expands intervals on Good/Easy and resets to box 1 on Again', () {
      const scheduler = SrsScheduler();
      final day0 = DateTime.utc(2026, 1, 1);
      var card = SrsCardState(wordId: 'w1', nextReviewAt: day0);

      card = scheduler.review(card, ReviewRating.good, now: day0);
      expect(card.intervalDays, 1);
      expect(card.leitnerBox, 2);

      card = scheduler.review(card, ReviewRating.good, now: card.nextReviewAt);
      expect(card.intervalDays, 6);
      expect(card.leitnerBox, 3);

      card = scheduler.review(card, ReviewRating.again, now: card.nextReviewAt);
      expect(card.intervalDays, 1);
      expect(card.leitnerBox, 1);
      expect(card.lapses, 1);
    });

    test('deterministic 90-day simulation grows mastered box-5 cards', () {
      const scheduler = SrsScheduler(dailyReviewCap: 50);
      var now = DateTime.utc(2026, 1, 1);
      final cards = List.generate(
        30,
        (i) => SrsCardState(wordId: 'w_$i', nextReviewAt: now),
      );

      for (var day = 0; day < 90; day++) {
        final currentDay = now.add(Duration(days: day));
        final due = scheduler.dueCards(cards, currentDay);
        for (final dueCard in due) {
          final idx = cards.indexWhere((c) => c.wordId == dueCard.wordId);
          // Simulate 90% Good, 10% Again deterministically
          final rating = (day + idx) % 10 == 0
              ? ReviewRating.again
              : ReviewRating.good;
          cards[idx] = scheduler.review(dueCard, rating, now: currentDay);
        }
      }

      final box4Or5 = cards.where((c) => c.leitnerBox >= 4).length;
      expect(box4Or5, greaterThanOrEqualTo(20));
    });
  });
}
