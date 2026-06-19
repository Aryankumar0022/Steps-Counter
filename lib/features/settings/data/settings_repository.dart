import '../../../database/models/app_settings.dart';
import '../../../database/step_store.dart';
import '../../notifications/data/daily_reminder_service.dart';

class SettingsRepository {
  const SettingsRepository(this._store, this._reminders);

  final StepStore _store;
  final DailyReminderService _reminders;

  Future<AppSettings> load() => _store.settings();

  Stream<AppSettings> get changes => _store.settingsChanges;

  Future<void> save(AppSettings settings) async {
    await _store.saveSettings(settings);
    await _reminders.apply(settings);
  }
}
