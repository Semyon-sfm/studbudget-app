import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studbudget/core/theme/app_colors.dart';
import 'package:studbudget/core/utils/extensions.dart';
import '../../domain/models/category.dart';
import '../providers/category_provider.dart';

class CategoryFormScreen extends ConsumerStatefulWidget {
  final Category? category;

  const CategoryFormScreen({super.key, this.category});

  @override
  ConsumerState<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends ConsumerState<CategoryFormScreen> {
  late final TextEditingController _nameController;
  late String _selectedIcon;
  late String _selectedColor;
  late CategoryType _selectedType;

  bool get _isEdit => widget.category != null;

  @override
  void initState() {
    super.initState();
    final cat = widget.category;
    _nameController = TextEditingController(text: cat?.name ?? '');
    _selectedIcon = cat?.icon ?? kCategoryIcons.keys.first;
    _selectedColor = cat?.color ?? kCategoryColors.first;
    _selectedType = cat?.type ?? CategoryType.expense;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите название категории')),
      );
      return;
    }
    if (_isEdit) {
      await ref.read(categoryNotifierProvider.notifier).updateCategory(
        widget.category!.id,
        name: name, 
        icon: _selectedIcon,
        color: _selectedColor,
        type: _selectedType,
      );
    } else {
      await ref.read(categoryNotifierProvider.notifier).create(
        name, _selectedIcon, _selectedColor, _selectedType,
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Удалить категорию?'),
        content: Text('«${widget.category!.name}» будет удалена без возможности восстановления.'),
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
      await ref.read(categoryNotifierProvider.notifier).delete(widget.category!.id);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final iconData = kCategoryIcons[_selectedIcon] ?? Icons.category;
    final color = _selectedColor.toColor();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // ── Header ──────────────────────────────────────────────────────
          Container(
            padding: EdgeInsets.fromLTRB(4, MediaQuery.of(context).padding.top + 4, 16, 12),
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
                    _isEdit ? 'Редактировать' : 'Новая категория',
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

          // ── Preview ──────────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            color: const Color(0xFFF5F7FB),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(iconData, size: 28, color: color),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ПРЕВЬЮ',
                      style: TextStyle(fontSize: 11, color: Color(0xFF7A8299), letterSpacing: 0.5),
                    ),
                    const SizedBox(height: 3),
                    ValueListenableBuilder(
                      valueListenable: _nameController,
                      builder: (_, __, ___) => Text(
                        _nameController.text.isEmpty ? 'Название' : _nameController.text,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: _nameController.text.isEmpty
                              ? const Color(0xFFC9D0DD)
                              : const Color(0xFF0F1A2E),
                        ),
                      ),
                    ),
                    Text(
                      _selectedType == CategoryType.expense ? 'Расход' : 'Доход',
                      style: const TextStyle(fontSize: 11, color: Color(0xFF7A8299)),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Form ─────────────────────────────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name
                  _Label('Название'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _nameController,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    decoration: InputDecoration(
                      hintText: 'Введите название',
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.blue, width: 2),
                      ),
                      filled: true,
                      fillColor: AppColors.blueLight,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Type
                  _Label('Тип'),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: _TypeBtn(
                          label: 'Расход',
                          selected: _selectedType == CategoryType.expense,
                          isExpense: true,
                          onTap: () => setState(() => _selectedType = CategoryType.expense),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _TypeBtn(
                          label: 'Доход',
                          selected: _selectedType == CategoryType.income,
                          isExpense: false,
                          onTap: () => setState(() => _selectedType = CategoryType.income),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Icon picker
                  _Label('Иконка'),
                  const SizedBox(height: 6),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 6,
                      crossAxisSpacing: 6,
                      mainAxisSpacing: 6,
                    ),
                    itemCount: kCategoryIcons.length,
                    itemBuilder: (_, i) {
                      final key = kCategoryIcons.keys.elementAt(i);
                      final iconData = kCategoryIcons[key]!;
                      final selected = key == _selectedIcon;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedIcon = key),
                        child: Container(
                          decoration: BoxDecoration(
                            color: selected ? AppColors.blue : const Color(0xFFF5F7FB),
                            border: Border.all(
                              color: selected ? AppColors.blue : Colors.transparent,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            iconData,
                            size: 20,
                            color: selected ? Colors.white : const Color(0xFF7A8299),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),

                  // Color picker
                  _Label('Цвет'),
                  const SizedBox(height: 6),
                  Row(
                    children: kCategoryColors.map((hex) {
                      final selected = hex == _selectedColor;
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedColor = hex),
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: hex.toColor(),
                              shape: BoxShape.circle,
                              border: selected
                                  ? Border.all(color: Colors.white, width: 3)
                                  : null,
                              boxShadow: selected
                                  ? [BoxShadow(color: hex.toColor(), blurRadius: 0, spreadRadius: 2)]
                                  : null,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),

          // ── Buttons ───────────────────────────────────────────────────────
          Container(
            padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.of(context).padding.bottom + 16),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFFDDE2EC))),
              color: Colors.white,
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
                  child: Consumer(
                    builder: (_, ref, __) {
                      final isLoading = ref.watch(categoryNotifierProvider).isLoading;
                      return ElevatedButton(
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
                      );
                    },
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

class _TypeBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final bool isExpense;
  final VoidCallback onTap;

  const _TypeBtn({
    required this.label,
    required this.selected,
    required this.isExpense,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = isExpense ? AppColors.red : AppColors.green;
    final activeBg = isExpense ? const Color(0xFFFBE3E7) : const Color(0xFFDEF5E6);
    final activeBorder = isExpense ? const Color(0xFFF8B8C2) : const Color(0xFF9EDAB4);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? activeBg : Colors.white,
          border: Border.all(
            color: selected ? activeBorder : const Color(0xFFDDE2EC),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? activeColor : const Color(0xFF7A8299),
            ),
          ),
        ),
      ),
    );
  }
}
