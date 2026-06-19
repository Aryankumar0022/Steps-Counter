import 'dart:async';

import '../../../database/models/daily_step_record.dart';
import '../../../database/step_store.dart';
import '../../sensors/data/pedometer_sensor.dart';
import '../../sensors/domain/sensor_reading.dart';
import '../domain/step_repository.dart';
import '../domain/step_state.dart';

class PedometerStepRepository implements StepRepository {
  PedometerStepRepository({
    required StepStore store,
    required PedometerSensor sensor,
    DateTime Function()? clock,
  }) : _store = store,
       _sensor = sensor,
       _clock = clock ?? DateTime.now;

  final StepStore _store;
  final PedometerSensor _sensor;
  final DateTime Function() _clock;
  final _states = StreamController<StepState>.broadcast();
  StreamSubscription<SensorReading>? _sensorSubscription;
  StreamSubscription? _settingsSubscription;
  StepState _state = StepState.initial();
  DailyStepRecord? _record;
  int? _lastSensorTotal;
  bool _started = false;

  @override
  Stream<StepState> get states => _states.stream;

  @override
  Future<StepState> start() async {
    if (_started) return _state;
    _started = true;
    _record = await _store.today(_clock());
    _lastSensorTotal = _record!.lastSensorTotal;
    final settings = await _store.settings();
    _state = _state.copyWith(
      day: _record!.day,
      steps: _record!.steps,
      goal: settings.dailyGoal,
      isPaused: _record!.isPaused,
      isLoading: false,
      status: _record!.isPaused ? 'Paused' : 'Ready',
    );
    _emit();
    _settingsSubscription = _store.settingsChanges.listen((settings) {
      _state = _state.copyWith(goal: settings.dailyGoal);
      _emit();
    });
    _sensorSubscription = _sensor.readings.listen(
      _onReading,
      onError: (_) {
        _state = _state.copyWith(
          sensorAvailable: false,
          status: 'Step sensor unavailable',
        );
        _emit();
      },
    );
    await _sensor.start();
    return _state;
  }

  @override
  Future<void> pause() async {
    _record = _record!.copyWith(isPaused: true, updatedAt: _clock());
    await _store.saveRecord(_record!);
    _state = _state.copyWith(isPaused: true, status: 'Paused');
    _emit();
  }

  @override
  Future<void> resume() async {
    _record = _record!.copyWith(isPaused: false, updatedAt: _clock());
    await _store.saveRecord(_record!);
    _state = _state.copyWith(isPaused: false, status: 'Ready');
    _emit();
  }

  Future<void> _onReading(SensorReading reading) async {
    await _rollOverIfNeeded(reading.totalSteps);
    final previousTotal = _lastSensorTotal;
    _lastSensorTotal = reading.totalSteps;

    if (previousTotal == null) {
      await _saveSensorTotal();
      return;
    }
    final increment = reading.totalSteps - previousTotal;
    if (increment <= 0) {
      // Sensor totals reset after reboot or a hardware service restart.
      await _saveSensorTotal();
      return;
    }
    if (_state.isPaused || !reading.motionValidated) {
      await _saveSensorTotal();
      return;
    }

    _record = _record!.copyWith(
      steps: _record!.steps + increment,
      updatedAt: _clock(),
      lastSensorTotal: reading.totalSteps,
    );
    _state = _state.copyWith(
      steps: _record!.steps,
      sensorAvailable: true,
      status: reading.activity == 'walking' ? 'Walking' : 'Tracking',
    );
    await _store.saveRecord(_record!);
    _emit();
  }

  Future<void> _rollOverIfNeeded(int currentSensorTotal) async {
    final now = _clock();
    final isAnotherDay = _record == null || !_sameDay(_record!.day, now);
    if (!isAnotherDay) return;
    _record = DailyStepRecord(
      day: DateTime(now.year, now.month, now.day),
      steps: 0,
      updatedAt: now,
      isPaused: false,
      lastSensorTotal: currentSensorTotal,
    );
    _lastSensorTotal = currentSensorTotal;
    _state = _state.copyWith(day: _record!.day, steps: 0);
    await _store.saveRecord(_record!);
    _emit();
  }

  Future<void> _saveSensorTotal() async {
    _record = _record!.copyWith(
      updatedAt: _clock(),
      lastSensorTotal: _lastSensorTotal,
    );
    await _store.saveRecord(_record!);
  }

  void _emit() {
    if (!_states.isClosed) _states.add(_state);
  }

  bool _sameDay(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;

  @override
  Future<void> dispose() async {
    await _sensorSubscription?.cancel();
    await _settingsSubscription?.cancel();
    await _sensor.dispose();
    await _states.close();
  }
}
