import 'package:flutter_test/flutter_test.dart';
import 'package:steptrack/database/models/daily_step_record.dart';

void main() {
  group('DailyStepRecord', () {
    final day = DateTime(2026, 6, 19);
    final updatedAt = DateTime(2026, 6, 19, 14, 30);

    test('copyWith preserves unchanged fields', () {
      final record = DailyStepRecord(
        day: day,
        steps: 5000,
        updatedAt: updatedAt,
        isPaused: false,
        lastSensorTotal: 123456,
      );
      final updated = record.copyWith(steps: 6000);
      expect(updated.steps, 6000);
      expect(updated.day, day);
      expect(updated.isPaused, isFalse);
      expect(updated.lastSensorTotal, 123456);
    });

    test('copyWith replaces all specified fields', () {
      final record = DailyStepRecord(
        day: day,
        steps: 5000,
        updatedAt: updatedAt,
        isPaused: false,
      );
      final later = updatedAt.add(const Duration(minutes: 10));
      final updated = record.copyWith(
        steps: 7500,
        updatedAt: later,
        isPaused: true,
        lastSensorTotal: 999,
      );
      expect(updated.steps, 7500);
      expect(updated.updatedAt, later);
      expect(updated.isPaused, isTrue);
      expect(updated.lastSensorTotal, 999);
    });

    test('day is immutable across copies', () {
      final record = DailyStepRecord(
        day: day,
        steps: 100,
        updatedAt: updatedAt,
        isPaused: false,
      );
      final updated = record.copyWith(steps: 200);
      expect(updated.day, record.day);
    });

    test('lastSensorTotal defaults to null', () {
      final record = DailyStepRecord(
        day: day,
        steps: 0,
        updatedAt: updatedAt,
        isPaused: false,
      );
      expect(record.lastSensorTotal, isNull);
    });
  });

  group('DailyStepRecordAdapter', () {
    test('typeId is 0', () {
      expect(DailyStepRecordAdapter().typeId, 0);
    });
  });
}
