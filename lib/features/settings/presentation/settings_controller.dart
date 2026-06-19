import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../database/models/app_settings.dart';
import '../data/settings_repository.dart';

class SettingsController extends StateNotifier<AsyncValue<AppSettings>> {
  SettingsController(this._repository) : super(const AsyncValue.loading()) {
    _load();
  }

  final SettingsRepository _repository;
  StreamSubscription<AppSettings>? _subscription;

  Future<void> _load() async {
    try {
      state = AsyncValue.data(await _repository.load());
      _subscription = _repository.changes.listen((settings) {
        state = AsyncValue.data(settings);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> update(AppSettings Function(AppSettings value) change) async {
    final current = state.valueOrNull;
    if (current == null) return;
    try {
      await _repository.save(change(current));
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
