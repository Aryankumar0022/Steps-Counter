import '../../../core/constants/app_constants.dart';
import '../../../database/models/app_settings.dart';
import 'activity_metrics.dart';

class AnalyticsCalculator {
  const AnalyticsCalculator();

  ActivityMetrics calculate({
    required int steps,
    required AppSettings settings,
  }) {
    final metres = steps * settings.stepLengthMetres;
    final kilometers = metres / 1000;
    final distance = settings.distanceUnit == DistanceUnit.kilometers
        ? kilometers
        : kilometers * 0.621371;
    final hours = kilometers / AppConstants.defaultWalkingSpeedKmh;
    return ActivityMetrics(
      distance: distance,
      calories: steps * settings.weightFactor,
      walkingTime: Duration(milliseconds: (hours * 3600000).round()),
      unit: settings.distanceUnit,
    );
  }
}
