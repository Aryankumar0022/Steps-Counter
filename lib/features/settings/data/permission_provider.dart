import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import 'permission_service.dart';

/// Holds the live permission state for the UI.
class PermissionState {
  const PermissionState({
    required this.activityRecognition,
    required this.notification,
    required this.isLoading,
  });

  factory PermissionState.initial() => const PermissionState(
        activityRecognition: PermissionStatus.denied,
        notification: PermissionStatus.denied,
        isLoading: true,
      );

  final PermissionStatus activityRecognition;
  final PermissionStatus notification;
  final bool isLoading;

  bool get allGranted =>
      activityRecognition.isGranted && notification.isGranted;

  bool get stepsPermissionGranted => activityRecognition.isGranted;

  bool get anyPermanentlyDenied =>
      activityRecognition.isPermanentlyDenied ||
      notification.isPermanentlyDenied;

  PermissionState copyWith({
    PermissionStatus? activityRecognition,
    PermissionStatus? notification,
    bool? isLoading,
  }) =>
      PermissionState(
        activityRecognition: activityRecognition ?? this.activityRecognition,
        notification: notification ?? this.notification,
        isLoading: isLoading ?? this.isLoading,
      );
}

/// Manages permission state and exposes actions to the UI.
class PermissionController extends StateNotifier<PermissionState> {
  PermissionController(this._service) : super(PermissionState.initial()) {
    refresh();
  }

  final PermissionService _service;

  /// Re-reads the permission state from the OS.  Call after the app resumes
  /// from background (the user may have toggled permissions in system settings).
  Future<void> refresh() async {
    state = state.copyWith(isLoading: true);
    final status = await _service.checkStatus();
    state = PermissionState(
      activityRecognition: status.activityRecognition,
      notification: status.notification,
      isLoading: false,
    );
  }

  /// Requests every required permission via the OS dialog.
  Future<void> requestAll() async {
    state = state.copyWith(isLoading: true);
    final status = await _service.requestAll();
    state = PermissionState(
      activityRecognition: status.activityRecognition,
      notification: status.notification,
      isLoading: false,
    );
  }

  /// Opens the system app-settings page so the user can change permissions
  /// that were permanently denied.
  Future<void> openSettings() => _service.openSettings();
}
