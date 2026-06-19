import '../../../database/models/daily_step_record.dart';
import '../../../database/step_store.dart';
import '../domain/trend_range.dart';

class TrendsRepository {
  const TrendsRepository(this._store);
  final StepStore _store;

  Future<List<DailyStepRecord>> history(TrendRange range) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _store.history(
      today.subtract(Duration(days: range.days - 1)),
      today,
    );
  }
}
