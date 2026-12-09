enum ListeningPart { part1, part2, part3, part4 }

enum ListeningAccent {
  british,
  australian,
  american,
  canadian,
  newZealand,
  indian,
}

enum ListeningErrorCategory { spelling, distractor, speed, accent }

class TranscriptSegment {
  const TranscriptSegment({
    required this.startMs,
    required this.endMs,
    required this.text,
    this.speaker = 'Speaker',
  });

  final int startMs;
  final int endMs;
  final String text;
  final String speaker;
}

class ListeningQuestion {
  const ListeningQuestion({
    required this.id,
    required this.prompt,
    this.options = const [],
    required this.correctAnswer,
    required this.explanation,
    required this.answerTimestampMs,
  });

  final String id;
  final String prompt;
  final List<String> options;
  final String correctAnswer;
  final String explanation;
  final int answerTimestampMs;
}

class ListeningTrack {
  const ListeningTrack({
    required this.id,
    required this.part,
    required this.accent,
    required this.title,
    required this.audioPath,
    required this.segments,
    required this.questions,
  });

  final String id;
  final ListeningPart part;
  final ListeningAccent accent;
  final String title;
  final String audioPath;
  final List<TranscriptSegment> segments;
  final List<ListeningQuestion> questions;
}
