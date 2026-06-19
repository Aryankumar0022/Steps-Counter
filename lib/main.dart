import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app_shell.dart';
import 'app/providers.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'database/models/app_settings.dart';
import 'database/step_store.dart';
import 'features/notifications/data/daily_reminder_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await StepStore.open();
  final reminders = DailyReminderService();
  await reminders.initialize();
  runApp(
    ProviderScope(
      overrides: [
        stepStoreProvider.overrideWithValue(store),
        reminderServiceProvider.overrideWithValue(reminders),
      ],
      child: const StepTrackApp(),
    ),
  );
}

class StepTrackApp extends ConsumerWidget {
  const StepTrackApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode =
        ref.watch(settingsControllerProvider).valueOrNull?.themeMode ??
        AppThemeMode.system;
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: switch (mode) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      },
      supportedLocales: const [Locale('en')],
      home: const AppShell(),
    );
  }
}
