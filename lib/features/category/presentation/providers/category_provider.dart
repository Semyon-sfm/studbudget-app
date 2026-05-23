import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/repositories/category_repository.dart';
import '../../domain/models/category.dart';

part 'category_provider.g.dart';

@riverpod
class CategoryNotifier extends _$CategoryNotifier {
  final _repo = CategoryRepository();

  @override
  Future<List<Category>> build() => _repo.getAll();

  Future<void> create(String name, String icon, String color, CategoryType type) async {
    final prev = state.valueOrNull ?? [];
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final cat = await _repo.create(name, icon, color, type);
      return [...prev, cat];
    });
  }

  Future<void> updateCategory(int id, {String? name, String? icon, String? color, CategoryType? type}) async {
    final prev = state.valueOrNull ?? [];
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final updated = await _repo.update(id, name: name, icon: icon, color: color, type: type);
      return prev.map((c) => c.id == id ? updated : c).toList();
    });
  }

  Future<void> delete(int id) async {
    final prev = state.valueOrNull ?? [];
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _repo.delete(id);
      return prev.where((c) => c.id != id).toList();
    });
  }
}
