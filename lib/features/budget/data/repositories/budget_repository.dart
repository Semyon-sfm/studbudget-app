import '../../domain/models/budget.dart';

class BudgetRepository {
  int _nextId = 7;

  final List<Budget> _budgets = [
    const Budget(id: 1, categoryId: 1, categoryName: 'Еда', categoryIcon: 'restaurant', categoryColor: '#003F87', limit: 6000, spent: 3200, month: '2026-05', notifyThreshold: 90),
    const Budget(id: 2, categoryId: 2, categoryName: 'Транспорт', categoryIcon: 'directions_bus', categoryColor: '#5B3FB8', limit: 1500, spent: 1300, month: '2026-05', notifyThreshold: 90),
    const Budget(id: 3, categoryId: 3, categoryName: 'Учёба', categoryIcon: 'school', categoryColor: '#B8860B', limit: 2000, spent: 1200, month: '2026-05', notifyThreshold: 75),
    const Budget(id: 4, categoryId: 4, categoryName: 'Развлечения', categoryIcon: 'sports_esports', categoryColor: '#C8102E', limit: 2000, spent: 1800, month: '2026-05', notifyThreshold: 90),
    const Budget(id: 5, categoryId: 6, categoryName: 'Здоровье', categoryIcon: 'favorite', categoryColor: '#C8102E', limit: 1500, spent: 400, month: '2026-05', notifyThreshold: 90),
    const Budget(id: 6, categoryId: 7, categoryName: 'Одежда', categoryIcon: 'checkroom', categoryColor: '#0D6E5A', limit: 3000, spent: 950, month: '2026-05', notifyThreshold: 75),
  ];

  Future<List<Budget>> getAll({String? month}) async {
    await Future.delayed(const Duration(milliseconds: 400));
    if (month == null) return List.from(_budgets);
    return _budgets.where((b) => b.month == month).toList();
  }

  Future<Budget> getById(int id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _budgets.firstWhere((b) => b.id == id);
  }

  Future<Budget> create({
    required int categoryId,
    required String categoryName,
    required String categoryIcon,
    required String categoryColor,
    required double limit,
    required String month,
    required int notifyThreshold,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final budget = Budget(
      id: _nextId++,
      categoryId: categoryId,
      categoryName: categoryName,
      categoryIcon: categoryIcon,
      categoryColor: categoryColor,
      limit: limit,
      spent: 0,
      month: month,
      notifyThreshold: notifyThreshold,
    );
    _budgets.add(budget);
    return budget;
  }

  Future<Budget> update(int id, {double? limit, int? notifyThreshold}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _budgets.indexWhere((b) => b.id == id);
    if (index == -1) throw Exception('Бюджет не найден');
    final updated = _budgets[index].copyWith(limit: limit, notifyThreshold: notifyThreshold);
    _budgets[index] = updated;
    return updated;
  }

  Future<void> delete(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _budgets.removeWhere((b) => b.id == id);
  }
}
