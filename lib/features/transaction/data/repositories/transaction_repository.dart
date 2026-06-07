import 'package:uuid/uuid.dart';
import '../../../../core/database/database_helper.dart';
import '../../domain/models/transaction.dart';

class TransactionRepository {
  final _db = DatabaseHelper();
  final _uuid = const Uuid();

  Future<List<Transaction>> getAll({
    int? budgetId,
    int? categoryId,
    String? month,
    int userId = 1,
  }) async {
    final db = await _db.database;

    var where = 't.user_id = ?';
    final args = <dynamic>[userId];

    if (budgetId != null) {
      where += ' AND t.budget_id = ?';
      args.add(budgetId);
    }
    if (categoryId != null) {
      where += ' AND t.category_id = ?';
      args.add(categoryId);
    }
    if (month != null) {
      where += " AND strftime('%Y-%m', t.transaction_at) = ?";
      args.add(month);
    }

    final rows = await db.rawQuery('''
      SELECT t.*, c.name AS category_name, c.icon AS category_icon, c.color AS category_color
      FROM transactions t
      LEFT JOIN categories c ON t.category_id = c.id
      WHERE $where
      ORDER BY t.transaction_at DESC
    ''', args);

    return rows.map(_fromRow).toList();
  }

  Future<Transaction> create({
    required int userId,
    int? budgetId,
    int? categoryId,
    required double amount,
    required TransactionType type,
    required String description,
    required DateTime transactionAt,
  }) async {
    final db = await _db.database;
    final now = DateTime.now();
    final uuid = _uuid.v4();

    await db.insert('transactions', {
      'uuid': uuid,
      'user_id': userId,
      'budget_id': budgetId,
      'category_id': categoryId,
      'amount': amount,
      'type': type.name,
      'description': description,
      'transaction_at': transactionAt.toIso8601String(),
      'created_at': now.toIso8601String(),
      'updated_at': now.toIso8601String(),
    });

    return Transaction(
      uuid: uuid,
      userId: userId,
      budgetId: budgetId,
      categoryId: categoryId,
      amount: amount,
      type: type,
      description: description,
      transactionAt: transactionAt,
      createdAt: now,
    );
  }

  Future<void> delete(String uuid) async {
    final db = await _db.database;
    await db.delete('transactions', where: 'uuid = ?', whereArgs: [uuid]);
  }

  Transaction _fromRow(Map<String, dynamic> row) => Transaction(
    uuid: row['uuid'] as String,
    userId: row['user_id'] as int,
    budgetId: row['budget_id'] as int?,
    categoryId: row['category_id'] as int?,
    amount: (row['amount'] as num).toDouble(),
    type: TransactionType.values.firstWhere(
      (t) => t.name == row['type'],
      orElse: () => TransactionType.expense,
    ),
    description: row['description'] as String? ?? '',
    transactionAt: DateTime.parse(row['transaction_at'] as String),
    createdAt: row['created_at'] != null
        ? DateTime.parse(row['created_at'] as String)
        : DateTime.now(),
    categoryName: row['category_name'] as String?,
    categoryIcon: row['category_icon'] as String?,
    categoryColor: row['category_color'] as String?,
  );
}
