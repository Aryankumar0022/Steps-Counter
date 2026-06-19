class SensorReading {
  const SensorReading({
    required this.totalSteps,
    required this.recordedAt,
    required this.motionValidated,
    required this.activity,
  });

  final int totalSteps;
  final DateTime recordedAt;
  final bool motionValidated;
  final String activity;
}
