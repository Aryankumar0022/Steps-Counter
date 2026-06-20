import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:steptrack/database/models/app_settings.dart';
import 'package:steptrack/database/models/daily_step_record.dart';
import 'package:steptrack/database/step_store.dart';
import 'package:steptrack/features/home/data/pedometer_step_repository.dart';
import 'package:steptrack/features/sensors/data/pedometer_sensor.dart';
import 'package:steptrack/features/sensors/domain/sensor_reading.dart';

// ── Fakes ──────────────────────────────────────────────────────────────

class FakeStepStore implements StepStore {
  final Map<String, DailyStepRecord> records = {};
  AppSettings _settings = AppSettings.defaults();
  final _settingsController = StreamController<AppSettings>.broadcast();

  @override
  Future<DailyStepRecord> today([DateTime? clock]) async {
    final now = clock ?? DateTime.now();
    final key = _dayKey(now);
    return records[key] ??
        DailyStepRecord(
          day: DateTime(now.year, now.month, now.day),
          steps: 0,
          updatedAt: now,
          isPaused: false,
        );
  }

  @override
  Future<void> saveRecord(DailyStepRecord record) async {
    records[_dayKey(record.day)] = record;
  }

  @override
  Future<List<DailyStepRecord>> history(DateTime from, DateTime to) async {
    final start = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day);
    return records.values
        .where((r) => !r.day.isBefore(start) && !r.day.isAfter(end))
        .toList()
      ..sort((a, b) => a.day.compareTo(b.day));
  }

  @override
  Future<AppSettings> settings() async => _settings;

  @override
  Stream<AppSettings> get settingsChanges => _settingsController.stream;

  @override
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
    _settingsController.add(settings);
  }

  String _dayKey(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

  void dispose() => _settingsController.close();
}

class FakePedometerSensor implements PedometerSensor {
  final _readingsController = StreamController<SensorReading>.broadcast();

  @override
  Stream<SensorReading> get readings => _readingsController.stream;

  @override
  bool get isFallbackMode => false;

  @override
  Future<void> start() async {}

  @override
  Future<void> dispose() async {
    await _readingsController.close();
  }

  void emit(SensorReading reading) => _readingsController.add(reading);
}

// ── Tests ──────────────────────────────────────────────────────────────

