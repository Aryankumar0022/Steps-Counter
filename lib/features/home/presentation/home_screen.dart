import 'package:flutter/material.dart' hide StepState;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/animated_progress_ring.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/metric_card.dart';
import '../../../core/widgets/primary_card.dart';
import '../../analytics/domain/analytics_calculator.dart';
import '../../analytics/domain/activity_metrics.dart';
import '../../../database/models/app_settings.dart';
import '../domain/step_state.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeControllerProvider);
    final settings =
        ref.watch(settingsControllerProvider).valueOrNull ??
        AppSettings.defaults();
    final permState = ref.watch(permissionControllerProvider);
    final metrics = const AnalyticsCalculator().calculate(
      steps: state.steps,
      settings: settings,
    );
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(homeControllerProvider);
          await ref.read(permissionControllerProvider.notifier).refresh();
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              sliver: SliverList.list(
                children: [
                  Text(
                    'Today',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppFormatters.date(state.day),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 28),
                  // ── Permission banner ──
                  if (!permState.isLoading &&
                      !permState.stepsPermissionGranted)
                    _PermissionBanner(
                      onGrant: () async {
                        await ref
                            .read(permissionControllerProvider.notifier)
                            .requestAll();
                        // ignore: unused_result
                        ref.refresh(homeControllerProvider);
                      },
                    ),
                  Center(child: _ProgressSummary(state: state)),
                  const SizedBox(height: 28),
                  _StatusCard(state: state),
                  const SizedBox(height: 20),
                  _MetricGrid(metrics: metrics),
                  const SizedBox(height: 24),
                  AppButton(
                    label: state.isPaused
                        ? 'Resume tracking'
                        : 'Pause tracking',
                    icon: state.isPaused ? Icons.play_arrow : Icons.pause,
                    onPressed: state.isLoading
                        ? null
                        : ref.read(homeControllerProvider.notifier).togglePause,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows a compact banner when step-tracking permission is missing.
class _PermissionBanner extends StatelessWidget {
  const _PermissionBanner({required this.onGrant});
  final VoidCallback onGrant;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Material(
        borderRadius: BorderRadius.circular(14),
        color: colors.errorContainer,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onGrant,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(Icons.shield_outlined,
                    color: colors.onErrorContainer, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Tap to grant step tracking permission for best accuracy',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colors.onErrorContainer,
                        ),
                  ),
                ),
                Icon(Icons.chevron_right, color: colors.onErrorContainer),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressSummary extends StatelessWidget {
  const _ProgressSummary({required this.state});
  final StepState state;

  @override
  Widget build(BuildContext context) => AnimatedProgressRing(
    progress: state.progress,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          AppFormatters.steps(state.steps),
          style: Theme.of(
            context,
          ).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        const Text('steps'),
        const SizedBox(height: 12),
        Text('${(state.progress * 100).round()}% of goal'),
        Text(
          '${AppFormatters.steps(state.goal)} steps',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.state});
  final StepState state;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final icon = !state.sensorAvailable
        ? Icons.sensors_off
        : state.isPaused
        ? Icons.pause_circle_outline
        : Icons.sensors;
    return PrimaryCard(
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: colors.primaryContainer,
            foregroundColor: colors.onPrimaryContainer,
            child: Icon(icon),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.status,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  state.sensorAvailable
                      ? 'Using your device step sensor'
                      : 'Check motion permission and sensor support',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.metrics});
  final ActivityMetrics metrics;

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: 3,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    mainAxisSpacing: 12,
    crossAxisSpacing: 12,
    childAspectRatio: 0.9,
    children: [
      MetricCard(
        icon: Icons.local_fire_department_outlined,
        label: 'Calories',
        value: AppFormatters.calories(metrics.calories),
      ),
      MetricCard(
        icon: Icons.route_outlined,
        label: 'Distance',
        value: AppFormatters.distance(metrics),
      ),
      MetricCard(
        icon: Icons.timer_outlined,
        label: 'Walking time',
        value: AppFormatters.duration(metrics.walkingTime),
      ),
    ],
  );
}
