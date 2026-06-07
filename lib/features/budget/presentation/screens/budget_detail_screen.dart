import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studbudget/core/theme/app_colors.dart';
import 'package:studbudget/core/utils/extensions.dart';
import 'package:studbudget/features/transaction/domain/models/transaction.dart';
import 'package:studbudget/features/transaction/presentation/providers/transaction_provider.dart';
import '../../domain/models/budget.dart';
import '../../domain/models/budget_limit.dart';
import '../providers/budget_limit_provider.dart';
import 'budget_form_screen.dart';
import 'budget_limit_form_screen.dart';

class BudgetDetailScreen extends ConsumerWidget {
  final Budget budget;
  const BudgetDetailScreen({super.key, required this.budget});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final limitsState = ref.watch(budgetLimitNotifierProvider(budget.id));
    final allTx = ref.watch(transactionNotifierProvider).valueOrNull ?? [];
    final budgetTx = allTx.where((t) => t.budgetId == budget.id).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      body: Column(
        children: [
          // ── Header ──────────────────────────────────────────────────────
          Container(
            padding: EdgeInsets.fromLTRB(4, MediaQuery.of(context).padding.top + 4, 8, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Color(0xFFDDE2EC))),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Бюджет',
                        style: TextStyle(fontSize: 11, color: Color(0xFF7A8299)),
                      ),
                      Text(
                        budget.name,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => BudgetFormScreen(budget: budget)),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // ── Summary ────────────────────────────────────────────
                  limitsState.maybeWhen(
                    data: (limits) => _SummaryCard(budget: budget, limits: limits),
                    orElse: () => _SummaryCard(budget: budget, limits: const []),
                  ),

                  // ── Limits section ─────────────────────────────────────
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Лимиты по категориям',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF7A8299),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => BudgetLimitFormScreen(budgetId: budget.id),
                                ),
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.blueLight,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  '+ Лимит',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.blue,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        limitsState.when(
                          loading: () => const Center(child: CircularProgressIndicator()),
                          error: (e, _) => Text('Ошибка: $e'),
                          data: (limits) {
                            if (limits.isEmpty) {
                              return const Padding(
                                padding: EdgeInsets.only(bottom: 12),
                                child: Text(
                                  'Лимитов пока нет. Нажмите «+ Лимит» чтобы добавить.',
                                  style: TextStyle(fontSize: 13, color: Color(0xFF7A8299)),
                                ),
                              );
                            }
                            return Column(
                              children: limits
                                  .map((limit) => _LimitCard(
                                        limit: limit,
                                        onTap: () => Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => BudgetLimitFormScreen(
                                              budgetId: budget.id,
                                              limit: limit,
                                            ),
                                          ),
                                        ),
                                      ))
                                  .toList(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  // ── Transactions section ───────────────────────────────
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Транзакции',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF7A8299),
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (budgetTx.isEmpty)
                          const Text(
                            'Транзакций пока нет.',
                            style: TextStyle(fontSize: 13, color: Color(0xFF7A8299)),
                          )
                        else
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: budgetTx.length,
                            separatorBuilder: (_, __) => const Divider(height: 1),
                            itemBuilder: (_, i) => _TxRow(tx: budgetTx[i]),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Summary Card ─────────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  final Budget budget;
  final List<BudgetLimit> limits;
  const _SummaryCard({required this.budget, required this.limits});

  @override
  Widget build(BuildContext context) {
    final spent = limits.fold(0.0, (s, l) => s + l.spent);
    final pct = budget.totalAmount > 0 ? (spent / budget.totalAmount * 100).clamp(0, 100) : 0.0;
    final isOver = spent > budget.totalAmount;
    final remaining = budget.totalAmount - spent;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.blueLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 24,
                  color: AppColors.blue,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: spent.toStringAsFixed(0),
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F1A2E),
                              letterSpacing: -0.3,
                            ),
                          ),
                          const TextSpan(
                            text: ' ₽',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF7A8299),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'из ${budget.totalAmount.toStringAsFixed(0)} ₽ бюджета',
                      style: const TextStyle(fontSize: 13, color: Color(0xFF7A8299)),
                    ),
                  ],
                ),
              ),
              Text(
                '${pct.toStringAsFixed(0)}%',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct / 100,
              minHeight: 8,
              backgroundColor: const Color(0xFFEEF1F6),
              valueColor: AlwaysStoppedAnimation(isOver ? AppColors.red : AppColors.blue),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Потрачено: ${spent.toStringAsFixed(0)} ₽',
                style: const TextStyle(fontSize: 12, color: Color(0xFF7A8299)),
              ),
              Text(
                'Осталось: ${remaining.toStringAsFixed(0)} ₽',
                style: TextStyle(
                  fontSize: 12,
                  color: isOver ? AppColors.red : AppColors.green,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Limit Card ────────────────────────────────────────────────────────────────

class _LimitCard extends StatelessWidget {
  final BudgetLimit limit;
  final VoidCallback onTap;
  const _LimitCard({required this.limit, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = limit.categoryColor.toColor();
    final icon = kBudgetIconMap[limit.categoryIcon] ?? Icons.category;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F7FB),
          border: Border.all(
            color: limit.isOver ? const Color(0xFFFCD0D6) : const Color(0xFFDDE2EC),
          ),
          borderRadius: BorderRadius.circular(12),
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
                  child: Icon(icon, size: 16, color: color),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    limit.categoryName,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '${limit.spent.toStringAsFixed(0)} ',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: limit.isOver ? AppColors.red : const Color(0xFF0F1A2E),
                        ),
                      ),
                      TextSpan(
                        text: '/ ${limit.amount.toStringAsFixed(0)} ₽',
                        style: const TextStyle(fontSize: 13, color: Color(0xFF7A8299)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: limit.pct / 100,
                minHeight: 5,
                backgroundColor: const Color(0xFFEEF1F6),
                valueColor: AlwaysStoppedAnimation(limit.isOver ? AppColors.red : AppColors.blue),
              ),
            ),
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${limit.pct.toStringAsFixed(0)}% использовано',
                  style: TextStyle(
                    fontSize: 11,
                    color: limit.isOver ? AppColors.red : const Color(0xFF7A8299),
                  ),
                ),
                Text(
                  'осталось ${limit.remaining.toStringAsFixed(0)} ₽',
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

// ── Transaction Row ───────────────────────────────────────────────────────────

class _TxRow extends StatelessWidget {
  final Transaction tx;
  const _TxRow({required this.tx});

  @override
  Widget build(BuildContext context) {
    final isExpense = tx.type == TransactionType.expense;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.description,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),
                Text(
                  _formatDate(tx.transactionAt),
                  style: const TextStyle(fontSize: 11, color: Color(0xFF7A8299)),
                ),
              ],
            ),
          ),
          Text(
            '${isExpense ? '−' : '+'}${tx.amount.toStringAsFixed(0)} ₽',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isExpense ? AppColors.red : AppColors.green,
            ),
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime dt) {
    const months = [
      'янв', 'фев', 'мар', 'апр', 'май', 'июн',
      'июл', 'авг', 'сен', 'окт', 'ноя', 'дек',
    ];
    return '${dt.day} ${months[dt.month - 1]}';
  }
}
