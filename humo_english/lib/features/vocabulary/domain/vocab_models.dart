enum VocabCardType {
  flashcardRecall,
  multipleChoice,
  typingSpelling,
  listeningToSpelling,
  clozeSentence,
  matchingPairs,
  synonymAntonymPick,
  collocationBuilder,
  useInSentence,
  wordFamilyTransform,
}

enum ReviewRating { again, hard, good, easy }

enum StudyDirection { enToUz, uzToEn, defToWord }

class VocabEntry {
  const VocabEntry({
    required this.id,
    required this.word,
    required this.pos,
    required this.ipa,
    required this.uzbek,
    required this.definition,
    required this.examples,
    this.collocations = const [],
    this.wordFamily = const [],
    this.synonyms = const [],
    this.antonyms = const [],
    this.commonMistakes = '',
    this.emojiCue = '',
    this.topic = 'academic',
    this.bandLevel = 7.0,
  });

  final String id;
  final String word;
  final String pos;
  final String ipa;
  final String uzbek;
  final String definition;
  final List<String> examples;
  final List<String> collocations;
  final List<String> wordFamily;
  final List<String> synonyms;
  final List<String> antonyms;
  final String commonMistakes;
  final String emojiCue;
  final String topic;
  final double bandLevel;
}

class SrsCardState {
  const SrsCardState({
    required this.wordId,
    this.leitnerBox = 1,
    this.easeFactor = 2.5,
    this.intervalDays = 0,
    this.repetitions = 0,
    this.lapses = 0,
    this.isLeech = false,
    required this.nextReviewAt,
    this.lastConfidence = 2,
  });

  final String wordId;
  final int leitnerBox; // 1..5
  final double easeFactor;
  final int intervalDays;
  final int repetitions;
  final int lapses;
  final bool isLeech;
  final DateTime nextReviewAt;
  final int lastConfidence; // 1=low, 2=medium, 3=high
}
