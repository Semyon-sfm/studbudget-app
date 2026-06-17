import '../../../../core/database/database_helper.dart';
import '../../domain/models/budget.dart';
import '../../domain/models/budget_limit.dart';

class BudgetRepository {
  final _db = DatabaseHelper();

  Future<List<Budget>> getAllBudgets({required String month, required int userId}) async {
    final db = await _db.database;
    final rows = await db.query(
      'budgets',
      where: 'month = ? AND user_id = ?',
      whereArgs: [month, userId],
      orderBy: 'created_at DESC',
    );
    final budgets = <Budget>[];
    for (final row in rows) {
      final id = row['id'] as int;
      final limits = await getLimitsForBudget(id);
      budgets.add(Budget(
        id: id,
        userId: row['user_id'] as int,
        name: row['name'] as String,
        totalAmount: (row['total_amount'] as num).toDouble(),
        month: row['month'] as String,
        limits: limits,
      ));
    }
    return budgets;
  }

  Future<List<Budget>> getAllBudgetsForUser(int userId) async {
    final db = await _db.database;
    final rows = await db.query(
      'budgets',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'month ASC',
    );
    return rows
        .map((row) => Budget(
              id: row['id'] as int,
              userId: row['user_id'] as int,
              name: row['name'] as String,
              totalAmount: (row['total_amount'] as num).toDouble(),
              month: row['month'] as String,
            ))
        .toList();
  }

  Future<Budget> getBudgetById(int id) async {
    final db = await _db.database;
    final rows = await db.query('budgets', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) throw Exception('Бюджет не найден');
    final row = rows.first;
    final limits = await getLimitsForBudget(id);
    return Budget(
      id: id,
      userId: row['user_id'] as int,
      name: row['name'] as String,
      totalAmount: (row['total_amount'] as num).toDouble(),
      month: row['month'] as String,
      limits: limits,
    );
  }

  Future<Budget> createBudget({
    required int userId,
    required String name,
    required double totalAmount,
    required String month,
  }) async {
    final db = await _db.database;
    final now = DateTime.now().toIso8601String();
    final id = await db.insert('budgets', {
      'user_id': userId,
      'name': name,
      'total_amount': totalAmount,
      'month': month,
      'created_at': now,
      'updated_at': now,
    });
    return Budget(id: id, userId: userId, name: name, totalAmount: totalAmount, month: month);
  }

  Future<Budget> updateBudget(int id, {String? name, double? totalAmount}) async {
    final db = await _db.database;
    final now = DateTime.now().toIso8601String();
    final updates = <String, dynamic>{'updated_at': now};
    if (name != null) updates['name'] = name;
    if (totalAmount != null) updates['total_amount'] = totalAmount;
    await db.update('budgets', updates, where: 'id = ?', whereArgs: [id]);
    return getBudgetById(id);
  }

  Future<void> deleteBudget(int id) async {
    final db = await _db.database;
    await db.delete('budgets', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<BudgetLimit>> getLimitsForBudget(int budgetId) async {
    final db = await _db.database;
    final rows = await db.rawQuery('''
      SELECT
        bl.id, bl.budget_id, bl.category_id, bl.user_id, bl.amount,
        c.name AS category_name,
        c.icon AS category_icon,
        c.color AS category_color,
        COALESCE((
          SELECT SUM(t.amount)
          FROM transactions t
          WHERE t.category_id = bl.category_id
            AND t.budget_id = bl.budget_id
            AND t.type = 'expense'
        ), 0.0) AS spent
      FROM budget_limits bl
      JOIN categories c ON bl.category_id = c.id
      WHERE bl.budget_id = ?
    ''', [budgetId]);

    return rows.map((row) => BudgetLimit(
      id: row['id'] as int,
      budgetId: row['budget_id'] as int,
      categoryId: row['category_id'] as int,
      userId: row['user_id'] as int,
      amount: (row['amount'] as num).toDouble(),
      spent: (row['spent'] as num).toDouble(),
      categoryName: row['category_name'] as String,
      categoryIcon: row['category_icon'] as String,
      categoryColor: row['category_color'] as String,
    )).toList();
  }

  Future<BudgetLimit> createLimit({
    required int budgetId,
    required int categoryId,
    required int userId,
    required double amount,
  }) async {
    final db = await _db.database;
    final now = DateTime.now().toIso8601String();
    await db.insert('budget_limits', {
      'budget_id': budgetId,
      'category_id': categoryId,
      'user_id': userId,
      'amount': amount,
      'created_at': now,
      'updated_at': now,
    });
    final limits = await getLimitsForBudget(budgetId);
    return limits.last;
  }

  Future<BudgetLimit> updateLimit(int id, {double? amount}) async {
    final db = await _db.database;
    final now = DateTime.now().toIso8601String();
    if (amount != null) {
      await db.update(
        'budget_limits',
        {'amount': amount, 'updated_at': now},
        where: 'id = ?',
        whereArgs: [id],
      );
    }
    final rows = await db.query('budget_limits', columns: ['budget_id'], where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) throw Exception('Лимит не найден');
    final budgetId = rows.first['budget_id'] as int;
    final limits = await getLimitsForBudget(budgetId);
    return limits.firstWhere((l) => l.id == id);
  }

  Future<void> deleteLimit(int id) async {
    final db = await _db.database;
    await db.delete('budget_limits', where: 'id = ?', whereArgs: [id]);
  }
}
