enum SpeakingPart { part1, part2, part3 }

class SpeakingPrompt {
  const SpeakingPrompt({
    required this.id,
    required this.part,
    required this.topic,
    required this.question,
    this.cueBullets = const [],
    this.usefulLanguage = const [],
    this.modelByBand = const {},
  });

  final String id;
  final SpeakingPart part;
  final String topic;
  final String question;
  final List<String> cueBullets;
  final List<String> usefulLanguage;
  final Map<int, String> modelByBand;
}

class SpeakingEvaluationResult {
  const SpeakingEvaluationResult({
    required this.fluencyCoherence,
    required this.lexicalResource,
    required this.grammaticalRange,
    required this.pronunciation,
    required this.overallBand,
    required this.transcript,
    required this.feedbackSummary,
  });

  final double fluencyCoherence;
  final double lexicalResource;
  final double grammaticalRange;
  final double pronunciation;
  final double overallBand;
  final String transcript;
  final String feedbackSummary;

  factory SpeakingEvaluationResult.fromJson(Map<String, dynamic> json) {
    return SpeakingEvaluationResult(
      fluencyCoherence: (json['fluency_coherence'] as num).toDouble(),
      lexicalResource: (json['lexical_resource'] as num).toDouble(),
      grammaticalRange: (json['grammatical_range'] as num).toDouble(),
      pronunciation: (json['pronunciation'] as num).toDouble(),
      overallBand: (json['overall_band'] as num).toDouble(),
      transcript: json['transcript'] as String? ?? '',
      feedbackSummary: json['feedback_summary'] as String? ?? '',
    );
  }
}
