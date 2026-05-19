import 'package:flutter/material.dart';
import 'package:studbudget/shared/widgets/layout/app_header.dart';

import '../widgets/budget_card.dart';
import '../widgets/budget_grid.dart';
import '../widgets/stat_card.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
        children: [
          AppHeader(
            bottom: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Май 2026 • Орехов С.',
                  style: TextStyle(fontSize: 13, color: Colors.white70),
                ),
                const SizedBox(height: 4),
                const Text(
                  '30 000 ₽',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '↑ 9 280',
                      style: TextStyle(color: Colors.greenAccent.shade100),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '↓ 20 729',
                      style: TextStyle(
                        color: Color.fromARGB(255, 255, 199, 44),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: const [
                    StatCard(
                      color: Color.fromRGBO(5, 239, 64, 0.3),
                      label: 'Доход',
                      value: '18 000',
                    ),
                    SizedBox(width: 8),
                    StatCard(
                      color: Color.fromRGBO(255, 0, 0, 0.3),
                      label: 'Расход',
                      value: '9 280',
                    ),
                    SizedBox(width: 8),
                    StatCard(
                      color: Color.fromRGBO(255, 199, 44, 0.4),
                      label: 'Остаток',
                      value: '20 720',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Expanded(child: BudgetBody()),
        ],
    );
  }
}

class BudgetBody extends StatelessWidget {
  const BudgetBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      child: Column(
          children: [
            // Row(
            //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //   children: [
            //     Text(
            //       "Мои бюджеты",
            //       style: TextStyle(
            //         fontSize: 16,
            //         fontWeight: FontWeight(600),
            //         color: Color.fromRGBO(122, 130, 153, 1.0)
            //       ),),
            //     InkWell(
            //       child: Text("Все →", style: TextStyle(
            //         fontWeight: FontWeight(400),
            //         fontSize: 16,
            //         color: Color.fromRGBO(0, 63, 135, 1.0),
            //       ),),
            //       onTap: () {},
            //     )
            //   ],
            // ),
            Expanded(
              child: BudgetGrid(
                items: [
                  BudgetLimitCard(label: 'Продукты', remain: 5000, limit: 10000, svgPath: 'icons/food.svg'),
                  BudgetLimitCard(label: 'Транспорт', remain: 1200, limit: 3000, svgPath: 'icons/food.svg'),
                  BudgetLimitCard(label: 'Продукты', remain: 5000, limit: 10000, svgPath: 'icons/food.svg'),
                  BudgetLimitCard(label: 'Транспорт', remain: 1200, limit: 3000, svgPath: 'icons/food.svg'),
                  BudgetLimitCard(label: 'Продукты', remain: 5000, limit: 10000, svgPath: 'icons/food.svg'),
                  BudgetLimitCard(label: 'Транспорт', remain: 1200, limit: 3000, svgPath: 'icons/food.svg'),
                  BudgetLimitCard(label: 'Продукты', remain: 5000, limit: 10000, svgPath: 'icons/food.svg'),
                  BudgetLimitCard(label: 'Транспорт', remain: 1200, limit: 3000, svgPath: 'icons/food.svg'),
                  BudgetLimitCard(label: 'Продукты', remain: 5000, limit: 10000, svgPath: 'icons/food.svg'),
                  BudgetLimitCard(label: 'Транспорт', remain: 1200, limit: 3000, svgPath: 'icons/food.svg'),
                  BudgetLimitCard(label: 'Продукты', remain: 5000, limit: 10000, svgPath: 'icons/food.svg'),
                ],
              ),
            ),
          ],
      ),
    );
  }

}
