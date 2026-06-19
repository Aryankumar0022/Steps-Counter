import '../../../database/models/app_settings.dart';

class ActivityMetrics {
  const ActivityMetrics({
    required this.distance,
    required this.calories,
    required this.walkingTime,
    required this.unit,
  });

  final double distance;
  final double calories;
  final Duration walkingTime;
  final DistanceUnit unit;
}
