class Budget {
  final int id;
  final int categoryId;
  final String categoryName;
  final String categoryIcon;
  final String categoryColor;
  final double limit;
  final double spent;
  final String month; // "2026-05"
  final int notifyThreshold; // 50 | 75 | 90 | 100

  const Budget({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryColor,
    required this.limit,
    required this.spent,
    required this.month,
    this.notifyThreshold = 90,
  });

  double get remaining => limit - spent;
  double get pct => limit > 0 ? (spent / limit * 100).clamp(0, 100) : 0;
  bool get isOver => spent > limit;
  bool get isNear => pct >= notifyThreshold;

  Budget copyWith({double? limit, int? notifyThreshold}) => Budget(
        id: id,
        categoryId: categoryId,
        categoryName: categoryName,
        categoryIcon: categoryIcon,
        categoryColor: categoryColor,
        limit: limit ?? this.limit,
        spent: spent,
        month: month,
        notifyThreshold: notifyThreshold ?? this.notifyThreshold,
      );
}

const List<double> kBudgetLimitPresets = [
  3000, 4000, 5000, 6000, 7000, 8000, 10000, 12000,
];

const List<int> kNotifyThresholds = [50, 75, 90, 100];

const List<String> _monthNames = [
  'Янв', 'Фев', 'Мар', 'Апр', 'Май', 'Июн',
  'Июл', 'Авг', 'Сен', 'Окт', 'Ноя', 'Дек',
];

String formatMonthShort(String month) {
  final m = int.parse(month.split('-')[1]);
  return _monthNames[m - 1];
}

String formatMonthFull(String month) {
  final parts = month.split('-');
  final m = int.parse(parts[1]);
  return '${_monthNames[m - 1]} ${parts[0]}';
}

String currentMonth() {
  final now = DateTime.now();
  return '${now.year}-${now.month.toString().padLeft(2, '0')}';
}

List<String> nearbyMonths({int before = 2, int after = 1}) {
  final now = DateTime.now();
  return List.generate(before + after + 1, (i) {
    final dt = DateTime(now.year, now.month - before + i);
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}';
  });
}
