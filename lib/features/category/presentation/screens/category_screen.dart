import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studbudget/core/theme/app_colors.dart';
import 'package:studbudget/core/utils/extensions.dart';
import '../../domain/models/category.dart';
import '../providers/category_provider.dart';
import 'category_form_screen.dart';

class CategoryScreen extends ConsumerStatefulWidget {
  const CategoryScreen({super.key});

  @override
  ConsumerState<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends ConsumerState<CategoryScreen> {
  bool _isGrid = false;
  CategoryType? _filter; // null = все

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(categoryNotifierProvider);

    return Column(
      children: [
        _Header(
          isGrid: _isGrid,
          onToggle: (v) => setState(() => _isGrid = v),
        ),
        if (!_isGrid)
          _FilterTabs(
            current: _filter,
            onChanged: (f) => setState(() => _filter = f),
          ),
        Expanded(
          child: state.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Ошибка: $e')),
            data: (categories) {
              final filtered = _filter == null
                  ? categories
                  : categories.where((c) => c.type == _filter).toList();
              return _isGrid
                  ? _GridView(categories: filtered)
                  : _ListView(categories: filtered);
            },
          ),
        ),
      ],
    );
  }
}

// ── Header ──────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final bool isGrid;
  final ValueChanged<bool> onToggle;

  const _Header({required this.isGrid, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(
        4,
        MediaQuery.of(context).padding.top + 4,
        12,
        12,
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, size: 18),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const Expanded(
            child: Text(
              'Категории',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
          _ToggleBtn(
            icon: Icons.grid_view_rounded,
            active: isGrid,
            onTap: () => onToggle(true),
          ),
          const SizedBox(width: 6),
          _ToggleBtn(
            icon: Icons.format_list_bulleted_rounded,
            active: !isGrid,
            onTap: () => onToggle(false),
          ),
        ],
      ),
    );
  }
}

class _ToggleBtn extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _ToggleBtn({required this.icon, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: active ? AppColors.blue : AppColors.blueLight,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: active ? Colors.white : AppColors.blue),
      ),
    );
  }
}

// ── Filter tabs ──────────────────────────────────────────────────────────────

class _FilterTabs extends StatelessWidget {
  final CategoryType? current;
  final ValueChanged<CategoryType?> onChanged;

  const _FilterTabs({required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Row(
        children: [
          _Tab(label: 'Все', active: current == null, onTap: () => onChanged(null)),
          const SizedBox(width: 6),
          _Tab(label: 'Расходы', active: current == CategoryType.expense, onTap: () => onChanged(CategoryType.expense)),
          const SizedBox(width: 6),
          _Tab(label: 'Доходы', active: current == CategoryType.income, onTap: () => onChanged(CategoryType.income)),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _Tab({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        decoration: BoxDecoration(
          color: active ? AppColors.blue : Colors.transparent,
          border: Border.all(
            color: active ? AppColors.blue : const Color(0xFFC9D0DD),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            color: active ? Colors.white : const Color(0xFF7A8299),
          ),
        ),
      ),
    );
  }
}

// ── List view ─────────────────────────────────────────────────────────────────

class _ListView extends ConsumerWidget {
  final List<Category> categories;

  const _ListView({required this.categories});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        ...categories.map((c) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _CategoryListTile(category: c),
        )),
        _CreateTile(),
      ],
    );
  }
}

class _CategoryListTile extends StatelessWidget {
  final Category category;

  const _CategoryListTile({required this.category});

  @override
  Widget build(BuildContext context) {
    final color = category.color.toColor();
    final icon = kCategoryIcons[category.icon] ?? Icons.category;

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => CategoryFormScreen(category: category)),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFDDE2EC)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const Text(
                    '0 операций',
                    style: TextStyle(fontSize: 11, color: Color(0xFF7A8299)),
                  ),
                ],
              ),
            ),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '0 ₽',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                Text(
                  'в этом месяце',
                  style: TextStyle(fontSize: 10, color: Color(0xFF7A8299)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CreateTile extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const CategoryFormScreen()),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.blue, width: 1.5, style: BorderStyle.solid),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('+  ', style: TextStyle(fontSize: 18, color: AppColors.blue, fontWeight: FontWeight.w600)),
            Text('Создать категорию', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.blue)),
          ],
        ),
      ),
    );
  }
}

// ── Grid view ─────────────────────────────────────────────────────────────────

class _GridView extends StatelessWidget {
  final List<Category> categories;

  const _GridView({required this.categories});

  @override
  Widget build(BuildContext context) {
    final expenses = categories.where((c) => c.type == CategoryType.expense).toList();
    final incomes = categories.where((c) => c.type == CategoryType.income).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        if (expenses.isNotEmpty) ...[
          _SectionLabel('Расходы'),
          const SizedBox(height: 6),
          _Grid(categories: expenses),
          const SizedBox(height: 18),
        ],
        if (incomes.isNotEmpty) ...[
          _SectionLabel('Доходы'),
          const SizedBox(height: 6),
          _Grid(categories: incomes, showCreate: false),
        ],
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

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

class _Grid extends StatelessWidget {
  final List<Category> categories;
  final bool showCreate;

  const _Grid({required this.categories, this.showCreate = true});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.85,
      ),
      itemCount: categories.length + (showCreate ? 1 : 0),
      itemBuilder: (context, i) {
        if (showCreate && i == categories.length) {
          return GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CategoryFormScreen()),
            ),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.blueLight,
                border: Border.all(color: AppColors.blue, width: 1.5, style: BorderStyle.solid),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.blue,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 24),
                  ),
                  const SizedBox(height: 8),
                  const Text('Новая', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.blue)),
                ],
              ),
            ),
          );
        }
        final cat = categories[i];
        final color = cat.color.toColor();
        final icon = kCategoryIcons[cat.icon] ?? Icons.category;
        return GestureDetector(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => CategoryFormScreen(category: cat)),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFDDE2EC)),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, size: 22, color: color),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    cat.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
