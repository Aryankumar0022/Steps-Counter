import 'package:flutter_test/flutter_test.dart';
import 'package:steptrack/database/models/app_settings.dart';
import 'package:steptrack/features/analytics/domain/analytics_calculator.dart';

void main() {
  const calculator = AnalyticsCalculator();

  test(
    'calculates distance, calories, and time from configurable settings',
    () {
      const settings = AppSettings(
        themeMode: AppThemeMode.system,
        distanceUnit: DistanceUnit.kilometers,
        dailyGoal: 10000,
        reminderEnabled: false,
        reminderHour: 18,
        reminderMinute: 0,
        stepLengthMetres: 0.8,
        weightFactor: 0.05,
      );

      final metrics = calculator.calculate(steps: 2500, settings: settings);

      expect(metrics.distance, 2);
      expect(metrics.calories, 125);
      expect(metrics.walkingTime.inMinutes, 25);
    },
  );
}
