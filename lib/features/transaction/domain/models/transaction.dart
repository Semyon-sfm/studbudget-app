enum TransactionType { income, expense, transfer }

class Transaction {
  final String uuid;
  final int userId;
  final int? budgetId;
  final int? categoryId;
  final double amount;
  final TransactionType type;
  final String description;
  final DateTime transactionAt;
  final DateTime createdAt;
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;

  const Transaction({
    required this.uuid,
    required this.userId,
    this.budgetId,
    this.categoryId,
    required this.amount,
    required this.type,
    required this.description,
    required this.transactionAt,
    required this.createdAt,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
  });
}
