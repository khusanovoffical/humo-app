enum WritingTaskType {
  task1Line,
  task1Bar,
  task1Pie,
  task1Table,
  task1Process,
  task1Map,
  task2Opinion,
  task2Discussion,
  task2ProblemSolution,
  task2TwoPart,
  task2AdvantageDisadvantage,
}

class WritingTask {
  const WritingTask({
    required this.id,
    required this.type,
    required this.prompt,
    this.modelByBand = const {},
    this.vocabBoosters = const [],
  });

  final String id;
  final WritingTaskType type;
  final String prompt;
  final Map<int, String> modelByBand; // 6, 7, 8, 9
  final List<String> vocabBoosters;

  bool get isTask1 => type.name.startsWith('task1');
  int get recommendedMinutes => isTask1 ? 20 : 40;
  int get minimumWords => isTask1 ? 150 : 250;
}

class WritingEvaluationResult {
  const WritingEvaluationResult({
    required this.taskAchievement,
    required this.coherenceCohesion,
    required this.lexicalResource,
    required this.grammaticalRange,
    required this.overallBand,
    required this.correctedVersion,
    required this.feedbackSummary,
    required this.nextSteps,
  });

  final double taskAchievement;
  final double coherenceCohesion;
  final double lexicalResource;
  final double grammaticalRange;
  final double overallBand;
  final String correctedVersion;
  final String feedbackSummary;
  final List<String> nextSteps;

  factory WritingEvaluationResult.fromJson(Map<String, dynamic> json) {
    return WritingEvaluationResult(
      taskAchievement: (json['task_achievement'] as num).toDouble(),
      coherenceCohesion: (json['coherence_cohesion'] as num).toDouble(),
      lexicalResource: (json['lexical_resource'] as num).toDouble(),
      grammaticalRange: (json['grammatical_range'] as num).toDouble(),
      overallBand: (json['overall_band'] as num).toDouble(),
      correctedVersion: json['corrected_version'] as String? ?? '',
      feedbackSummary: json['feedback_summary'] as String? ?? '',
      nextSteps: (json['next_steps'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}