void main() {
  late FakeStepStore store;
  late FakePedometerSensor sensor;
  late DateTime clock;

  setUp(() {
    store = FakeStepStore();
    sensor = FakePedometerSensor();
    clock = DateTime(2026, 6, 19, 10, 0, 0);
  });

  tearDown(() {
    store.dispose();
  });

  PedometerStepRepository createRepository() => PedometerStepRepository(
    store: store,
    sensor: sensor,
    clock: () => clock,
  );

  group('start', () {
    test('loads initial state from store', () async {
      final repo = createRepository();
      final state = await repo.start();
      expect(state.steps, 0);
      expect(state.isLoading, isFalse);
      expect(state.status, 'Ready');
      await repo.dispose();
    });

    test('restores paused state from store', () async {
      await store.saveRecord(DailyStepRecord(
        day: DateTime(2026, 6, 19),
        steps: 500,
        updatedAt: clock,
        isPaused: true,
      ));
      final repo = createRepository();
      final state = await repo.start();
      expect(state.isPaused, isTrue);
      expect(state.steps, 500);
      expect(state.status, 'Paused');
      await repo.dispose();
    });
  });

  group('step counting', () {
    test('increments steps from sensor deltas', () async {
      final repo = createRepository();
      await repo.start();

      final states = <int>[];
      repo.states.listen((state) => states.add(state.steps));

      // First reading establishes baseline
      sensor.emit(SensorReading(
        totalSteps: 100,
        recordedAt: clock,
        motionValidated: true,
        activity: 'walking',
      ));

      await Future.delayed(Duration.zero);

      // Second reading adds 50 steps
      sensor.emit(SensorReading(
        totalSteps: 150,
        recordedAt: clock,
        motionValidated: true,
        activity: 'walking',
      ));

      await Future.delayed(Duration.zero);
      expect(states.last, 50);
      await repo.dispose();
    });

    test('ignores negative sensor deltas (reboot recovery)', () async {
      final repo = createRepository();
      await repo.start();

      final states = <int>[];
      repo.states.listen((state) => states.add(state.steps));

      sensor.emit(SensorReading(
        totalSteps: 1000,
        recordedAt: clock,
        motionValidated: true,
        activity: 'walking',
      ));
      await Future.delayed(Duration.zero);

      // Sensor resets to lower value (reboot)
      sensor.emit(SensorReading(
        totalSteps: 5,
        recordedAt: clock,
        motionValidated: true,
        activity: 'walking',
      ));
      await Future.delayed(Duration.zero);

      // Should not have added any steps
      expect(states.every((s) => s == 0), isTrue);
      await repo.dispose();
    });

    test('ignores steps when motion is not validated', () async {
      final repo = createRepository();
      await repo.start();

      final states = <int>[];
      repo.states.listen((state) => states.add(state.steps));

      sensor.emit(SensorReading(
        totalSteps: 100,
        recordedAt: clock,
        motionValidated: true,
        activity: 'unknown',
      ));
      await Future.delayed(Duration.zero);

      sensor.emit(SensorReading(
        totalSteps: 200,
        recordedAt: clock,
        motionValidated: false,
        activity: 'unknown',
      ));
      await Future.delayed(Duration.zero);

      // Steps should remain 0 because second reading was not validated
      expect(states.every((s) => s == 0), isTrue);
      await repo.dispose();
    });
  });

  group('pause / resume', () {
    test('ignores sensor increments while paused', () async {
      final repo = createRepository();
      await repo.start();

      final states = <int>[];
      repo.states.listen((state) => states.add(state.steps));

      sensor.emit(SensorReading(
        totalSteps: 100,
        recordedAt: clock,
        motionValidated: true,
        activity: 'walking',
      ));
      await Future.delayed(Duration.zero);

      await repo.pause();

      sensor.emit(SensorReading(
        totalSteps: 200,
        recordedAt: clock,
        motionValidated: true,
        activity: 'walking',
      ));
      await Future.delayed(Duration.zero);

      // Should not have increased from 0
      final stepValues = states.where((s) => s > 0);
      expect(stepValues, isEmpty);
      await repo.dispose();
    });

    test('resumes counting after resume', () async {
      final repo = createRepository();
      await repo.start();

      final states = <int>[];
      repo.states.listen((state) => states.add(state.steps));

      sensor.emit(SensorReading(
        totalSteps: 100,
        recordedAt: clock,
        motionValidated: true,
        activity: 'walking',
      ));
      await Future.delayed(Duration.zero);

      await repo.pause();
      sensor.emit(SensorReading(
        totalSteps: 200,
        recordedAt: clock,
        motionValidated: true,
        activity: 'walking',
      ));
      await Future.delayed(Duration.zero);

      await repo.resume();
      sensor.emit(SensorReading(
        totalSteps: 250,
        recordedAt: clock,
        motionValidated: true,
        activity: 'walking',
      ));
      await Future.delayed(Duration.zero);

      // After resume, delta from 200→250 = 50
      expect(states.last, 50);
      await repo.dispose();
    });
  });

  group('daily rollover', () {
    test('resets steps at midnight and stores previous day', () async {
      final repo = createRepository();
      await repo.start();

      final states = <int>[];
      repo.states.listen((state) => states.add(state.steps));

      sensor.emit(SensorReading(
        totalSteps: 100,
        recordedAt: clock,
        motionValidated: true,
        activity: 'walking',
      ));
      await Future.delayed(Duration.zero);

      sensor.emit(SensorReading(
        totalSteps: 200,
        recordedAt: clock,
        motionValidated: true,
        activity: 'walking',
      ));
      await Future.delayed(Duration.zero);

      // Advance clock to next day
      clock = DateTime(2026, 6, 20, 0, 5, 0);
      sensor.emit(SensorReading(
        totalSteps: 250,
        recordedAt: clock,
        motionValidated: true,
        activity: 'walking',
      ));
      await Future.delayed(Duration.zero);

      // Steps should reset to 0 for the new day
      expect(states.last, 0);

      // Previous day record should be persisted
      final history = await store.history(
        DateTime(2026, 6, 19),
        DateTime(2026, 6, 19),
      );
      expect(history, isNotEmpty);
      expect(history.first.steps, 100);
      await repo.dispose();
    });
  });
}
