import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/step_repository.dart';
import '../domain/step_state.dart';

class HomeController extends StateNotifier<StepState> {
  HomeController(this._repository) : super(StepState.initial()) {
    _start();
  }

  final StepRepository _repository;
  StreamSubscription<StepState>? _subscription;

  Future<void> _start() async {
    try {
      final initial = await _repository.start();
      state = initial;
      _subscription = _repository.states.listen((next) => state = next);
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        sensorAvailable: false,
        status: 'Unable to start step counter',
      );
    }
  }

  Future<void> togglePause() =>
      state.isPaused ? _repository.resume() : _repository.pause();

  @override
  void dispose() {
    _subscription?.cancel();
    _repository.dispose();
    super.dispose();
  }
}
