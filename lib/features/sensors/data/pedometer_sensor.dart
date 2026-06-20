import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../domain/sensor_reading.dart';
import 'motion_validator.dart';

/// Emits [SensorReading] events from the best available source.
///
/// 1. Tries the hardware step-counter ([Pedometer.stepCountStream]).
/// 2. If the hardware sensor is missing **or** the ACTIVITY_RECOGNITION
///    permission is denied, falls back to accelerometer-based peak-detection.
///
/// The fallback works on every Android version from 8 (API 26) onwards because
/// the accelerometer requires no runtime permission.
class PedometerSensor {
  PedometerSensor({MotionValidator? validator})
      : _validator = validator ?? MotionValidator();

  final MotionValidator _validator;
  final _readings = StreamController<SensorReading>.broadcast();
  StreamSubscription<StepCount>? _stepsSubscription;
  StreamSubscription<PedestrianStatus>? _statusSubscription;
  StreamSubscription<UserAccelerometerEvent>? _accelerometerSubscription;
  StreamSubscription<GyroscopeEvent>? _gyroscopeSubscription;
  String _activity = 'unknown';

  // ── Accelerometer fallback fields ──────────────────────────────────────
  bool _usingFallback = false;
  int _fallbackStepCount = 0;
  double _filteredMagnitude = 0;
  bool _aboveThreshold = false;
  DateTime _lastFallbackStepAt = DateTime(2000);

  /// Minimum acceleration magnitude (m/s², gravity-subtracted) that counts as
  /// a step impact.  Tuned for walking; running produces higher values.
  static const double _stepThreshold = 1.2;

  /// The magnitude must fall back below this before a new step is recognised
  /// (prevents double-counting a single footfall).
  static const double _stepHysteresis = 0.7;

  /// Shortest allowed interval between two consecutive steps (250 ms ≈ sprinting).
  static const int _minStepIntervalMs = 250;

  /// Whether the sensor is using the accelerometer fallback instead of the
  /// hardware step counter.
  bool get isFallbackMode => _usingFallback;

  Stream<SensorReading> get readings => _readings.stream;

  Future<void> start() async {
    // Request ACTIVITY_RECOGNITION at runtime.
    // • Android 8–9 (API 26–28): auto-granted (permission did not exist yet).
    // • Android 10+ (API 29+): shows the OS permission dialog.
    if (Platform.isAndroid) {
      final permission = await Permission.activityRecognition.request();
      if (!permission.isGranted) {
        // Permission denied — use accelerometer-based step detection instead.
        _activateFallback();
        return;
      }
    }

    _startMotionSensors();
    _startPedometer();
  }

  // ── Internal helpers ───────────────────────────────────────────────────

  void _startMotionSensors() {
    _accelerometerSubscription ??= userAccelerometerEventStream().listen(
      (event) {
        final now = DateTime.now();
        _validator.recordAcceleration(event.x, event.y, event.z, now);
        if (_usingFallback) {
          _detectStep(event.x, event.y, event.z, now);
        }
      },
    );
    _gyroscopeSubscription ??= gyroscopeEventStream().listen(
      (event) => _validator.recordGyroscope(
        event.x,
        event.y,
        event.z,
        DateTime.now(),
      ),
    );
  }

  void _startPedometer() {
    _statusSubscription ??= Pedometer.pedestrianStatusStream.listen(
      (event) => _activity = event.status,
      onError: (_) => _activity = 'unknown',
    );
    _stepsSubscription ??= Pedometer.stepCountStream.listen(
      (event) => _readings.add(
        SensorReading(
          totalSteps: event.steps,
          recordedAt: event.timeStamp,
          motionValidated: _validator.accepts(event.timeStamp),
          activity: _activity,
        ),
      ),
      onError: (_) {
        // Hardware step-counter sensor not available on this device —
        // switch to accelerometer-based detection.
        _activateFallback();
      },
    );
  }

  /// Activates accelerometer-based step counting.  Safe to call more than
  /// once (subsequent calls are no-ops).
  void _activateFallback() {
    if (_usingFallback) return;
    _usingFallback = true;
    _activity = 'unknown';
    _startMotionSensors();
  }

  /// Simple peak-detection on the gravity-subtracted acceleration magnitude.
  ///
  /// Algorithm:
  /// 1. Compute `|a| = √(x² + y² + z²)` (gravity already removed by the
  ///    user-accelerometer stream).
  /// 2. Smooth with an exponential moving average (α = 0.3).
  /// 3. When the smoothed value crosses [_stepThreshold] from below → one step.
  /// 4. Wait until it drops below [_stepHysteresis] before counting the next.
  /// 5. Enforce a minimum interval of [_minStepIntervalMs] between steps.
  void _detectStep(double x, double y, double z, DateTime at) {
    final magnitude = math.sqrt(x * x + y * y + z * z);
    _filteredMagnitude = _filteredMagnitude * 0.7 + magnitude * 0.3;

    if (_filteredMagnitude > _stepThreshold && !_aboveThreshold) {
      _aboveThreshold = true;
      final elapsed = at.difference(_lastFallbackStepAt).inMilliseconds;
      if (elapsed >= _minStepIntervalMs) {
        _fallbackStepCount++;
        _lastFallbackStepAt = at;
        _readings.add(SensorReading(
          totalSteps: _fallbackStepCount,
          recordedAt: at,
          motionValidated: true,
          activity: 'walking',
        ));
      }
    } else if (_filteredMagnitude < _stepHysteresis) {
      _aboveThreshold = false;
    }
  }

  Future<void> dispose() async {
    await Future.wait([
      _stepsSubscription?.cancel() ?? Future<void>.value(),
      _statusSubscription?.cancel() ?? Future<void>.value(),
      _accelerometerSubscription?.cancel() ?? Future<void>.value(),
      _gyroscopeSubscription?.cancel() ?? Future<void>.value(),
    ]);
    await _readings.close();
  }
}
