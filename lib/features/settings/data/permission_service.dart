import 'dart:io';

import 'package:permission_handler/permission_handler.dart';

/// Snapshot of all permissions the app needs at runtime.
class SensorPermissionStatus {
  const SensorPermissionStatus({
    required this.activityRecognition,
    required this.notification,
  });

  factory SensorPermissionStatus.allGranted() => const SensorPermissionStatus(
        activityRecognition: PermissionStatus.granted,
        notification: PermissionStatus.granted,
      );

  final PermissionStatus activityRecognition;
  final PermissionStatus notification;

  bool get stepsPermissionGranted => activityRecognition.isGranted;

  bool get allGranted =>
      activityRecognition.isGranted && notification.isGranted;

  bool get anyPermanentlyDenied =>
      activityRecognition.isPermanentlyDenied ||
      notification.isPermanentlyDenied;
}

/// Checks and requests runtime permissions needed by StepTrack.
///
/// Android version handling (done automatically by [permission_handler]):
///   • Android 8–9 (API 26–28): [activityRecognition] → auto-granted
///     (the runtime permission only exists from API 29).
///   • Android 8–12 (API 26–32): [notification] → auto-granted
///     (POST_NOTIFICATIONS only exists from API 33).
///   • Android 10+ (API 29+): [activityRecognition] needs a runtime prompt.
///   • Android 13+ (API 33+): [notification] needs a runtime prompt.
class PermissionService {
  /// Returns the live status of every required permission.
  Future<SensorPermissionStatus> checkStatus() async {
    if (!Platform.isAndroid && !Platform.isIOS) {
      return SensorPermissionStatus.allGranted();
    }
    final results = await Future.wait([
      Permission.activityRecognition.status,
      Permission.notification.status,
    ]);
    return SensorPermissionStatus(
      activityRecognition: results[0],
      notification: results[1],
    );
  }

  /// Requests every permission that hasn't been granted yet.
  Future<SensorPermissionStatus> requestAll() async {
    if (!Platform.isAndroid && !Platform.isIOS) {
      return SensorPermissionStatus.allGranted();
    }
    final results = await [
      Permission.activityRecognition,
      Permission.notification,
    ].request();
    return SensorPermissionStatus(
      activityRecognition:
          results[Permission.activityRecognition] ?? PermissionStatus.denied,
      notification:
          results[Permission.notification] ?? PermissionStatus.denied,
    );
  }

  /// Opens the OS app-settings page (for permanently denied permissions).
  Future<bool> openSettings() => openAppSettings();
}
