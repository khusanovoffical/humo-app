enum TranslationDirection { enToUz, uzToEn }

enum TranslationPracticeMode {
  typing,
  rebuild,
  chooseBest,
  backTranslation,
  dictogloss,
  sightTranslation,
  errorHunt,
  timedDrill,
  paragraphMode,
}

class TranslationItem {
  const TranslationItem({
    required this.id,
    required this.direction,
    required this.grammarFocus,
    required this.topic,
    required this.bandLevel,
    required this.sourceText,
    required this.acceptableModels,
    required this.keyPhrases,
    this.commonErrors = const [],
    required this.explanationUz,
  });

  final String id;
  final TranslationDirection direction;
  final String grammarFocus; // articles, tenses, conditionals, passive, etc.
  final String topic;
  final double bandLevel;
  final String sourceText;
  final List<String> acceptableModels;
  final List<String> keyPhrases;
  final List<String> commonErrors;
  final String explanationUz;
}

class TranslationScoreResult {
  const TranslationScoreResult({
    required this.coverage,
    required this.matchedPhrases,
    required this.missingPhrases,
  });

  final double coverage; // 0.0 .. 1.0
  final List<String> matchedPhrases;
  final List<String> missingPhrases;
}

/// Offline key-phrase coverage scorer for EN<->UZ translation.
class TranslationSelfScorer {
  const TranslationSelfScorer._();

  static TranslationScoreResult score(
    String userText,
    List<String> keyPhrases,
  ) {
    if (keyPhrases.isEmpty) {
      return const TranslationScoreResult(
        coverage: 1.0,
        matchedPhrases: [],
        missingPhrases: [],
      );
    }
    final normalized = userText.toLowerCase();
    final matched = <String>[];
    final missing = <String>[];
    for (final phrase in keyPhrases) {
      if (normalized.contains(phrase.toLowerCase())) {
        matched.add(phrase);
      } else {
        missing.add(phrase);
      }
    }
    return TranslationScoreResult(
      coverage: matched.length / keyPhrases.length,
      matchedPhrases: matched,
      missingPhrases: missing,
    );
  }
}
