import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studbudget/core/theme/app_colors.dart';
import '../../domain/models/budget.dart';
import '../providers/budget_provider.dart';

class BudgetFormScreen extends ConsumerStatefulWidget {
  final Budget? budget;
  final String? initialMonth;

  const BudgetFormScreen({super.key, this.budget, this.initialMonth});

  @override
  ConsumerState<BudgetFormScreen> createState() => _BudgetFormScreenState();
}

class _BudgetFormScreenState extends ConsumerState<BudgetFormScreen> {
  bool get _isEdit => widget.budget != null;

  late TextEditingController _nameCtrl;
  late double _totalAmount;
  late String _month;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(
      text: widget.budget?.name ?? _defaultName(widget.initialMonth ?? currentMonth()),
    );
    _totalAmount = widget.budget?.totalAmount ?? 20000;
    _month = widget.budget?.month ?? widget.initialMonth ?? currentMonth();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  String _defaultName(String month) => 'Бюджет ${formatMonthFull(month)}';

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите название бюджета')),
      );
      return;
    }

    if (_isEdit) {
      await ref.read(budgetNotifierProvider.notifier).updateBudget(
        widget.budget!.id,
        name: name,
        totalAmount: _totalAmount,
      );
    } else {
      await ref.read(budgetNotifierProvider.notifier).createBudget(
        name: name,
        totalAmount: _totalAmount,
        month: _month,
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Удалить бюджет?'),
        content: Text('Бюджет «${widget.budget!.name}» и все его лимиты будут удалены.'),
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
      await ref.read(budgetNotifierProvider.notifier).deleteBudget(widget.budget!.id);
      if (mounted) Navigator.of(context)..pop()..pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(budgetNotifierProvider).isLoading;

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
                    _isEdit ? 'Редактировать бюджет' : 'Новый бюджет',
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
                  // Name
                  _Label('Название'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(
                      hintText: 'Например: Стипендия май 2026',
                      hintStyle: const TextStyle(color: Color(0xFF7A8299)),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFDDE2EC)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFDDE2EC)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.blue, width: 2),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Month (create only)
                  if (!_isEdit) ...[
                    _Label('Месяц'),
                    const SizedBox(height: 8),
                    _MonthSelector(
                      months: nearbyMonths(before: 2, after: 3),
                      selected: _month,
                      onSelect: (m) => setState(() {
                        _month = m;
                        _nameCtrl.text = _defaultName(m);
                      }),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Total amount
                  _Label('Сумма бюджета'),
                  const SizedBox(height: 8),
                  _AmountDisplay(amount: _totalAmount),
                  const SizedBox(height: 10),
                  _ChipGrid<double>(
                    items: kBudgetAmountPresets,
                    selected: _totalAmount,
                    label: (v) => '${v.toStringAsFixed(0)} ₽',
                    onSelect: (v) => setState(() => _totalAmount = v),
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

// ── Subwidgets ────────────────────────────────────────────────────────────────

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
          const Text(
            'бюджет',
            style: TextStyle(fontSize: 12, color: Color(0xFF7A8299)),
          ),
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
  final int crossAxisCount;

  const _ChipGrid({
    required this.items,
    required this.selected,
    required this.label,
    required this.onSelect,
    this.crossAxisCount = 4,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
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
                fontSize: 12,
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

class _MonthSelector extends StatefulWidget {
  final List<String> months;
  final String selected;
  final ValueChanged<String> onSelect;

  const _MonthSelector({
    required this.months,
    required this.selected,
    required this.onSelect,
  });

  @override
  State<_MonthSelector> createState() => _MonthSelectorState();
}

class _MonthSelectorState extends State<_MonthSelector> {
  late final ScrollController _sc;

  @override
  void initState() {
    super.initState();
    _sc = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelected(animate: false));
  }

  @override
  void dispose() {
    _sc.dispose();
    super.dispose();
  }

  void _scrollToSelected({bool animate = true}) {
    if (!_sc.hasClients) return;
    const itemWidth = 72.0;
    const itemMargin = 8.0;
    final idx = widget.months.indexOf(widget.selected);
    if (idx == -1) return;
    final screenW = MediaQuery.of(context).size.width;
    final target = (idx * (itemWidth + itemMargin)) - (screenW / 2) + (itemWidth / 2);
    final clamped = target.clamp(0.0, _sc.position.maxScrollExtent);
    if (animate) {
      _sc.animateTo(clamped, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    } else {
      _sc.jumpTo(clamped);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.builder(
        controller: _sc,
        scrollDirection: Axis.horizontal,
        itemCount: widget.months.length,
        itemBuilder: (_, i) {
          final m = widget.months[i];
          final active = m == widget.selected;
          return GestureDetector(
            onTap: () {
              widget.onSelect(m);
              WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelected());
            },
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: active ? AppColors.blueLight : Colors.white,
                border: Border.all(
                  color: active ? AppColors.blue : const Color(0xFFDDE2EC),
                  width: active ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                formatMonthShort(m),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                  color: active ? AppColors.blue : const Color(0xFF7A8299),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
