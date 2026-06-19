import 'package:flutter_test/flutter_test.dart';
import 'package:steptrack/database/models/app_settings.dart';

void main() {
  group('AppSettings', () {
    test('defaults provides expected initial values', () {
      final defaults = AppSettings.defaults();
      expect(defaults.themeMode, AppThemeMode.system);
      expect(defaults.distanceUnit, DistanceUnit.kilometers);
      expect(defaults.dailyGoal, 10000);
      expect(defaults.reminderEnabled, isFalse);
      expect(defaults.reminderHour, 18);
      expect(defaults.reminderMinute, 0);
      expect(defaults.stepLengthMetres, 0.762);
      expect(defaults.weightFactor, 0.04);
    });

    test('copyWith preserves unchanged fields', () {
      final original = AppSettings.defaults();
      final updated = original.copyWith(dailyGoal: 5000);
      expect(updated.dailyGoal, 5000);
      expect(updated.themeMode, original.themeMode);
      expect(updated.distanceUnit, original.distanceUnit);
      expect(updated.reminderEnabled, original.reminderEnabled);
      expect(updated.stepLengthMetres, original.stepLengthMetres);
    });

    test('copyWith replaces all specified fields', () {
      final updated = AppSettings.defaults().copyWith(
        themeMode: AppThemeMode.dark,
        distanceUnit: DistanceUnit.miles,
        dailyGoal: 15000,
        reminderEnabled: true,
        reminderHour: 8,
        reminderMinute: 30,
        stepLengthMetres: 0.8,
        weightFactor: 0.05,
      );
      expect(updated.themeMode, AppThemeMode.dark);
      expect(updated.distanceUnit, DistanceUnit.miles);
      expect(updated.dailyGoal, 15000);
      expect(updated.reminderEnabled, isTrue);
      expect(updated.reminderHour, 8);
      expect(updated.reminderMinute, 30);
      expect(updated.stepLengthMetres, 0.8);
      expect(updated.weightFactor, 0.05);
    });
  });

  group('DistanceUnit', () {
    test('labels match expected values', () {
      expect(DistanceUnit.kilometers.label, 'km');
      expect(DistanceUnit.miles.label, 'mi');
    });
  });

  group('AppSettingsAdapter', () {
    test('typeId is 1', () {
      expect(AppSettingsAdapter().typeId, 1);
    });
  });
}
