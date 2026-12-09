enum ReadingQuestionType {
  multipleChoice,
  trueFalseNotGiven,
  yesNoNotGiven,
  matchingHeadings,
  matchingInformation,
  matchingFeatures,
  matchingSentenceEndings,
  sentenceCompletion,
  summaryCompletion,
  noteCompletion,
  tableCompletion,
  flowChartCompletion,
  diagramLabelling,
  shortAnswer,
}

class ReadingQuestion {
  const ReadingQuestion({
    required this.id,
    required this.type,
    required this.prompt,
    this.options = const [],
    required this.correctAnswer,
    required this.explanation,
    this.paraphraseNote = '',
    this.evidenceParagraphIndex,
    this.evidenceQuote,
  });

  final String id;
  final ReadingQuestionType type;
  final String prompt;
  final List<String> options;
  final String correctAnswer;
  final String explanation;
  final String paraphraseNote;
  final int? evidenceParagraphIndex;
  final String? evidenceQuote;
}

class ReadingPassage {
  const ReadingPassage({
    required this.id,
    required this.title,
    required this.topic,
    required this.bandTier,
    required this.paragraphs,
    required this.questions,
    this.targetMinutes = 20,
  });

  final String id;
  final String title;
  final String topic;
  final double bandTier; // 6.0, 7.0, 8.5
  final List<String> paragraphs;
  final List<ReadingQuestion> questions;
  final int targetMinutes;
}
