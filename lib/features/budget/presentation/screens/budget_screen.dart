import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studbudget/core/theme/app_colors.dart';
import 'package:studbudget/core/utils/extensions.dart';
import '../../domain/models/budget.dart';
import '../providers/budget_provider.dart';
import 'budget_detail_screen.dart';
import 'budget_form_screen.dart';

class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({super.key});

  @override
  ConsumerState<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends ConsumerState<BudgetScreen> {
  late String _selectedMonth;
  final _months = nearbyMonths(before: 2, after: 1);

  @override
  void initState() {
    super.initState();
    _selectedMonth = currentMonth();
  }

  void _switchMonth(String month) {
    setState(() => _selectedMonth = month);
    ref.read(budgetNotifierProvider.notifier).loadMonth(month);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(budgetNotifierProvider);

    return Column(
      children: [
        _Header(
          onAdd: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => BudgetFormScreen(initialMonth: _selectedMonth),
            ),
          ),
        ),
        _MonthChips(
          months: _months,
          selected: _selectedMonth,
          onSelect: _switchMonth,
        ),
        Expanded(
          child: state.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Ошибка: $e')),
            data: (budgets) => budgets.isEmpty
                ? _EmptyState(month: _selectedMonth)
                : _BudgetList(budgets: budgets),
          ),
        ),
      ],
    );
  }
}

// ── Header ───────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final VoidCallback onAdd;
  const _Header({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(
        20, MediaQuery.of(context).padding.top + 4, 16, 12,
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Бюджеты',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
          GestureDetector(
            onTap: onAdd,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.blueLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                '+ Новый',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.blue,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Month chips ───────────────────────────────────────────────────────────────

class _MonthChips extends StatelessWidget {
  final List<String> months;
  final String selected;
  final ValueChanged<String> onSelect;

  const _MonthChips({
    required this.months,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Row(
        children: months.map((m) {
          final active = m == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: GestureDetector(
              onTap: () => onSelect(m),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(
                  color: active ? AppColors.blue : Colors.transparent,
                  border: Border.all(
                    color: active ? AppColors.blue : const Color(0xFFC9D0DD),
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  formatMonthShort(m),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                    color: active ? Colors.white : const Color(0xFF7A8299),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Budget list ───────────────────────────────────────────────────────────────

class _BudgetList extends StatelessWidget {
  final List<Budget> budgets;
  const _BudgetList({required this.budgets});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      itemCount: budgets.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) => _BudgetCard(budget: budgets[i]),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  final Budget budget;
  const _BudgetCard({required this.budget});

  @override
  Widget build(BuildContext context) {
    final color = budget.categoryColor.toColor();
    final icon = budget.categoryIcon;
    final pct = budget.pct;
    final isOver = budget.isOver;

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => BudgetDetailScreen(budget: budget)),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: isOver ? const Color(0xFFFCD0D6) : const Color(0xFFDDE2EC),
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    kBudgetIconMap[icon] ?? Icons.category,
                    size: 17,
                    color: color,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    budget.categoryName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '${budget.spent.toStringAsFixed(0)} ',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isOver ? AppColors.red : const Color(0xFF0F1A2E),
                        ),
                      ),
                      TextSpan(
                        text: '/ ${budget.limit.toStringAsFixed(0)} ₽',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF7A8299),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: pct / 100,
                minHeight: 6,
                backgroundColor: const Color(0xFFEEF1F6),
                valueColor: AlwaysStoppedAnimation(
                  isOver ? AppColors.red : AppColors.blue,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${pct.toStringAsFixed(0)}% использовано',
                  style: TextStyle(
                    fontSize: 11,
                    color: isOver ? AppColors.red : const Color(0xFF7A8299),
                  ),
                ),
                Text(
                  'осталось ${budget.remaining.toStringAsFixed(0)} ₽',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF7A8299)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String month;
  const _EmptyState({required this.month});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.account_balance_wallet_outlined, size: 48, color: Color(0xFFC9D0DD)),
          const SizedBox(height: 12),
          Text(
            'Нет бюджетов за ${formatMonthFull(month)}',
            style: const TextStyle(fontSize: 14, color: Color(0xFF7A8299)),
          ),
        ],
      ),
    );
  }
}

// icon lookup (same keys as category feature)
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
