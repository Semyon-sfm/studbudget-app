import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/repositories/budget_repository.dart';
import '../../domain/models/budget.dart';

part 'budget_provider.g.dart';

@riverpod
class BudgetNotifier extends _$BudgetNotifier {
  final _repo = BudgetRepository();

  @override
  Future<List<Budget>> build() => _repo.getAllBudgets(month: currentMonth(), userId: 1);

  Future<void> loadMonth(String month) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _repo.getAllBudgets(month: month, userId: 1));
  }

  Future<void> createBudget({
    required String name,
    required double totalAmount,
    required String month,
  }) async {
    final prev = state.valueOrNull ?? [];
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final b = await _repo.createBudget(userId: 1, name: name, totalAmount: totalAmount, month: month);
      return [...prev, b];
    });
  }

  Future<void> updateBudget(int id, {String? name, double? totalAmount}) async {
    final prev = state.valueOrNull ?? [];
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final updated = await _repo.updateBudget(id, name: name, totalAmount: totalAmount);
      return prev.map((b) => b.id == id ? updated : b).toList();
    });
  }

  Future<void> deleteBudget(int id) async {
    final prev = state.valueOrNull ?? [];
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _repo.deleteBudget(id);
      return prev.where((b) => b.id != id).toList();
    });
  }
}
