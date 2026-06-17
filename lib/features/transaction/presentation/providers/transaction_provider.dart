import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../budget/presentation/providers/budget_limit_provider.dart';
import '../../data/repositories/transaction_repository.dart';
import '../../domain/models/transaction.dart';

part 'transaction_provider.g.dart';

@riverpod
class TransactionNotifier extends _$TransactionNotifier {
  final _repo = TransactionRepository();

  @override
  Future<List<Transaction>> build() => _repo.getAll(userId: 1);

  Future<void> createTransaction({
    int? budgetId,
    int? categoryId,
    required double amount,
    required TransactionType type,
    required String description,
    required DateTime transactionAt,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _repo.create(
        userId: 1,
        budgetId: budgetId,
        categoryId: categoryId,
        amount: amount,
        type: type,
        description: description,
        transactionAt: transactionAt,
      );
      // Refresh budget limit spent amounts if linked to a budget
      if (budgetId != null) {
        ref.invalidate(budgetLimitNotifierProvider(budgetId));
      }
      return _repo.getAll(userId: 1);
    });
  }

  Future<void> deleteTransaction(String uuid) async {
    final prev = state.valueOrNull ?? [];
    final tx = prev.where((t) => t.uuid == uuid).firstOrNull;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _repo.delete(uuid);
      if (tx?.budgetId != null) {
        ref.invalidate(budgetLimitNotifierProvider(tx!.budgetId!));
      }
      return prev.where((t) => t.uuid != uuid).toList();
    });
  }
}
