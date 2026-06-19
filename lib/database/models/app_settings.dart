import 'package:hive/hive.dart';

import '../../core/constants/app_constants.dart';

enum AppThemeMode { system, light, dark }

enum DistanceUnit {
  kilometers('km'),
  miles('mi');

  const DistanceUnit(this.label);
  final String label;
}

class AppSettings {
  const AppSettings({
    required this.themeMode,
    required this.distanceUnit,
    required this.dailyGoal,
    required this.reminderEnabled,
    required this.reminderHour,
    required this.reminderMinute,
    required this.stepLengthMetres,
    required this.weightFactor,
  });

  factory AppSettings.defaults() => const AppSettings(
    themeMode: AppThemeMode.system,
    distanceUnit: DistanceUnit.kilometers,
    dailyGoal: AppConstants.defaultDailyGoal,
    reminderEnabled: false,
    reminderHour: 18,
    reminderMinute: 0,
    stepLengthMetres: AppConstants.defaultStepLengthMetres,
    weightFactor: AppConstants.defaultWeightFactor,
  );

  final AppThemeMode themeMode;
  final DistanceUnit distanceUnit;
  final int dailyGoal;
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;
  final double stepLengthMetres;
  final double weightFactor;

  AppSettings copyWith({
    AppThemeMode? themeMode,
    DistanceUnit? distanceUnit,
    int? dailyGoal,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    double? stepLengthMetres,
    double? weightFactor,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    distanceUnit: distanceUnit ?? this.distanceUnit,
    dailyGoal: dailyGoal ?? this.dailyGoal,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    reminderHour: reminderHour ?? this.reminderHour,
    reminderMinute: reminderMinute ?? this.reminderMinute,
    stepLengthMetres: stepLengthMetres ?? this.stepLengthMetres,
    weightFactor: weightFactor ?? this.weightFactor,
  );
}

class AppSettingsAdapter extends TypeAdapter<AppSettings> {
  @override
  final int typeId = 1;

  @override
  AppSettings read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (var index = 0; index < reader.readByte(); index++)
        reader.readByte(): reader.read(),
    };
    return AppSettings(
      themeMode: AppThemeMode.values[fields[0] as int],
      distanceUnit: DistanceUnit.values[fields[1] as int],
      dailyGoal: fields[2] as int,
      reminderEnabled: fields[3] as bool,
      reminderHour: fields[4] as int,
      reminderMinute: fields[5] as int,
      stepLengthMetres: fields[6] as double,
      weightFactor: fields[7] as double,
    );
  }

  @override
  void write(BinaryWriter writer, AppSettings value) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(value.themeMode.index)
      ..writeByte(1)
      ..write(value.distanceUnit.index)
      ..writeByte(2)
      ..write(value.dailyGoal)
      ..writeByte(3)
      ..write(value.reminderEnabled)
      ..writeByte(4)
      ..write(value.reminderHour)
      ..writeByte(5)
      ..write(value.reminderMinute)
      ..writeByte(6)
      ..write(value.stepLengthMetres)
      ..writeByte(7)
      ..write(value.weightFactor);
  }
}
