import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:studbudget/features/budget/data/repositories/budget_repository.dart';
import 'package:studbudget/features/transaction/domain/models/transaction.dart';
import 'package:studbudget/features/transaction/presentation/providers/transaction_provider.dart';

part 'profile_stats_provider.g.dart';

class ProfileStats {
  final int months;
  final int operations;
  final double savedPct;

  const ProfileStats({
    required this.months,
    required this.operations,
    required this.savedPct,
  });
}

@riverpod
Future<ProfileStats> profileStats(Ref ref) async {
  final txns = await ref.watch(transactionNotifierProvider.future);
  final allBudgets = await BudgetRepository().getAllBudgetsForUser(1);

  // Месяц: уникальные месяцы с хотя бы одним бюджетом
  final months = allBudgets.map((b) => b.month).toSet().length;

  // Операции: общее число транзакций
  final operations = txns.length;

  // Сэкономлено: для каждого бюджета remaining = totalAmount - expenses
  double totalBudgetAmount = 0;
  double totalRemaining = 0;

  for (final budget in allBudgets) {
    final expenses = txns
        .where((t) => t.budgetId == budget.id && t.type == TransactionType.expense)
        .fold(0.0, (s, t) => s + t.amount);
    totalBudgetAmount += budget.totalAmount;
    totalRemaining += budget.totalAmount - expenses;
  }

  final savedPct =
      totalBudgetAmount > 0 ? (totalRemaining / totalBudgetAmount * 100) : 0.0;

  return ProfileStats(months: months, operations: operations, savedPct: savedPct);
}
