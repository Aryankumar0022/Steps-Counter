import 'package:flutter_test/flutter_test.dart';
import 'package:steptrack/features/home/domain/step_state.dart';

void main() {
  group('StepState', () {
    test('initial state starts loading with zero steps', () {
      final state = StepState.initial();
      expect(state.steps, 0);
      expect(state.goal, 10000);
      expect(state.isLoading, isTrue);
      expect(state.isPaused, isFalse);
      expect(state.sensorAvailable, isTrue);
      expect(state.status, 'Starting counter');
    });

    test('progress is zero when goal is zero', () {
      final state = StepState.initial().copyWith(goal: 0);
      expect(state.progress, 0);
    });

    test('progress is clamped between 0 and 1', () {
      final over = StepState.initial().copyWith(steps: 20000, goal: 10000);
      expect(over.progress, 1.0);

      final under = StepState.initial().copyWith(steps: 5000, goal: 10000);
      expect(under.progress, 0.5);
    });

    test('copyWith preserves unchanged fields', () {
      final original = StepState.initial();
      final updated = original.copyWith(steps: 500);
      expect(updated.steps, 500);
      expect(updated.goal, original.goal);
      expect(updated.isPaused, original.isPaused);
      expect(updated.isLoading, original.isLoading);
      expect(updated.sensorAvailable, original.sensorAvailable);
      expect(updated.status, original.status);
    });

    test('copyWith replaces all specified fields', () {
      final state = StepState.initial().copyWith(
        steps: 8000,
        goal: 12000,
        isPaused: true,
        isLoading: false,
        sensorAvailable: false,
        status: 'Paused',
      );
      expect(state.steps, 8000);
      expect(state.goal, 12000);
      expect(state.isPaused, isTrue);
      expect(state.isLoading, isFalse);
      expect(state.sensorAvailable, isFalse);
      expect(state.status, 'Paused');
    });
  });
}
