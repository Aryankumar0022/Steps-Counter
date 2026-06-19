import 'package:hive/hive.dart';

class DailyStepRecord {
  const DailyStepRecord({
    required this.day,
    required this.steps,
    required this.updatedAt,
    required this.isPaused,
    this.lastSensorTotal,
  });

  final DateTime day;
  final int steps;
  final DateTime updatedAt;
  final bool isPaused;
  final int? lastSensorTotal;

  DailyStepRecord copyWith({
    int? steps,
    DateTime? updatedAt,
    bool? isPaused,
    int? lastSensorTotal,
  }) => DailyStepRecord(
    day: day,
    steps: steps ?? this.steps,
    updatedAt: updatedAt ?? this.updatedAt,
    isPaused: isPaused ?? this.isPaused,
    lastSensorTotal: lastSensorTotal ?? this.lastSensorTotal,
  );
}

class DailyStepRecordAdapter extends TypeAdapter<DailyStepRecord> {
  @override
  final int typeId = 0;

  @override
  DailyStepRecord read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (var index = 0; index < reader.readByte(); index++)
        reader.readByte(): reader.read(),
    };
    return DailyStepRecord(
      day: fields[0] as DateTime,
      steps: fields[1] as int,
      updatedAt: fields[2] as DateTime,
      isPaused: fields[4] as bool? ?? false,
      lastSensorTotal: fields[3] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, DailyStepRecord value) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(value.day)
      ..writeByte(1)
      ..write(value.steps)
      ..writeByte(2)
      ..write(value.updatedAt)
      ..writeByte(3)
      ..write(value.lastSensorTotal)
      ..writeByte(4)
      ..write(value.isPaused);
  }
}
