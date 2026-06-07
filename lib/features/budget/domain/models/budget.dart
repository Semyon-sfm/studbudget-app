import 'budget_limit.dart';

class Budget {
  final int id;
  final int userId;
  final String name;
  final double totalAmount;
  final String month; // "2026-05"
  final List<BudgetLimit> limits;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Budget({
    required this.id,
    required this.userId,
    required this.name,
    required this.totalAmount,
    required this.month,
    this.limits = const [],
    this.createdAt,
    this.updatedAt,
  });

  double get totalSpent => limits.fold(0.0, (s, l) => s + l.spent);
  double get remaining => totalAmount - totalSpent;
  double get pct => totalAmount > 0 ? (totalSpent / totalAmount * 100).clamp(0, 100) : 0;
  bool get isOver => totalSpent > totalAmount;

  Budget copyWith({String? name, double? totalAmount, List<BudgetLimit>? limits}) => Budget(
    id: id,
    userId: userId,
    name: name ?? this.name,
    totalAmount: totalAmount ?? this.totalAmount,
    month: month,
    limits: limits ?? this.limits,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

const List<double> kBudgetAmountPresets = [
  10000, 15000, 20000, 25000, 30000, 40000, 50000,
];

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
