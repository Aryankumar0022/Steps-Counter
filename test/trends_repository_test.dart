
import 'package:flutter_test/flutter_test.dart';
import 'package:steptrack/database/models/app_settings.dart';
import 'package:steptrack/database/models/daily_step_record.dart';
import 'package:steptrack/database/step_store.dart';
import 'package:steptrack/features/trends/data/trends_repository.dart';
import 'package:steptrack/features/trends/domain/trend_range.dart';

// ── Fake ───────────────────────────────────────────────────────────────

class FakeStepStore implements StepStore {
  final List<DailyStepRecord> _records;
  FakeStepStore(this._records);

  @override
  Future<List<DailyStepRecord>> history(DateTime from, DateTime to) async {
    final start = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day);
    return _records
        .where((r) => !r.day.isBefore(start) && !r.day.isAfter(end))
        .toList()
      ..sort((a, b) => a.day.compareTo(b.day));
  }

  @override
  Future<DailyStepRecord> today([DateTime? clock]) async =>
      throw UnimplementedError();

  @override
  Future<void> saveRecord(DailyStepRecord record) async =>
      throw UnimplementedError();

  @override
  Future<AppSettings> settings() async => throw UnimplementedError();

  @override
  Stream<AppSettings> get settingsChanges => const Stream.empty();

  @override
  Future<void> saveSettings(AppSettings settings) async =>
      throw UnimplementedError();
}

// ── Tests ──────────────────────────────────────────────────────────────

void main() {
  DailyStepRecord createRecord(DateTime day, int steps) => DailyStepRecord(
    day: day,
    steps: steps,
    updatedAt: day,
    isPaused: false,
  );

  group('TrendsRepository', () {
    test('week range returns last 7 days of records', () async {
      final today = DateTime.now();
      final todayOnly = DateTime(today.year, today.month, today.day);
      final records = [
        for (var i = 0; i < 10; i++)
          createRecord(todayOnly.subtract(Duration(days: i)), 1000 + i * 100),
      ];

      final store = FakeStepStore(records);
      final repo = TrendsRepository(store);
      final result = await repo.history(TrendRange.week);

      expect(result.length, 7);
      // All results should be within the last 7 days
      for (final record in result) {
        expect(
          record.day.isAfter(todayOnly.subtract(const Duration(days: 7))),
          isTrue,
        );
      }
    });

    test('month range returns last 30 days of records', () async {
      final today = DateTime.now();
      final todayOnly = DateTime(today.year, today.month, today.day);
      final records = [
        for (var i = 0; i < 35; i++)
          createRecord(todayOnly.subtract(Duration(days: i)), 500 + i),
      ];

      final store = FakeStepStore(records);
      final repo = TrendsRepository(store);
      final result = await repo.history(TrendRange.month);

      expect(result.length, 30);
    });

    test('today range returns at most 1 record', () async {
      final today = DateTime.now();
      final todayOnly = DateTime(today.year, today.month, today.day);
      final records = [
        createRecord(todayOnly, 3000),
        createRecord(todayOnly.subtract(const Duration(days: 1)), 2000),
      ];

      final store = FakeStepStore(records);
      final repo = TrendsRepository(store);
      final result = await repo.history(TrendRange.today);

      expect(result.length, 1);
      expect(result.first.steps, 3000);
    });

    test('returns empty list when no records exist in range', () async {
      final store = FakeStepStore([]);
      final repo = TrendsRepository(store);
      final result = await repo.history(TrendRange.week);

      expect(result, isEmpty);
    });

    test('results are sorted by day ascending', () async {
      final today = DateTime.now();
      final todayOnly = DateTime(today.year, today.month, today.day);
      final records = [
        createRecord(todayOnly, 100),
        createRecord(todayOnly.subtract(const Duration(days: 3)), 300),
        createRecord(todayOnly.subtract(const Duration(days: 1)), 200),
      ];

      final store = FakeStepStore(records);
      final repo = TrendsRepository(store);
      final result = await repo.history(TrendRange.week);

      for (var i = 1; i < result.length; i++) {
        expect(result[i].day.isAfter(result[i - 1].day), isTrue);
      }
    });
  });
}
