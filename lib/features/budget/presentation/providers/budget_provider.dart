import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/repositories/budget_repository.dart';
import '../../domain/models/budget.dart';

part 'budget_provider.g.dart';

@riverpod
class BudgetNotifier extends _$BudgetNotifier {
  final _repo = BudgetRepository();

  @override
  Future<List<Budget>> build() => _repo.getAll(month: currentMonth());

  Future<void> loadMonth(String month) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _repo.getAll(month: month));
  }

  Future<void> create({
    required int categoryId,
    required String categoryName,
    required String categoryIcon,
    required String categoryColor,
    required double limit,
    required String month,
    required int notifyThreshold,
  }) async {
    final prev = state.valueOrNull ?? [];
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final b = await _repo.create(
        categoryId: categoryId,
        categoryName: categoryName,
        categoryIcon: categoryIcon,
        categoryColor: categoryColor,
        limit: limit,
        month: month,
        notifyThreshold: notifyThreshold,
      );
      return [...prev, b];
    });
  }

  Future<void> updateBudget(int id, {double? limit, int? notifyThreshold}) async {
    final prev = state.valueOrNull ?? [];
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final updated = await _repo.update(id, limit: limit, notifyThreshold: notifyThreshold);
      return prev.map((b) => b.id == id ? updated : b).toList();
    });
  }

  Future<void> deleteBudget(int id) async {
    final prev = state.valueOrNull ?? [];
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _repo.delete(id);
      return prev.where((b) => b.id != id).toList();
    });
  }
}
