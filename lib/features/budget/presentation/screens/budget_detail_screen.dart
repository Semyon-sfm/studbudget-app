import 'package:flutter/material.dart';
import 'package:studbudget/core/theme/app_colors.dart';
import 'package:studbudget/core/utils/extensions.dart';
import '../../domain/models/budget.dart';
import 'budget_form_screen.dart';
import 'budget_screen.dart';

class BudgetDetailScreen extends StatelessWidget {
  final Budget budget;
  const BudgetDetailScreen({super.key, required this.budget});

  @override
  Widget build(BuildContext context) {
    final color = budget.categoryColor.toColor();
    final icon = kBudgetIconMap[budget.categoryIcon] ?? Icons.category;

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
                        budget.categoryName,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => BudgetFormScreen(budget: budget),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Summary ──────────────────────────────────────────────────────
          Container(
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
                        color: color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(icon, size: 24, color: color),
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
                                  text: budget.spent.toStringAsFixed(0),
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
                            'из ${budget.limit.toStringAsFixed(0)} ₽ бюджета',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF7A8299),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${budget.pct.toStringAsFixed(0)}%',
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
                    value: budget.pct / 100,
                    minHeight: 8,
                    backgroundColor: const Color(0xFFEEF1F6),
                    valueColor: AlwaysStoppedAnimation(
                      budget.isOver ? AppColors.red : AppColors.blue,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Потрачено: ${budget.spent.toStringAsFixed(0)} ₽',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF7A8299)),
                    ),
                    Text(
                      'Осталось: ${budget.remaining.toStringAsFixed(0)} ₽',
                      style: TextStyle(
                        fontSize: 12,
                        color: budget.isOver ? AppColors.red : AppColors.green,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Transactions ─────────────────────────────────────────────────
          Expanded(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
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
                  Expanded(
                    child: ListView.separated(
                      itemCount: _mockTx.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) => _TxRow(tx: _mockTx[i]),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TxRow extends StatelessWidget {
  final _MockTx tx;
  const _TxRow({required this.tx});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.name,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),
                Text(
                  tx.date,
                  style: const TextStyle(fontSize: 11, color: Color(0xFF7A8299)),
                ),
              ],
            ),
          ),
          Text(
            '−${tx.amount.toStringAsFixed(0)} ₽',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.red,
            ),
          ),
        ],
      ),
    );
  }
}

class _MockTx {
  final String name;
  final String date;
  final double amount;
  const _MockTx(this.name, this.date, this.amount);
}

const _mockTx = [
  _MockTx('Пятёрочка', '20 мая', 780),
  _MockTx('ВкусВилл', '18 мая', 1240),
  _MockTx('Магнит', '15 мая', 460),
  _MockTx('Перекрёсток', '12 мая', 380),
  _MockTx('Доставка еды', '10 мая', 340),
];
