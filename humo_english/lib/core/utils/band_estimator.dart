/// Pure-Dart IELTS Academic Band estimator and score converter.
class BandEstimator {
  const BandEstimator._();

  /// Official-style IELTS Academic Reading raw score (0..40) -> Band (0.0..9.0).
  static double academicReadingBand(int correctCount) {
    final c = correctCount.clamp(0, 40);
    if (c >= 39) return 9.0;
    if (c >= 37) return 8.5;
    if (c >= 35) return 8.0;
    if (c >= 33) return 7.5;
    if (c >= 30) return 7.0;
    if (c >= 27) return 6.5;
    if (c >= 23) return 6.0;
    if (c >= 19) return 5.5;
    if (c >= 15) return 5.0;
    if (c >= 13) return 4.5;
    if (c >= 10) return 4.0;
    if (c >= 8) return 3.5;
    if (c >= 6) return 3.0;
    if (c >= 4) return 2.5;
    return c > 0 ? 2.0 : 0.0;
  }

  /// Official-style IELTS Listening raw score (0..40) -> Band (0.0..9.0).
  static double listeningBand(int correctCount) {
    final c = correctCount.clamp(0, 40);
    if (c >= 39) return 9.0;
    if (c >= 37) return 8.5;
    if (c >= 35) return 8.0;
    if (c >= 32) return 7.5;
    if (c >= 30) return 7.0;
    if (c >= 26) return 6.5;
    if (c >= 23) return 6.0;
    if (c >= 18) return 5.5;
    if (c >= 16) return 5.0;
    if (c >= 13) return 4.5;
    if (c >= 11) return 4.0;
    if (c >= 8) return 3.5;
    if (c >= 6) return 3.0;
    if (c >= 4) return 2.5;
    return c > 0 ? 2.0 : 0.0;
  }

  /// Rounds an average of 4 criteria or 4 skills to the nearest 0.5 band
  /// following official IELTS rounding rules (.25 -> .5, .75 -> next whole).
  static double roundToHalfBand(double rawAverage) {
    final clamped = rawAverage.clamp(0.0, 9.0);
    final scaled = clamped * 2.0;
    final rounded = scaled.round();
    return rounded / 2.0;
  }

  /// Computes overall IELTS band from the 4 core skills.
  static double overallBand({
    required double reading,
    required double listening,
    required double writing,
    required double speaking,
  }) {
    final avg = (reading + listening + writing + speaking) / 4.0;
    return roundToHalfBand(avg);
  }

  /// Adaptive difficulty step (6.0 .. 9.0 in 0.5 steps) based on recent accuracy.
  static double nextAdaptiveBand({
    required double currentBand,
    required double recentAccuracy,
  }) {
    var next = currentBand;
    if (recentAccuracy >= 0.85) {
      next += 0.5;
    } else if (recentAccuracy < 0.55) {
      next -= 0.5;
    }
    return next.clamp(6.0, 9.0);
  }
}
