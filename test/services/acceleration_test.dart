import 'package:cumbre_sos/services/acceleration.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FallDetector', () {
    test('reports gravity-sized acceleration while at rest', () {
      const sample = Acceleration(0, 0, 9.8, Duration.zero);

      expect(sample.magnitude, closeTo(9.8, 0.01));
    });

    test('does not detect an isolated impact', () {
      final detector = FallDetector();

      expect(
        detector.add(const Acceleration(0, 0, 26, Duration(milliseconds: 100))),
        isFalse,
      );
    });

    test('detects free fall followed by impact within the window', () {
      final detector = FallDetector();

      expect(detector.add(const Acceleration(0, 0, 1, Duration.zero)), isFalse);
      expect(
        detector.add(const Acceleration(0, 0, 26, Duration(milliseconds: 350))),
        isTrue,
      );
    });
  });

  test('simulated fall is processed by the same FallDetector', () async {
    final source = SimulatedSource();
    final detector = FallDetector();
    final detectedFall = source.readings
        .map(detector.add)
        .firstWhere((detected) => detected);

    source.simulateFall();

    expect(await detectedFall, isTrue);
    source.dispose();
  });
}
