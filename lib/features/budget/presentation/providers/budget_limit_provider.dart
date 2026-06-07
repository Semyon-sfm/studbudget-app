import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/repositories/budget_repository.dart';
import '../../domain/models/budget_limit.dart';

part 'budget_limit_provider.g.dart';

@riverpod
class BudgetLimitNotifier extends _$BudgetLimitNotifier {
  final _repo = BudgetRepository();
  late int _budgetId;

  @override
  Future<List<BudgetLimit>> build(int budgetId) {
    _budgetId = budgetId;
    return _repo.getLimitsForBudget(budgetId);
  }

  Future<void> createLimit({
    required int categoryId,
    required double amount,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _repo.createLimit(
        budgetId: _budgetId,
        categoryId: categoryId,
        userId: 1,
        amount: amount,
      );
      return _repo.getLimitsForBudget(_budgetId);
    });
  }

  Future<void> updateLimit(int id, {double? amount}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _repo.updateLimit(id, amount: amount);
      return _repo.getLimitsForBudget(_budgetId);
    });
  }

  Future<void> deleteLimit(int id) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _repo.deleteLimit(id);
      return _repo.getLimitsForBudget(_budgetId);
    });
  }
}
