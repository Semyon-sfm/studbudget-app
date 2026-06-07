import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studbudget/core/theme/app_colors.dart';
import 'package:studbudget/core/utils/extensions.dart';
import 'package:studbudget/features/category/domain/models/category.dart';
import 'package:studbudget/features/category/presentation/providers/category_provider.dart';
import '../../domain/models/budget_limit.dart';
import '../providers/budget_limit_provider.dart';

class BudgetLimitFormScreen extends ConsumerStatefulWidget {
  final int budgetId;
  final BudgetLimit? limit;

  const BudgetLimitFormScreen({super.key, required this.budgetId, this.limit});

  @override
  ConsumerState<BudgetLimitFormScreen> createState() => _BudgetLimitFormScreenState();
}

class _BudgetLimitFormScreenState extends ConsumerState<BudgetLimitFormScreen> {
  bool get _isEdit => widget.limit != null;

  Category? _selectedCategory;
  late double _amount;

  @override
  void initState() {
    super.initState();
    _amount = widget.limit?.amount ?? 3000;
  }

  Future<void> _save() async {
    if (!_isEdit && _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Выберите категорию')),
      );
      return;
    }

    final notifier = ref.read(budgetLimitNotifierProvider(widget.budgetId).notifier);

    if (_isEdit) {
      await notifier.updateLimit(widget.limit!.id, amount: _amount);
    } else {
      await notifier.createLimit(
        categoryId: _selectedCategory!.id,
        amount: _amount,
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Удалить лимит?'),
        content: Text('Лимит «${widget.limit!.categoryName}» будет удалён.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Отмена')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить', style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await ref
          .read(budgetLimitNotifierProvider(widget.budgetId).notifier)
          .deleteLimit(widget.limit!.id);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(budgetLimitNotifierProvider(widget.budgetId)).isLoading;

    return Scaffold(
      backgroundColor: Colors.white,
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
                  icon: const Icon(Icons.close, size: 22),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: Text(
                    _isEdit ? 'Редактировать лимит' : 'Новый лимит',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                ),
                if (_isEdit)
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: AppColors.red),
                    onPressed: _delete,
                  ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category (create only)
                  if (!_isEdit) ...[
                    _Label('Категория'),
                    const SizedBox(height: 8),
                    _CategoryPicker(
                      selected: _selectedCategory,
                      onSelect: (cat) => setState(() => _selectedCategory = cat),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Edit: show fixed category info
                  if (_isEdit) ...[
                    _Label('Категория'),
                    const SizedBox(height: 8),
                    _CategoryInfoBox(limit: widget.limit!),
                    const SizedBox(height: 20),
                  ],

                  // Amount
                  _Label('Лимит на месяц'),
                  const SizedBox(height: 8),
                  _AmountDisplay(amount: _amount),
                  const SizedBox(height: 10),
                  _ChipGrid<double>(
                    items: kBudgetLimitPresets,
                    selected: _amount,
                    label: (v) => '${v.toStringAsFixed(0)} ₽',
                    onSelect: (v) => setState(() => _amount = v),
                  ),
                ],
              ),
            ),
          ),

          // ── Buttons ───────────────────────────────────────────────────────
          Container(
            padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.of(context).padding.bottom + 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFDDE2EC))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      side: const BorderSide(color: Color(0xFFC9D0DD)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Отмена', style: TextStyle(color: Color(0xFF3F4A66))),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Text(_isEdit ? 'Сохранить' : 'Создать'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: const TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.5,
      color: Color(0xFF7A8299),
    ),
  );
}

class _AmountDisplay extends StatelessWidget {
  final double amount;
  const _AmountDisplay({required this.amount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.blueLight,
        border: Border.all(color: AppColors.blue, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${amount.toStringAsFixed(0)} ₽',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              color: Color(0xFF0F1A2E),
            ),
          ),
          const Text('лимит', style: TextStyle(fontSize: 12, color: Color(0xFF7A8299))),
        ],
      ),
    );
  }
}

class _ChipGrid<T> extends StatelessWidget {
  final List<T> items;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onSelect;

  const _ChipGrid({
    required this.items,
    required this.selected,
    required this.label,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 2.2,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final item = items[i];
        final active = item == selected;
        return GestureDetector(
          onTap: () => onSelect(item),
          child: Container(
            decoration: BoxDecoration(
              color: active ? AppColors.blueLight : Colors.white,
              border: Border.all(
                color: active ? AppColors.blue : const Color(0xFFEEF1F6),
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Text(
              label(item),
              style: TextStyle(
                fontSize: 11,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                color: active ? AppColors.blue : const Color(0xFF7A8299),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CategoryInfoBox extends StatelessWidget {
  final BudgetLimit limit;
  const _CategoryInfoBox({required this.limit});

  @override
  Widget build(BuildContext context) {
    final color = limit.categoryColor.toColor();
    final icon = kBudgetIconMap[limit.categoryIcon] ?? Icons.category;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FB),
        border: Border.all(color: const Color(0xFFDDE2EC)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 12),
          Text(
            limit.categoryName,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _CategoryPicker extends ConsumerWidget {
  final Category? selected;
  final ValueChanged<Category> onSelect;

  const _CategoryPicker({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catState = ref.watch(categoryNotifierProvider);

    return catState.when(
      loading: () => const SizedBox(height: 48, child: Center(child: CircularProgressIndicator())),
      error: (e, _) => Text('Ошибка: $e'),
      data: (cats) {
        final expenses = cats.where((c) => c.type == CategoryType.expense).toList();
        return GestureDetector(
          onTap: () => _showPicker(context, expenses),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: selected != null ? AppColors.blueLight : Colors.white,
              border: Border.all(
                color: selected != null ? AppColors.blue : const Color(0xFFDDE2EC),
                width: selected != null ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                if (selected != null) ...[
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: selected!.color.toColor().withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      kCategoryIcons[selected!.icon] ?? Icons.category,
                      size: 16,
                      color: selected!.color.toColor(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    selected!.name,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ] else
                  const Text(
                    'Выберите категорию',
                    style: TextStyle(fontSize: 14, color: Color(0xFF7A8299)),
                  ),
                const Spacer(),
                const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF7A8299)),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showPicker(BuildContext context, List<Category> cats) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _CategorySheet(categories: cats, onSelect: onSelect),
    );
  }
}

class _CategorySheet extends StatelessWidget {
  final List<Category> categories;
  final ValueChanged<Category> onSelect;

  const _CategorySheet({required this.categories, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.6;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Выберите категорию',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: ListView.builder(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 16),
              itemCount: categories.length,
              itemBuilder: (_, i) {
                final cat = categories[i];
                final color = cat.color.toColor();
                final icon = kCategoryIcons[cat.icon] ?? Icons.category;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                  leading: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 18, color: color),
                  ),
                  title: Text(cat.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                  onTap: () {
                    onSelect(cat);
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
