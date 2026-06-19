import 'step_state.dart';

abstract class StepRepository {
  Stream<StepState> get states;

  Future<StepState> start();
  Future<void> pause();
  Future<void> resume();
  Future<void> dispose();
}
