import 'package:flutter_test/flutter_test.dart';
import 'package:humo_english/core/utils/band_estimator.dart';

void main() {
  group('BandEstimator', () {
    test('maps Academic Reading raw scores accurately', () {
      expect(BandEstimator.academicReadingBand(40), 9.0);
      expect(BandEstimator.academicReadingBand(39), 9.0);
      expect(BandEstimator.academicReadingBand(35), 8.0);
      expect(BandEstimator.academicReadingBand(30), 7.0);
      expect(BandEstimator.academicReadingBand(23), 6.0);
      expect(BandEstimator.academicReadingBand(0), 0.0);
    });

    test('rounds overall band to nearest 0.5 following IELTS rules', () {
      expect(
        BandEstimator.overallBand(
          reading: 7.0,
          listening: 7.5,
          writing: 6.5,
          speaking: 7.0,
        ),
        7.0,
      );
      expect(
        BandEstimator.overallBand(
          reading: 8.5,
          listening: 8.5,
          writing: 8.0,
          speaking: 8.0,
        ),
        8.5,
      );
      expect(
        BandEstimator.overallBand(
          reading: 9.0,
          listening: 9.0,
          writing: 8.5,
          speaking: 8.5,
        ),
        9.0,
      );
    });

    test('steps adaptive band up or down within 6.0..9.0', () {
      expect(
        BandEstimator.nextAdaptiveBand(currentBand: 7.0, recentAccuracy: 0.90),
        7.5,
      );
      expect(
        BandEstimator.nextAdaptiveBand(currentBand: 9.0, recentAccuracy: 0.95),
        9.0,
      );
      expect(
        BandEstimator.nextAdaptiveBand(currentBand: 6.5, recentAccuracy: 0.40),
        6.0,
      );
    });
  });
}
