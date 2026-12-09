import 'package:flutter_test/flutter_test.dart';
import 'package:humo_english/features/daily_plan/domain/daily_plan_engine.dart';
import 'package:humo_english/features/notifications/notification_service.dart';

void main() {
  group('DailyPlanEngine', () {
    const engine = DailyPlanEngine();

    test('targets weakest skill and fits requested 30-min budget', () {
      final tasks = engine.generate(
        diagnostic: const SkillDiagnostic(
          readingBand: 7.5,
          listeningBand: 7.0,
          writingBand: 6.0,
          speakingBand: 7.0,
        ),
        totalMinutes: 30,
        dayIndex: 2,
      );

      expect(tasks.any((t) => t.skill == 'writing'), isTrue);
      final total = tasks.fold<int>(0, (s, t) => s + t.minutes);
      expect(total, inInclusiveRange(20, 35));
    });

    test('schedules weekly mock on day 7 and full mock on day 30', () {
      final weekly = engine.generate(
        diagnostic: const SkillDiagnostic(
          readingBand: 6.5,
          listeningBand: 6.5,
          writingBand: 6.5,
          speakingBand: 6.5,
        ),
        totalMinutes: 45,
        dayIndex: 7,
      );
      expect(weekly.any((t) => t.id.startsWith('weekly_mock_')), isTrue);

      final monthly = engine.generate(
        diagnostic: const SkillDiagnostic(
          readingBand: 6.5,
          listeningBand: 6.5,
          writingBand: 6.5,
          speakingBand: 6.5,
        ),
        totalMinutes: 60,
        dayIndex: 30,
      );
      expect(monthly.any((t) => t.id.startsWith('monthly_full_mock_')), isTrue);
    });
  });

  group('ReminderSchedule', () {
    test('respects overnight quiet hours (22:00 - 07:00)', () {
      const schedule = ReminderSchedule(hour: 19, minute: 30);
      expect(schedule.isInQuietHours(23), isTrue);
      expect(schedule.isInQuietHours(6), isTrue);
      expect(schedule.isInQuietHours(19), isFalse);
    });
  });
}
