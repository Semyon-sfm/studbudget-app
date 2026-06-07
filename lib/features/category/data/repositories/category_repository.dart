import '../../../../core/database/database_helper.dart';
import '../../domain/models/category.dart';

class CategoryRepository {
  final _db = DatabaseHelper();

  Future<List<Category>> getAll({int userId = 1}) async {
    final db = await _db.database;
    final rows = await db.query(
      'categories',
      where: 'is_default = 1 OR user_id = ?',
      whereArgs: [userId],
      orderBy: 'is_default DESC, id ASC',
    );
    return rows.map(_fromRow).toList();
  }

  Future<Category> create(String name, String icon, String color, CategoryType type) async {
    final db = await _db.database;
    final now = DateTime.now().toIso8601String();
    final id = await db.insert('categories', {
      'user_id': 1,
      'name': name,
      'icon': icon,
      'color': color,
      'is_default': 0,
      'type': type.name,
      'created_at': now,
      'updated_at': now,
    });
    return Category(id: id, name: name, icon: icon, color: color, isDefault: false, userId: 1, type: type);
  }

  Future<Category> update(int id, {String? name, String? icon, String? color, CategoryType? type}) async {
    final db = await _db.database;
    final now = DateTime.now().toIso8601String();
    final updates = <String, dynamic>{'updated_at': now};
    if (name != null) updates['name'] = name;
    if (icon != null) updates['icon'] = icon;
    if (color != null) updates['color'] = color;
    if (type != null) updates['type'] = type.name;
    await db.update('categories', updates, where: 'id = ?', whereArgs: [id]);
    final rows = await db.query('categories', where: 'id = ?', whereArgs: [id]);
    return _fromRow(rows.first);
  }

  Future<void> delete(int id) async {
    final db = await _db.database;
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  Category _fromRow(Map<String, dynamic> row) => Category(
    id: row['id'] as int,
    name: row['name'] as String,
    icon: row['icon'] as String,
    color: row['color'] as String,
    isDefault: (row['is_default'] as int) == 1,
    userId: row['user_id'] as int?,
    type: CategoryType.values.firstWhere(
      (t) => t.name == row['type'],
      orElse: () => CategoryType.expense,
    ),
  );
}
