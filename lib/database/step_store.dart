import 'package:hive_flutter/hive_flutter.dart';

import 'models/app_settings.dart';
import 'models/daily_step_record.dart';

class StepStore {
  StepStore._(this._records, this._settings);

  static const _settingsKey = 'settings';
  final Box<DailyStepRecord> _records;
  final Box<AppSettings> _settings;

  static Future<StepStore> open() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(DailyStepRecordAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(AppSettingsAdapter());
    }
    return StepStore._(
      await Hive.openBox<DailyStepRecord>('daily_steps'),
      await Hive.openBox<AppSettings>('settings'),
    );
  }

  Future<DailyStepRecord> today([DateTime? clock]) async {
    final now = clock ?? DateTime.now();
    final key = _dayKey(now);
    return _records.get(key) ??
        DailyStepRecord(
          day: _dateOnly(now),
          steps: 0,
          updatedAt: now,
          isPaused: false,
        );
  }

  Future<void> saveRecord(DailyStepRecord record) =>
      _records.put(_dayKey(record.day), record);

  Future<List<DailyStepRecord>> history(DateTime from, DateTime to) async {
    final start = _dateOnly(from);
    final end = _dateOnly(to);
    final records =
        _records.values
            .where(
              (record) =>
                  !record.day.isBefore(start) && !record.day.isAfter(end),
            )
            .toList()
          ..sort((left, right) => left.day.compareTo(right.day));
    return records;
  }

  Future<AppSettings> settings() async =>
      _settings.get(_settingsKey) ?? AppSettings.defaults();

  Stream<AppSettings> get settingsChanges => _settings
      .watch(key: _settingsKey)
      .map((event) => event.value as AppSettings? ?? AppSettings.defaults());

  Future<void> saveSettings(AppSettings settings) =>
      _settings.put(_settingsKey, settings);

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static String _dayKey(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
}
