import 'package:flutter_test/flutter_test.dart';
import 'package:steptrack/features/sensors/data/motion_validator.dart';

void main() {
  late MotionValidator validator;
  final now = DateTime(2026, 6, 19, 10, 0, 0);

  setUp(() {
    validator = MotionValidator(activityThreshold: 0.45);
  });

  group('accepts', () {
    test('returns true when no samples have been recorded', () {
      expect(validator.accepts(now), isTrue);
    });

    test('returns true when samples are older than maximum reading age', () {
      validator.recordAcceleration(0, 0, 0, now);
      final staleTime = now.add(const Duration(seconds: 10));
      expect(validator.accepts(staleTime), isTrue);
    });

    test('returns true when acceleration exceeds threshold', () {
      // Smoothing starts from 0, so we need several samples above threshold.
      // Magnitude of (0.5, 0.5, 0.5) ≈ 0.866, well above 0.45.
      for (var i = 0; i < 10; i++) {
        validator.recordAcceleration(0.5, 0.5, 0.5, now);
      }
      expect(validator.accepts(now), isTrue);
    });

    test('returns false when acceleration is well below threshold', () {
      // Submit enough low readings to bring smoothed value below threshold
      for (var i = 0; i < 20; i++) {
        validator.recordAcceleration(0.01, 0.01, 0.01, now);
      }
      expect(validator.accepts(now), isFalse);
    });

    test('returns true when gyroscope passes rotation threshold', () {
      // Rotation threshold is activityThreshold / 3 = 0.15
      // magnitude ≈ 0.346, exceeds 0.15
      for (var i = 0; i < 10; i++) {
        validator.recordGyroscope(0.2, 0.2, 0.2, now);
      }
      // Zero out acceleration
      for (var i = 0; i < 20; i++) {
        validator.recordAcceleration(0.01, 0.01, 0.01, now);
      }
      expect(validator.accepts(now), isTrue);
    });
  });

  group('smoothing', () {
    test('gradually responds to changing acceleration', () {
      validator.recordAcceleration(10, 0, 0, now);
      final afterFirstSample = validator.accepts(now);
      expect(afterFirstSample, isTrue);

      // Feed many zero samples to bring smoothed value down
      for (var i = 0; i < 50; i++) {
        validator.recordAcceleration(0, 0, 0, now);
      }
      expect(validator.accepts(now), isFalse);
    });
  });
}
