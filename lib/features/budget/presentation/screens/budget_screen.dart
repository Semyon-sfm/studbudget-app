import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studbudget/core/theme/app_colors.dart';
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
  late List<String> _months;

  @override
  void initState() {
    super.initState();
    _selectedMonth = currentMonth();
    _months = nearbyMonths(before: 2, after: 3);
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
        _MonthCarousel(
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

// ── Month carousel ────────────────────────────────────────────────────────────

class _MonthCarousel extends StatefulWidget {
  final List<String> months;
  final String selected;
  final ValueChanged<String> onSelect;

  const _MonthCarousel({
    required this.months,
    required this.selected,
    required this.onSelect,
  });

  @override
  State<_MonthCarousel> createState() => _MonthCarouselState();
}

class _MonthCarouselState extends State<_MonthCarousel> {
  late final ScrollController _sc;

  @override
  void initState() {
    super.initState();
    _sc = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelected(animate: false));
  }

  @override
  void dispose() {
    _sc.dispose();
    super.dispose();
  }

  void _scrollToSelected({bool animate = true}) {
    if (!_sc.hasClients) return;
    const itemWidth = 64.0;
    const itemMargin = 8.0;
    final idx = widget.months.indexOf(widget.selected);
    if (idx == -1) return;
    final screenW = MediaQuery.of(context).size.width;
    final target = (idx * (itemWidth + itemMargin)) - (screenW / 2) + (itemWidth / 2);
    final clamped = target.clamp(0.0, _sc.position.maxScrollExtent);
    if (animate) {
      _sc.animateTo(clamped, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    } else {
      _sc.jumpTo(clamped);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      height: 44,
      child: ListView.builder(
        controller: _sc,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
        itemCount: widget.months.length,
        itemBuilder: (_, i) {
          final m = widget.months[i];
          final active = m == widget.selected;
          return GestureDetector(
            onTap: () {
              widget.onSelect(m);
              WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelected());
            },
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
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
          );
        },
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
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) => _BudgetCard(budget: budgets[i]),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  final Budget budget;
  const _BudgetCard({required this.budget});

  @override
  Widget build(BuildContext context) {
    final isOver = budget.isOver;

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => BudgetDetailScreen(budget: budget)),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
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
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.blueLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 20,
                    color: AppColors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        budget.name,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        formatMonthFull(budget.month),
                        style: const TextStyle(fontSize: 12, color: Color(0xFF7A8299)),
                      ),
                    ],
                  ),
                ),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '${budget.totalSpent.toStringAsFixed(0)} ',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isOver ? AppColors.red : const Color(0xFF0F1A2E),
                        ),
                      ),
                      TextSpan(
                        text: '/ ${budget.totalAmount.toStringAsFixed(0)} ₽',
                        style: const TextStyle(fontSize: 13, color: Color(0xFF7A8299)),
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
                value: budget.pct / 100,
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
                  '${budget.pct.toStringAsFixed(0)}% использовано',
                  style: TextStyle(
                    fontSize: 11,
                    color: isOver ? AppColors.red : const Color(0xFF7A8299),
                  ),
                ),
                Text(
                  '${budget.limits.length} лимитов',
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
