import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../app/providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/section_title.dart';
import '../../../core/widgets/settings_tile.dart';
import '../../../database/models/app_settings.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    return SafeArea(
      child: settings.when(
        data: (value) => _SettingsContent(settings: value),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) =>
            const Center(child: Text('Settings are unavailable.')),
      ),
    );
  }
}

class _SettingsContent extends ConsumerWidget {
  const _SettingsContent({required this.settings});
  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
    children: [
      Text('Settings', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 28),
      // ── Permissions section (at the top for visibility) ──
      const SectionTitle('Permissions'),
      const SizedBox(height: 8),
      const _PermissionsSection(),
      const SizedBox(height: 24),
      // ── Appearance ──
      const SectionTitle('Appearance'),
      const SizedBox(height: 8),
      Card(
        child: SettingsTile(
          icon: Icons.brightness_6_outlined,
          title: 'Theme',
          subtitle: _themeName(settings.themeMode),
          trailing: DropdownButton<AppThemeMode>(
            value: settings.themeMode,
            underline: const SizedBox.shrink(),
            items: AppThemeMode.values
                .map(
                  (mode) => DropdownMenuItem(
                    value: mode,
                    child: Text(_themeName(mode)),
                  ),
                )
                .toList(),
            onChanged: (mode) {
              if (mode == null) return;
              ref
                  .read(settingsControllerProvider.notifier)
                  .update((value) => value.copyWith(themeMode: mode));
            },
          ),
        ),
      ),
      const SizedBox(height: 24),
      const SectionTitle('Activity'),
      const SizedBox(height: 8),
      Card(
        child: Column(
          children: [
            SettingsTile(
              icon: Icons.flag_outlined,
              title: 'Daily goal',
              subtitle: '${AppFormatters.steps(settings.dailyGoal)} steps',
              onTap: () => _chooseGoal(context, ref, settings),
            ),
            const Divider(height: 1),
            SettingsTile(
              icon: Icons.straighten_outlined,
              title: 'Distance unit',
              subtitle: settings.distanceUnit == DistanceUnit.kilometers
                  ? 'Kilometres'
                  : 'Miles',
              trailing: DropdownButton<DistanceUnit>(
                value: settings.distanceUnit,
                underline: const SizedBox.shrink(),
                items: DistanceUnit.values
                    .map(
                      (unit) => DropdownMenuItem(
                        value: unit,
                        child: Text(unit.label),
                      ),
                    )
                    .toList(),
                onChanged: (unit) {
                  if (unit == null) return;
                  ref
                      .read(settingsControllerProvider.notifier)
                      .update((value) => value.copyWith(distanceUnit: unit));
                },
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      const SectionTitle('Reminder'),
      const SizedBox(height: 8),
      Card(
        child: Column(
          children: [
            SettingsTile(
              icon: Icons.notifications_outlined,
              title: 'Daily reminder',
              subtitle: settings.reminderEnabled ? 'Enabled' : 'Disabled',
              trailing: Switch(
                value: settings.reminderEnabled,
                onChanged: (enabled) => ref
                    .read(settingsControllerProvider.notifier)
                    .update(
                      (value) => value.copyWith(reminderEnabled: enabled),
                    ),
              ),
              onTap: () => ref
                  .read(settingsControllerProvider.notifier)
                  .update(
                    (value) =>
                        value.copyWith(reminderEnabled: !value.reminderEnabled),
                  ),
            ),
            if (settings.reminderEnabled) ...[
              const Divider(height: 1),
              SettingsTile(
                icon: Icons.schedule_outlined,
                title: 'Reminder time',
                subtitle: TimeOfDay(
                  hour: settings.reminderHour,
                  minute: settings.reminderMinute,
                ).format(context),
                onTap: () => _chooseReminderTime(context, ref, settings),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 24),
      const SectionTitle('Language'),
      const SizedBox(height: 8),
      Card(
        child: SettingsTile(
          icon: Icons.language_outlined,
          title: 'Language',
          subtitle: 'English',
          trailing: const Icon(Icons.check, size: 20),
          onTap: () {},
        ),
      ),
      const SizedBox(height: 24),
      const SectionTitle('About'),
      const SizedBox(height: 8),
      Card(
        child: Column(
          children: [
            SettingsTile(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy policy',
              subtitle: 'Your data stays on this device',
              onTap: () => _showInfo(
                context,
                'Privacy policy',
                'StepTrack stores your step history and preferences only on your device. It does not create an account or upload your activity.',
              ),
            ),
            const Divider(height: 1),
            SettingsTile(
              icon: Icons.description_outlined,
              title: 'Terms of use',
              onTap: () => _showInfo(
                context,
                'Terms of use',
                'StepTrack estimates distance, calories, and walking time. These values are informational and are not medical advice.',
              ),
            ),
            const Divider(height: 1),
            SettingsTile(
              icon: Icons.info_outline,
              title: 'About StepTrack',
              subtitle: 'Version 1.0.0',
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'StepTrack',
                applicationVersion: '1.0.0',
                applicationLegalese: 'A private, local-first step tracker.',
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

// ── Permissions section ──────────────────────────────────────────────────

/// Self-contained permissions section that:
///   • Shows live status of each required permission.
///   • Provides a "Grant All" button or "Open Settings" if permanently denied.
///   • Automatically re-checks when the app resumes from the background.
class _PermissionsSection extends ConsumerStatefulWidget {
  const _PermissionsSection();

  @override
  ConsumerState<_PermissionsSection> createState() =>
      _PermissionsSectionState();
}

class _PermissionsSectionState extends ConsumerState<_PermissionsSection>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Re-check permissions when the user returns from system settings.
    if (state == AppLifecycleState.resumed) {
      ref.read(permissionControllerProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final permState = ref.watch(permissionControllerProvider);
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Column(
        children: [
          _PermissionTile(
            icon: Icons.directions_walk,
            title: 'Step tracking',
            subtitle: _statusLabel(permState.activityRecognition),
            status: permState.activityRecognition,
          ),
          const Divider(height: 1),
          _PermissionTile(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            subtitle: _statusLabel(permState.notification),
            status: permState.notification,
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: SizedBox(
              width: double.infinity,
              child: permState.isLoading
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(8),
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    )
                  : permState.allGranted
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_circle,
                                color: colors.primary, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'All permissions granted',
                              style: TextStyle(color: colors.primary),
                            ),
                          ],
                        )
                      : permState.anyPermanentlyDenied
                          ? FilledButton.icon(
                              icon: const Icon(Icons.settings),
                              label: const Text('Open App Settings'),
                              onPressed: () => ref
                                  .read(permissionControllerProvider.notifier)
                                  .openSettings(),
                            )
                          : FilledButton.icon(
                              icon: const Icon(Icons.shield_outlined),
                              label: const Text('Grant All Permissions'),
                              onPressed: () async {
                                await ref
                                    .read(
                                        permissionControllerProvider.notifier)
                                    .requestAll();
                                // After granting, restart the step counter
                                // so it picks up the new permissions.
                                if (mounted) {
                                  // ignore: unused_result
                                  ref.refresh(homeControllerProvider);
                                }
                              },
                            ),
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel(PermissionStatus status) {
    if (status.isGranted) return 'Granted';
    if (status.isPermanentlyDenied) return 'Denied – tap Open App Settings';
    if (status.isDenied) return 'Not granted';
    if (status.isRestricted) return 'Restricted by device policy';
    return 'Unknown';
  }
}

class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.status,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final PermissionStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final granted = status.isGranted;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: granted
            ? colors.primaryContainer
            : colors.errorContainer,
        foregroundColor: granted
            ? colors.onPrimaryContainer
            : colors.onErrorContainer,
        child: Icon(icon, size: 20),
      ),
      title: Text(title),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: granted ? colors.primary : colors.error,
        ),
      ),
      trailing: Icon(
        granted ? Icons.check_circle : Icons.error_outline,
        color: granted ? colors.primary : colors.error,
      ),
    );
  }
}

// ── Existing helper functions (unchanged) ────────────────────────────────

String _themeName(AppThemeMode mode) => switch (mode) {
  AppThemeMode.system => 'System',
  AppThemeMode.light => 'Light',
  AppThemeMode.dark => 'Dark',
};

Future<void> _chooseGoal(
  BuildContext context,
  WidgetRef ref,
  AppSettings settings,
) async {
  const choices = [5000, 8000, 10000, 15000, -1];
  final value = await showModalBottomSheet<int>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final choice in choices)
            ListTile(
              title: Text(
                choice == -1
                    ? 'Custom goal'
                    : '${AppFormatters.steps(choice)} steps',
              ),
              trailing: choice == settings.dailyGoal
                  ? const Icon(Icons.check)
                  : null,
              onTap: () => Navigator.pop(context, choice),
            ),
        ],
      ),
    ),
  );
  if (value == null) return;
  var goal = value;
  if (goal == -1) {
    final controller = TextEditingController(
      text: settings.dailyGoal.toString(),
    );
    goal =
        await showDialog<int>(
          // ignore: use_build_context_synchronously
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Custom daily goal'),
            content: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: const InputDecoration(suffixText: 'steps'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () =>
                    Navigator.pop(context, int.tryParse(controller.text)),
                child: const Text('Save'),
              ),
            ],
          ),
        ) ??
        0;
    controller.dispose();
  }
  if (goal <= 0) return;
  await ref
      .read(settingsControllerProvider.notifier)
      .update((value) => value.copyWith(dailyGoal: goal));
}

Future<void> _chooseReminderTime(
  BuildContext context,
  WidgetRef ref,
  AppSettings settings,
) async {
  final selected = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(
      hour: settings.reminderHour,
      minute: settings.reminderMinute,
    ),
  );
  if (selected == null) return;
  await ref
      .read(settingsControllerProvider.notifier)
      .update(
        (value) => value.copyWith(
          reminderHour: selected.hour,
          reminderMinute: selected.minute,
        ),
      );
}

void _showInfo(BuildContext context, String title, String message) {
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}
