import 'package:flutter/material.dart';

class BudgetLimit {
  final int id;
  final int budgetId;
  final int categoryId;
  final int userId;
  final double amount;
  final double spent;
  final String categoryName;
  final String categoryIcon;
  final String categoryColor;

  const BudgetLimit({
    required this.id,
    required this.budgetId,
    required this.categoryId,
    required this.userId,
    required this.amount,
    required this.spent,
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryColor,
  });

  double get remaining => amount - spent;
  double get pct => amount > 0 ? (spent / amount * 100).clamp(0, 100) : 0;
  bool get isOver => spent > amount;

  BudgetLimit copyWith({double? amount, double? spent}) => BudgetLimit(
    id: id,
    budgetId: budgetId,
    categoryId: categoryId,
    userId: userId,
    amount: amount ?? this.amount,
    spent: spent ?? this.spent,
    categoryName: categoryName,
    categoryIcon: categoryIcon,
    categoryColor: categoryColor,
  );
}

const List<double> kBudgetLimitPresets = [
  1000, 2000, 3000, 4000, 5000, 6000, 8000, 10000,
];

const Map<String, IconData> kBudgetIconMap = {
  'restaurant': Icons.restaurant,
  'directions_bus': Icons.directions_bus,
  'school': Icons.school,
  'sports_esports': Icons.sports_esports,
  'coffee': Icons.coffee,
  'favorite': Icons.favorite,
  'checkroom': Icons.checkroom,
  'account_balance_wallet': Icons.account_balance_wallet,
  'share': Icons.share,
  'shield': Icons.shield,
  'lightbulb': Icons.lightbulb,
  'shopping_bag': Icons.shopping_bag,
};
