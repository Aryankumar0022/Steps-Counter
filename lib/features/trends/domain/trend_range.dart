enum TrendRange {
  today('Today', 1),
  week('Week', 7),
  month('Month', 30);

  const TrendRange(this.label, this.days);
  final String label;
  final int days;
}
