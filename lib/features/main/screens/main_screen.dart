import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studbudget/core/theme/app_colors.dart';
import 'package:studbudget/core/utils/extensions.dart';
import 'package:studbudget/features/budget/domain/models/budget.dart';
import 'package:studbudget/features/budget/domain/models/budget_limit.dart';
import 'package:studbudget/features/budget/presentation/providers/budget_provider.dart';
import 'package:studbudget/features/transaction/domain/models/transaction.dart';
import 'package:studbudget/features/transaction/presentation/providers/transaction_provider.dart';
import 'package:studbudget/shared/widgets/layout/app_header.dart';
import '../widgets/stat_card.dart';

class MainScreen extends ConsumerWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgets = ref.watch(budgetNotifierProvider).valueOrNull ?? [];
    final txns = ref.watch(transactionNotifierProvider).valueOrNull ?? [];

    // Header stats — only transactions linked to current month's budgets
    final budgetIds = budgets.map((b) => b.id).toSet();
    final monthTx = txns.where((t) => t.budgetId != null && budgetIds.contains(t.budgetId));
    final income = monthTx
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (s, t) => s + t.amount);
    final expense = monthTx
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (s, t) => s + t.amount);
    final totalBudget = budgets.fold(0.0, (s, b) => s + b.totalAmount);
    final remaining = totalBudget - expense + income;

    // Subtitle: budget names joined by bullet, or current month if no budgets
    final subtitle = budgets.isEmpty
        ? formatMonthFull(currentMonth())
        : budgets.map((b) => b.name).join(' • ');

    // All limits across budgets, sorted by amount descending
    final showPrefix = budgets.length > 1;
    final allLimits = [
      for (final b in budgets)
        for (final l in b.limits) (budget: b, limit: l),
    ]..sort((a, b) => b.limit.amount.compareTo(a.limit.amount));

    return Column(
      children: [
        AppHeader(
          bottom: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                subtitle,
                style: const TextStyle(fontSize: 13, color: Colors.white70),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                '${_fmt(totalBudget)} ₽',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  StatCard(
                    color: const Color.fromRGBO(5, 239, 64, 0.3),
                    label: 'Доход',
                    value: _fmt(income),
                  ),
                  const SizedBox(width: 8),
                  StatCard(
                    color: const Color.fromRGBO(255, 0, 0, 0.3),
                    label: 'Расход',
                    value: _fmt(expense),
                  ),
                  const SizedBox(width: 8),
                  StatCard(
                    color: const Color.fromRGBO(255, 199, 44, 0.4),
                    label: 'Остаток',
                    value: _fmt(remaining),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Мои траты',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF7A8299),
                  ),
                ),
                if (allLimits.isEmpty)
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Нет категорий в бюджете текущего месяца',
                        style: TextStyle(fontSize: 14, color: Color(0xFF7A8299)),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.only(top: 12, bottom: 24),
                      itemCount: allLimits.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.35,
                      ),
                      itemBuilder: (_, i) {
                        final item = allLimits[i];
                        return _LimitCard(
                          limit: item.limit,
                          budgetName: showPrefix ? item.budget.name : null,
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static String _fmt(double v) {
    final s = v.toStringAsFixed(0);
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0 && s[0] != '-') buf.write(' ');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}

class _LimitCard extends StatelessWidget {
  final BudgetLimit limit;
  final String? budgetName;

  const _LimitCard({required this.limit, this.budgetName});

  @override
  Widget build(BuildContext context) {
    final color = limit.categoryColor.toColor();
    final icon = kBudgetIconMap[limit.categoryIcon] ?? Icons.category;
    final isOver = limit.isOver;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isOver ? const Color(0xFFFCD0D6) : const Color(0xFFDDE2EC),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 14, color: color),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  limit.categoryName,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (budgetName != null) ...[
                Text(
                  budgetName!,
                  style: const TextStyle(fontSize: 9, color: Color(0xFF7A8299)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
              ],
              Text(
                '${limit.spent.toStringAsFixed(0)} ₽',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isOver ? AppColors.red : const Color(0xFF0F1A2E),
                ),
              ),
              Text(
                'из ${limit.amount.toStringAsFixed(0)} ₽',
                style: const TextStyle(fontSize: 10, color: Color(0xFF7A8299)),
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: limit.pct / 100,
                  minHeight: 4,
                  backgroundColor: const Color(0xFFEEF1F6),
                  valueColor: AlwaysStoppedAnimation(isOver ? AppColors.red : AppColors.blue),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
