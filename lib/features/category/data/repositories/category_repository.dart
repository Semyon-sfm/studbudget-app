import '../../domain/models/category.dart';

class CategoryRepository {
  int _nextId = 9;

  final List<Category> _categories = [
    const Category(id: 1, name: 'Еда', icon: 'restaurant', color: '#003F87', isDefault: true, type: CategoryType.expense),
    const Category(id: 2, name: 'Транспорт', icon: 'directions_bus', color: '#5B3FB8', isDefault: true, type: CategoryType.expense),
    const Category(id: 3, name: 'Учёба', icon: 'school', color: '#B8860B', isDefault: true, type: CategoryType.expense),
    const Category(id: 4, name: 'Развлечения', icon: 'sports_esports', color: '#C8102E', isDefault: true, type: CategoryType.expense),
    const Category(id: 5, name: 'Кофе', icon: 'coffee', color: '#B8860B', isDefault: false, userId: 1, type: CategoryType.expense),
    const Category(id: 6, name: 'Здоровье', icon: 'favorite', color: '#C8102E', isDefault: false, userId: 1, type: CategoryType.expense),
    const Category(id: 7, name: 'Одежда', icon: 'checkroom', color: '#0D6E5A', isDefault: false, userId: 1, type: CategoryType.expense),
    const Category(id: 8, name: 'Зарплата', icon: 'account_balance_wallet', color: '#0F8B3E', isDefault: true, type: CategoryType.income),
  ];

  Future<List<Category>> getAll() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return List.from(_categories);
  }

  Future<Category> create(String name, String icon, String color, CategoryType type) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final category = Category(
      id: _nextId++,
      name: name,
      icon: icon,
      color: color,
      isDefault: false,
      userId: 1,
      type: type,
    );
    _categories.add(category);
    return category;
  }

  Future<Category> update(int id, {String? name, String? icon, String? color, CategoryType? type}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _categories.indexWhere((c) => c.id == id);
    if (index == -1) throw Exception('Категория не найдена');
    final updated = _categories[index].copyWith(name: name, icon: icon, color: color, type: type);
    _categories[index] = updated;
    return updated;
  }

  Future<void> delete(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _categories.removeWhere((c) => c.id == id);
  }
}
