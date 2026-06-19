import 'dart:math' as math;

class MotionValidator {
  MotionValidator({
    this.activityThreshold = 0.45,
    this.maximumReadingAge = const Duration(seconds: 6),
  });

  final double activityThreshold;
  final Duration maximumReadingAge;
  double _smoothedAcceleration = 0;
  double _smoothedRotation = 0;
  DateTime? _lastSample;

  void recordAcceleration(double x, double y, double z, DateTime at) {
    final magnitude = math.sqrt(x * x + y * y + z * z);
    _smoothedAcceleration = _smooth(_smoothedAcceleration, magnitude);
    _lastSample = at;
  }

  void recordGyroscope(double x, double y, double z, DateTime at) {
    final magnitude = math.sqrt(x * x + y * y + z * z);
    _smoothedRotation = _smooth(_smoothedRotation, magnitude);
    _lastSample = at;
  }

  bool accepts(DateTime at) {
    final lastSample = _lastSample;
    if (lastSample == null ||
        at.difference(lastSample).abs() > maximumReadingAge) {
      // The OS step counter remains authoritative when a secondary sensor is
      // unavailable, such as on lower-power devices.
      return true;
    }
    return _smoothedAcceleration >= activityThreshold ||
        _smoothedRotation >= activityThreshold / 3;
  }

  double _smooth(double previous, double next) => previous * 0.78 + next * 0.22;
}
