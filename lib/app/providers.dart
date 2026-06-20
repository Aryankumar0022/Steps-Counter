import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/step_store.dart';
import '../database/models/app_settings.dart';
import '../features/home/data/pedometer_step_repository.dart';
import '../features/home/domain/step_repository.dart';
import '../features/home/domain/step_state.dart';
import '../features/home/presentation/home_controller.dart';
import '../features/notifications/data/daily_reminder_service.dart';
import '../features/sensors/data/pedometer_sensor.dart';
import '../features/settings/data/permission_provider.dart';
import '../features/settings/data/permission_service.dart';
import '../features/settings/data/settings_repository.dart';
import '../features/settings/presentation/settings_controller.dart';
import '../features/trends/data/trends_repository.dart';
import '../features/trends/domain/trend_range.dart';
import '../database/models/daily_step_record.dart';

final stepStoreProvider = Provider<StepStore>(
  (ref) => throw UnimplementedError(),
);

final reminderServiceProvider = Provider<DailyReminderService>(
  (ref) => throw UnimplementedError(),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(
    ref.watch(stepStoreProvider),
    ref.watch(reminderServiceProvider),
  ),
);

final stepRepositoryProvider = Provider<StepRepository>(
  (ref) => PedometerStepRepository(
    store: ref.watch(stepStoreProvider),
    sensor: PedometerSensor(),
  ),
);

final homeControllerProvider = StateNotifierProvider<HomeController, StepState>(
  (ref) => HomeController(ref.watch(stepRepositoryProvider)),
);

final settingsControllerProvider =
    StateNotifierProvider<SettingsController, AsyncValue<AppSettings>>(
      (ref) => SettingsController(ref.watch(settingsRepositoryProvider)),
    );

final trendsRepositoryProvider = Provider<TrendsRepository>(
  (ref) => TrendsRepository(ref.watch(stepStoreProvider)),
);

final selectedTrendRangeProvider = StateProvider((ref) => TrendRange.week);

final trendRecordsProvider =
    FutureProvider.family<List<DailyStepRecord>, TrendRange>(
      (ref, range) => ref.watch(trendsRepositoryProvider).history(range),
    );

// ── Permissions ──────────────────────────────────────────────────────────

final permissionServiceProvider = Provider<PermissionService>(
  (ref) => PermissionService(),
);

final permissionControllerProvider =
    StateNotifierProvider<PermissionController, PermissionState>(
      (ref) => PermissionController(ref.watch(permissionServiceProvider)),
    );

