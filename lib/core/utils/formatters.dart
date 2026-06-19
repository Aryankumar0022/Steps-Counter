import 'dart:math' as math;

import '../../features/analytics/domain/activity_metrics.dart';

class AppFormatters {
  const AppFormatters._();

  static String steps(int value) {
    final text = value.toString();
    final buffer = StringBuffer();
    for (var index = 0; index < text.length; index++) {
      if (index > 0 && (text.length - index) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(text[index]);
    }
    return buffer.toString();
  }

  static String date(DateTime value) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${names[value.weekday - 1]}, ${months[value.month - 1]} ${value.day}';
  }

  static String distance(ActivityMetrics metrics) {
    final precision = metrics.distance >= 10 ? 1 : 2;
    return '${metrics.distance.toStringAsFixed(precision)} ${metrics.unit.label}';
  }

  static String calories(double value) => '${math.max(0, value).round()} kcal';

  static String duration(Duration value) {
    final hours = value.inHours;
    final minutes = value.inMinutes.remainder(60);
    if (hours == 0) return '$minutes min';
    return '${hours}h ${minutes}m';
  }
}
