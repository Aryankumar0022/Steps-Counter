import 'dart:async';
import 'dart:io';

import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../domain/sensor_reading.dart';
import 'motion_validator.dart';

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

  Stream<SensorReading> get readings => _readings.stream;

  Future<void> start() async {
    if (Platform.isAndroid) {
      final permission = await Permission.activityRecognition.request();
      if (!permission.isGranted) {
        _readings.addError(
          StateError('Activity recognition permission was not granted.'),
        );
        return;
      }
    }
    _accelerometerSubscription ??= userAccelerometerEventStream().listen(
      (event) => _validator.recordAcceleration(
        event.x,
        event.y,
        event.z,
        DateTime.now(),
      ),
    );
    _gyroscopeSubscription ??= gyroscopeEventStream().listen(
      (event) =>
          _validator.recordGyroscope(event.x, event.y, event.z, DateTime.now()),
    );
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
      onError: _readings.addError,
    );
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
