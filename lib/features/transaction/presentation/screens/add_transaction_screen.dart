import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studbudget/core/theme/app_colors.dart';
import 'package:studbudget/core/utils/extensions.dart';
import 'package:studbudget/features/budget/domain/models/budget.dart';
import 'package:studbudget/features/budget/data/repositories/budget_repository.dart';
import 'package:studbudget/features/budget/presentation/providers/budget_provider.dart';
import 'package:studbudget/features/category/domain/models/category.dart';
import '../../domain/models/transaction.dart';
import '../providers/transaction_provider.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  ConsumerState<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  TransactionType _type = TransactionType.expense;
  final _amountCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  DateTime _date = DateTime.now();
  Category? _selectedCategory;
  Budget? _selectedBudget;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final amountText = _amountCtrl.text.trim();
    final desc = _descCtrl.text.trim();

    if (amountText.isEmpty || double.tryParse(amountText) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите корректную сумму')),
      );
      return;
    }
    if (desc.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите описание')),
      );
      return;
    }

    await ref.read(transactionNotifierProvider.notifier).createTransaction(
      budgetId: _selectedBudget?.id,
      categoryId: _selectedCategory?.id,
      amount: double.parse(amountText),
      type: _type,
      description: desc,
      transactionAt: _date,
    );

    if (mounted) {
      _amountCtrl.clear();
      _descCtrl.clear();
      setState(() {
        _type = TransactionType.expense;
        _selectedCategory = null;
        _selectedBudget = null;
        _date = DateTime.now();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Транзакция добавлена')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final transState = ref.watch(transactionNotifierProvider);
    final isLoading = transState.isLoading;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      body: Column(
        children: [
          // ── Header ──────────────────────────────────────────────────────
          Container(
            color: Colors.white,
            padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 4, 20, 14),
            child: const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Новая транзакция',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Type
                  _Label('Тип'),
                  const SizedBox(height: 8),
                  _TypeSelector(
                    selected: _type,
                    onSelect: (t) => setState(() => _type = t),
                  ),
                  const SizedBox(height: 20),

                  // Amount
                  _Label('Сумма'),
                  const SizedBox(height: 8),
                  _FieldBox(
                    child: TextField(
                      controller: _amountCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                      decoration: InputDecoration(
                        hintText: '0',
                        hintStyle: TextStyle(fontSize: 22, color: Colors.grey.shade400),
                        suffixText: '₽',
                        suffixStyle: const TextStyle(fontSize: 18, color: Color(0xFF7A8299)),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Description
                  _Label('Описание'),
                  const SizedBox(height: 8),
                  _FieldBox(
                    child: TextField(
                      controller: _descCtrl,
                      style: const TextStyle(fontSize: 15),
                      decoration: const InputDecoration(
                        hintText: 'Например: Столовая ГУК',
                        hintStyle: TextStyle(color: Color(0xFF7A8299)),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Budget
                  _Label('Бюджет (необязательно)'),
                  const SizedBox(height: 8),
                  _PickerTile(
                    label: _selectedBudget != null ? _selectedBudget!.name : 'Не выбран',
                    icon: Icons.account_balance_wallet_outlined,
                    iconColor: _selectedBudget != null ? AppColors.blue : const Color(0xFF7A8299),
                    hasValue: _selectedBudget != null,
                    onTap: () => _pickBudget(),
                    onClear: _selectedBudget != null
                        ? () => setState(() {
                              _selectedBudget = null;
                              _selectedCategory = null;
                            })
                        : null,
                  ),
                  const SizedBox(height: 16),

                  // Category (depends on budget)
                  _Label(_selectedBudget != null ? 'Категория (необязательно)' : 'Категория'),
                  const SizedBox(height: 8),
                  _PickerTile(
                    label: _selectedBudget == null
                        ? 'Сначала выберите бюджет'
                        : (_selectedCategory?.name ?? 'Не выбрана'),
                    icon: _selectedCategory != null
                        ? kCategoryIcons[_selectedCategory!.icon] ?? Icons.category
                        : Icons.label_outline,
                    iconColor: _selectedCategory != null
                        ? _selectedCategory!.color.toColor()
                        : const Color(0xFF7A8299),
                    hasValue: _selectedCategory != null,
                    enabled: _selectedBudget != null,
                    onTap: () => _pickCategory(),
                    onClear: _selectedCategory != null
                        ? () => setState(() => _selectedCategory = null)
                        : null,
                  ),
                  const SizedBox(height: 16),

                  // Date
                  _Label('Дата'),
                  const SizedBox(height: 8),
                  _PickerTile(
                    label: _formatDate(_date),
                    icon: Icons.calendar_today_outlined,
                    iconColor: AppColors.blue,
                    hasValue: true,
                    onTap: _pickDate,
                  ),

                  // ── Transaction history ──────────────────────────────────
                  transState.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                    data: (txns) {
                      if (txns.isEmpty) return const SizedBox.shrink();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 28),
                          const Divider(height: 1, color: Color(0xFFDDE2EC)),
                          const SizedBox(height: 16),
                          _Label('История транзакций'),
                          const SizedBox(height: 8),
                          ...txns.map((tx) => _TransactionTile(
                            transaction: tx,
                            onDelete: () => ref
                                .read(transactionNotifierProvider.notifier)
                                .deleteTransaction(tx.uuid),
                          )),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // ── Save button ──────────────────────────────────────────────────
          Container(
            padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.of(context).padding.bottom + 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFDDE2EC))),
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text(
                        'Сохранить',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickCategory() async {
    if (_selectedBudget == null) return;
    final limits = await BudgetRepository().getLimitsForBudget(_selectedBudget!.id);
    if (!mounted) return;

    if (limits.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('В этом бюджете нет категорий с лимитами')),
      );
      return;
    }

    final categories = limits
        .map((l) => Category(
              id: l.categoryId,
              name: l.categoryName,
              icon: l.categoryIcon,
              color: l.categoryColor,
              isDefault: false,
            ))
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _CategorySheet(
        categories: categories,
        onSelect: (cat) => setState(() => _selectedCategory = cat),
      ),
    );
  }

  void _pickBudget() {
    final budgetState = ref.read(budgetNotifierProvider);
    budgetState.whenData((budgets) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => _BudgetSheet(
          budgets: budgets,
          onSelect: (b) => setState(() {
            _selectedBudget = b;
            _selectedCategory = null;
          }),
        ),
      );
    });
  }

  static String _formatDate(DateTime dt) {
    const months = [
      'января', 'февраля', 'марта', 'апреля', 'мая', 'июня',
      'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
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

class _FieldBox extends StatelessWidget {
  final Widget child;
  const _FieldBox({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFDDE2EC)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}

class _TypeSelector extends StatelessWidget {
  final TransactionType selected;
  final ValueChanged<TransactionType> onSelect;

  const _TypeSelector({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final types = [
      (TransactionType.expense, 'Расход', AppColors.red),
      (TransactionType.income, 'Доход', AppColors.green),
      (TransactionType.transfer, 'Перевод', AppColors.blue),
    ];

    return Row(
      children: types.map((entry) {
        final (type, label, color) = entry;
        final active = selected == type;
        return Expanded(
          child: GestureDetector(
            onTap: () => onSelect(type),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: active ? color.withOpacity(0.1) : Colors.white,
                border: Border.all(
                  color: active ? color : const Color(0xFFDDE2EC),
                  width: active ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                  color: active ? color : const Color(0xFF7A8299),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _PickerTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color iconColor;
  final bool hasValue;
  final VoidCallback onTap;
  final VoidCallback? onClear;
  final bool enabled;

  const _PickerTile({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.hasValue,
    required this.onTap,
    this.onClear,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.45,
      child: IgnorePointer(
        ignoring: !enabled,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: hasValue ? AppColors.blueLight : Colors.white,
          border: Border.all(
            color: hasValue ? AppColors.blue : const Color(0xFFDDE2EC),
            width: hasValue ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: iconColor),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: hasValue ? FontWeight.w600 : FontWeight.w400,
                  color: hasValue ? const Color(0xFF0F1A2E) : const Color(0xFF7A8299),
                ),
              ),
            ),
            if (onClear != null)
              GestureDetector(
                onTap: onClear,
                child: const Icon(Icons.close, size: 16, color: Color(0xFF7A8299)),
              )
            else
              const Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: Color(0xFF7A8299)),
          ],
        ),
          ),
        ),
      ),
    );
  }
}

class _CategorySheet extends StatelessWidget {
  final List<Category> categories;
  final ValueChanged<Category> onSelect;

  const _CategorySheet({required this.categories, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.of(context).size.height * 0.6;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxH),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 8, 8),
            child: Row(
              children: [
                const Expanded(
                  child: Text('Категория', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
                IconButton(icon: const Icon(Icons.close, size: 20), onPressed: () => Navigator.pop(context)),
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
                  title: Text(cat.name, style: const TextStyle(fontSize: 14)),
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

class _TransactionTile extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback onDelete;

  const _TransactionTile({required this.transaction, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    final isExpense = transaction.type == TransactionType.expense;
    final amountColor = isIncome ? AppColors.green : isExpense ? AppColors.red : AppColors.blue;
    final sign = isIncome ? '+' : isExpense ? '−' : '→';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFDDE2EC)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.description,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                if (transaction.categoryName != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    transaction.categoryName!,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF7A8299)),
                  ),
                ],
              ],
            ),
          ),
          Text(
            '$sign ${transaction.amount.toStringAsFixed(0)} ₽',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: amountColor),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 18, color: Color(0xFFB0BAD0)),
            padding: const EdgeInsets.all(6),
            constraints: const BoxConstraints(),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

class _BudgetSheet extends StatelessWidget {
  final List<Budget> budgets;
  final ValueChanged<Budget> onSelect;

  const _BudgetSheet({required this.budgets, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.of(context).size.height * 0.5;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxH),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 8, 8),
            child: Row(
              children: [
                const Expanded(
                  child: Text('Бюджет', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
                IconButton(icon: const Icon(Icons.close, size: 20), onPressed: () => Navigator.pop(context)),
              ],
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: ListView.builder(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 16),
              itemCount: budgets.length,
              itemBuilder: (_, i) {
                final b = budgets[i];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                  leading: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.blueLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.account_balance_wallet_outlined, size: 18, color: AppColors.blue),
                  ),
                  title: Text(b.name, style: const TextStyle(fontSize: 14)),
                  subtitle: Text(formatMonthFull(b.month), style: const TextStyle(fontSize: 12, color: Color(0xFF7A8299))),
                  onTap: () {
                    onSelect(b);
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
