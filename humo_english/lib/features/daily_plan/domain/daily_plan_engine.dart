import '../../../core/utils/band_estimator.dart';

class SkillDiagnostic {
  const SkillDiagnostic({
    required this.readingBand,
    required this.listeningBand,
    required this.writingBand,
    required this.speakingBand,
    this.weakestReadingType = 'trueFalseNotGiven',
    this.weakestListeningCategory = 'distractor',
  });

  final double readingBand;
  final double listeningBand;
  final double writingBand;
  final double speakingBand;
  final String weakestReadingType;
  final String weakestListeningCategory;

  String get weakestSkill {
    final map = {
      'reading': readingBand,
      'listening': listeningBand,
      'writing': writingBand,
      'speaking': speakingBand,
    };
    return map.entries.reduce((a, b) => a.value <= b.value ? a : b).key;
  }
}

class DailyPlanTask {
  const DailyPlanTask({
    required this.id,
    required this.skill,
    required this.title,
    required this.minutes,
    this.methodNumber,
    this.targetBand = 7.0,
    this.isCompleted = false,
  });

  final String id;
  final String skill;
  final String title;
  final int minutes;
  final int? methodNumber;
  final double targetBand;
  final bool isCompleted;
}

/// Generates a personalized 20-60 min daily IELTS Band 9 improvement plan offline.
class DailyPlanEngine {
  const DailyPlanEngine();

  List<DailyPlanTask> generate({
    required SkillDiagnostic diagnostic,
    required int totalMinutes,
    required int dayIndex,
    Set<String> completedItemIds = const {},
    int dueMistakesCount = 0,
  }) {
    final clampedMinutes = totalMinutes.clamp(20, 60);
    final weakest = diagnostic.weakestSkill;
    final tasks = <DailyPlanTask>[];

    // 1. Warm-up SRS vocabulary (always included)
    final vocabMin = clampedMinutes >= 40 ? 8 : 5;
    tasks.add(DailyPlanTask(
      id: 'vocab_srs_day_$dayIndex',
      skill: 'vocabulary',
      title: 'SRS Vocabulary Warm-up (Methods #1-#3)',
      minutes: vocabMin,
      methodNumber: 1,
    ));

    // 2. Weekly mock rotation on day 7, 14, 21...; monthly full mock on day 30
    if (dayIndex > 0 && dayIndex % 30 == 0) {
      tasks.add(DailyPlanTask(
        id: 'monthly_full_mock_$dayIndex',
        skill: 'tests',
        title: 'Monthly Full IELTS Mock & Re-diagnosis',
        minutes: clampedMinutes - vocabMin,
        targetBand: BandEstimator.overallBand(
          reading: diagnostic.readingBand,
          listening: diagnostic.listeningBand,
          writing: diagnostic.writingBand,
          speaking: diagnostic.speakingBand,
        ),
      ));
      return tasks;
    }

    if (dayIndex > 0 && dayIndex % 7 == 0) {
      const rotation = ['reading', 'listening', 'writing', 'speaking'];
      final mockSkill = rotation[(dayIndex ~/ 7 - 1) % rotation.length];
      tasks.add(DailyPlanTask(
        id: 'weekly_mock_${mockSkill}_$dayIndex',
        skill: mockSkill,
        title: 'Weekly Timed ${mockSkill[0].toUpperCase()}${mockSkill.substring(1)} Mock',
        minutes: clampedMinutes - vocabMin,
      ));
      return tasks;
    }

    // 3. Focused drill on weakest skill + matching method
    final focusMin = (clampedMinutes * 0.45).round();
    final focusMethod = weakest == 'reading'
        ? (diagnostic.weakestReadingType == 'trueFalseNotGiven' ? 7 : 5)
        : (weakest == 'listening' ? 10 : 1);

    final focusId = 'focus_${weakest}_m${focusMethod}_d$dayIndex';
    if (!completedItemIds.contains(focusId)) {
      tasks.add(DailyPlanTask(
        id: focusId,
        skill: weakest,
        title:
            'Weakest Skill Focus: ${weakest.toUpperCase()} (Method #$focusMethod)',
        minutes: focusMin,
        methodNumber: focusMethod,
      ));
    }

    // 4. Productive micro-task (Writing or Speaking alternating)
    final productiveSkill = dayIndex.isEven ? 'writing' : 'speaking';
    final prodMin = (clampedMinutes * 0.25).round();
    tasks.add(DailyPlanTask(
      id: 'prod_${productiveSkill}_$dayIndex',
      skill: productiveSkill,
      title: productiveSkill == 'writing'
          ? 'Writing Micro-Paragraph (Method #26)'
          : 'Speaking Part 2 Cue Card (Method #1)',
      minutes: prodMin,
      methodNumber: productiveSkill == 'writing' ? 26 : 1,
    ));

    // 5. Spaced mistake review + reflection
    final remaining = (clampedMinutes -
            tasks.fold<int>(0, (sum, t) => sum + t.minutes))
        .clamp(4, 15);
    tasks.add(DailyPlanTask(
      id: 'mistake_review_$dayIndex',
      skill: 'progress',
      title: dueMistakesCount > 0
          ? 'Spaced Mistake Review ($dueMistakesCount due) & Reflection'
          : 'Daily Mistake Check & Reflection',
      minutes: remaining,
    ));

    return tasks;
  }
}
