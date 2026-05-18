// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// class Budget {
//   final String label;
//   final double remain;
//   final double limit;
//   final String svgPath;
//
//   const Budget({
//     required this.label,
//     required this.remain,
//     required this.limit,
//     required this.svgPath,
//   });
// }
//
// // Заменишь на реальный репозиторий/API-вызов
// Future<List<Budget>> _fetchBudgets() async {
//   await Future.delayed(const Duration(seconds: 1)); // симуляция запроса
//   return [
//     Budget(label: 'Продукты', remain: 5000, limit: 10000, svgPath: 'icons/food.svg'),
//     Budget(label: 'Транспорт', remain: 1200, limit: 3000, svgPath: 'icons/transport.svg'),
//   ];
// }
//
// final budgetProvider = FutureProvider<List<Budget>>((ref) async {
//   return _fetchBudgets();
// });
