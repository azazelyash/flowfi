import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../controllers/audio_controller.dart';
import '../../controllers/category_controller.dart';
import '../../controllers/currency_controller.dart';
import '../../controllers/salary_controller.dart';
import '../../controllers/transaction_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../data/datasources/salary_local_data_source.dart';
import '../../data/models/category_model.dart';
import '../../data/models/enums.dart';
import '../../data/models/fixed_expense_model.dart';
import '../../data/models/transaction_model.dart';
import '../widgets/bouncy_pressable.dart';
import '../widgets/custom_date_picker_modal.dart';
import '../widgets/custom_toast.dart';

class AddTransactionScreen extends HookConsumerWidget {
  final TransactionModel? initialTransaction;
  final FixedExpenseModel? prefilledFixedExpense;

  const AddTransactionScreen({
    super.key,
    this.initialTransaction,
    this.prefilledFixedExpense,
  });

  static Future<void> navigate(
    BuildContext context, {
    TransactionModel? initialTransaction,
    FixedExpenseModel? prefilledFixedExpense,
  }) {
    return Navigator.of(context).push<void>(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => AddTransactionScreen(
          initialTransaction: initialTransaction,
          prefilledFixedExpense: prefilledFixedExpense,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final tween = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).chain(CurveTween(curve: Curves.easeOutCubic));
          return SlideTransition(position: animation.drive(tween), child: child);
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEditing = initialTransaction != null;

    final typeState = useState<TransactionType>(
      initialTransaction != null
          ? (initialTransaction!.type == TransactionType.savings
              ? TransactionType.expense
              : initialTransaction!.type)
          : TransactionType.expense,
    );

    final amountState = useState<String>(
      initialTransaction != null
          ? (initialTransaction!.amount.truncateToDouble() == initialTransaction!.amount
              ? initialTransaction!.amount.toInt().toString()
              : initialTransaction!.amount.toStringAsFixed(2))
          : (prefilledFixedExpense != null
              ? (prefilledFixedExpense!.amount.truncateToDouble() == prefilledFixedExpense!.amount
                  ? prefilledFixedExpense!.amount.toInt().toString()
                  : prefilledFixedExpense!.amount.toStringAsFixed(2))
              : '0'),
    );

    final categories = ref.watch(categoryControllerProvider);
    final initialCategoryId = useMemoized(() {
      if (initialTransaction != null) return initialTransaction!.categoryId;
      if (prefilledFixedExpense != null) {
        if (categories.any((c) => c.id == prefilledFixedExpense!.categoryId)) {
          return prefilledFixedExpense!.categoryId;
        }
        final lower = prefilledFixedExpense!.name.toLowerCase();
        if (lower.contains('rent')) return 'rent';
        if (lower.contains('emi') || lower.contains('loan')) return 'emi';
        if (lower.contains('bill') || lower.contains('util')) return 'rent';
        if (lower.contains('gym') || lower.contains('sub')) return 'personal';
        return 'misc';
      }
      return null;
    }, [initialTransaction?.categoryId, prefilledFixedExpense?.id, categories]);

    final selectedCategoryState = useState<String?>(initialCategoryId);
    final selectedDateState = useState<DateTime>(initialTransaction?.date ?? DateTime.now());
    final noteController = useTextEditingController(
      text: initialTransaction?.note ?? (prefilledFixedExpense?.name ?? ''),
    );
    final noteFocusNode = useFocusNode();

    final salaryState = ref.watch(salaryPlannerProvider);
    final initialFixedId = useMemoized(() {
      if (prefilledFixedExpense != null) return prefilledFixedExpense!.id;
      if (initialTransaction == null) return null;
      return const SalaryLocalDataSource().getTxFixedLinks()[initialTransaction!.id];
    }, [initialTransaction?.id, prefilledFixedExpense?.id]);
    final selectedFixedExpenseState = useState<String?>(initialFixedId);
    final filteredCategories = categories.where((c) => c.type == typeState.value).toList();

    useEffect(() {
      if (filteredCategories.isNotEmpty && selectedCategoryState.value == null) {
        selectedCategoryState.value = filteredCategories.first.id;
      }
      return null;
    }, [typeState.value]);

    void onKeyTap(String value) {
      if (value == '<') {
        if (amountState.value.length > 1) {
          amountState.value = amountState.value.substring(0, amountState.value.length - 1);
        } else {
          amountState.value = '0';
        }
      } else if (value == '.') {
        if (!amountState.value.contains('.')) amountState.value += '.';
      } else {
        amountState.value = amountState.value == '0' ? value : amountState.value + value;
      }
    }

    Future<void> submitTransaction() async {
      final double? parsedAmount = double.tryParse(amountState.value);
      if (parsedAmount == null || parsedAmount <= 0) return;
      if (selectedCategoryState.value == null) return;

      final newTx = TransactionModel(id: isEditing ? initialTransaction!.id : const Uuid().v4(), amount: parsedAmount, type: typeState.value, categoryId: selectedCategoryState.value!, date: selectedDateState.value, note: noteController.text.trim(), status: TransactionStatus.confirmed);

      await ref.read(transactionControllerProvider.notifier).addTransaction(newTx);
      if (selectedFixedExpenseState.value != null) {
        await ref.read(salaryPlannerProvider.notifier).linkTransactionToFixedExpense(newTx.id, selectedFixedExpenseState.value!);
      }
      await ref.read(audioControllerProvider.notifier).playExpenseAddedChime();

      if (context.mounted) {
        Navigator.of(context).pop();
        CustomToast.show(context, message: isEditing ? 'Transaction updated' : 'Transaction logged', icon: Icons.check_circle_rounded);
      }
    }

    final currencySymbol = ref.watch(currencySymbolProvider);
    final isExpense = typeState.value == TransactionType.expense;
    final activeColor = isExpense ? AppColors.expenseRed : AppColors.incomeGreen;
    final systemBottomPad = MediaQuery.of(context).padding.bottom;

    final selectedCategory = filteredCategories.isEmpty ? null : filteredCategories.firstWhere((c) => c.id == selectedCategoryState.value, orElse: () => filteredCategories.first);

    return GestureDetector(
      onTap: noteFocusNode.unfocus,
      child: Scaffold(
        // resizeToAvoidBottomInset: false means the body never reflows during
        // IME animation — zero layout jank. The keyboard overlaps the custom
        // keypad area, which is already opacity:0 + IgnorePointer when focused.
        resizeToAvoidBottomInset: false,
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          leadingWidth: 52.w,
          leading: BouncyPressable(
            onTap: () => Navigator.of(context).pop(),
            child: Padding(
              padding: EdgeInsets.only(left: 16.w),
              child: Icon(Icons.close_rounded, color: AppColors.textSecondary, size: 22.sp),
            ),
          ),
          title: Text(
            isEditing ? 'Edit Transaction' : 'Log Transaction',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 16.sp, fontWeight: FontWeight.w700),
          ),
        ),
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Type Toggle ────────────────────────────────────────────────
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 0),
                child: _TypeToggle(
                  isExpense: isExpense,
                  onExpense: () {
                    noteFocusNode.unfocus();
                    typeState.value = TransactionType.expense;
                    selectedCategoryState.value = null;
                  },
                  onIncome: () {
                    noteFocusNode.unfocus();
                    typeState.value = TransactionType.income;
                    selectedCategoryState.value = null;
                  },
                ),
              ),

              // ── Amount + Metadata (fills available space) ──────────────────
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Amount hero
                      _AmountHero(amount: amountState.value, currencySymbol: currencySymbol, activeColor: activeColor),

                      // Date + Category + Note — grouped so spaceEvenly
                      // treats them as a single block (no large gap between).
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              _DateChip(
                                date: selectedDateState.value,
                                onTap: () {
                                  noteFocusNode.unfocus();
                                  CustomDatePickerModal.show(context, initialDate: selectedDateState.value, onDateSelected: (p) => selectedDateState.value = p);
                                },
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: _CategoryChip(
                                  selectedCategory: selectedCategory,
                                  activeColor: activeColor,
                                  onTap: () {
                                    noteFocusNode.unfocus();
                                    _showCategorySheet(context, categories: filteredCategories, selectedId: selectedCategoryState.value, activeColor: activeColor, onSelected: (id) => selectedCategoryState.value = id);
                                  },
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 10.h),
                          _NoteField(controller: noteController, focusNode: noteFocusNode, activeColor: activeColor),
                          if (isExpense && salaryState.fixedExpenses.isNotEmpty) ...[
                            SizedBox(height: 8.h),
                            _FixedExpenseChipRow(
                              fixedExpenses: salaryState.fixedExpenses,
                              selectedId: selectedFixedExpenseState.value,
                              onSelected: (feId) {
                                selectedFixedExpenseState.value = feId;
                                if (feId != null) {
                                  final fe = salaryState.fixedExpenses.firstWhere((e) => e.id == feId);
                                  if (noteController.text.trim().isEmpty) {
                                    noteController.text = fe.name;
                                  }
                                  if (amountState.value == '0') {
                                    amountState.value = fe.amount.truncateToDouble() == fe.amount
                                        ? fe.amount.toInt().toString()
                                        : fe.amount.toStringAsFixed(2);
                                  }
                                }
                              },
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // ── Custom Keypad + Save ─────────────────────────────────────
              // Rendered directly — no AnimatedOpacity, no state listener.
              // With resizeToAvoidBottomInset: false the system keyboard simply
              // overlays this panel; Flutter does zero work during IME open/close.
              _KeypadPanel(onKeyTap: onKeyTap, onSubmit: submitTransaction, isEditing: isEditing, activeColor: activeColor, systemBottomPad: systemBottomPad),
            ],
          ),
        ),
      ),
    );
  }

  void _showCategorySheet(BuildContext context, {required List<CategoryModel> categories, required String? selectedId, required Color activeColor, required ValueChanged<String> onSelected}) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _CategorySheet(
        categories: categories,
        selectedId: selectedId,
        activeColor: activeColor,
        onSelected: (id) {
          onSelected(id);
          Navigator.of(context).pop();
        },
      ),
    );
  }
}

// ─── Type Toggle ──────────────────────────────────────────────────────────────

class _TypeToggle extends StatelessWidget {
  final bool isExpense;
  final VoidCallback onExpense;
  final VoidCallback onIncome;

  const _TypeToggle({required this.isExpense, required this.onExpense, required this.onIncome});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(3.r),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.cardBorder, width: 1.w),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ToggleTab(label: 'EXPENSE', isSelected: isExpense, color: AppColors.expenseRed, onTap: onExpense),
          ),
          Expanded(
            child: _ToggleTab(label: 'INCOME', isSelected: !isExpense, color: AppColors.incomeGreen, onTap: onIncome),
          ),
        ],
      ),
    );
  }
}

class _ToggleTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _ToggleTab({required this.label, required this.isSelected, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BouncyPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(vertical: 10.h),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: isSelected ? color : Colors.transparent, borderRadius: BorderRadius.circular(11.r)),
        child: Text(
          label,
          style: TextStyle(color: isSelected ? AppColors.background : AppColors.textSecondary, fontSize: 12.sp, fontWeight: FontWeight.w800, letterSpacing: 0.4),
        ),
      ),
    );
  }
}

// ─── Amount Hero ──────────────────────────────────────────────────────────────

class _AmountHero extends StatelessWidget {
  final String amount;
  final String currencySymbol;
  final Color activeColor;

  const _AmountHero({required this.amount, required this.currencySymbol, required this.activeColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'AMOUNT',
          style: TextStyle(color: AppColors.textMuted, fontSize: 10.sp, fontWeight: FontWeight.w700, letterSpacing: 1.6),
        ),
        SizedBox(height: 8.h),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 10.h),
                child: Text(
                  currencySymbol,
                  style: TextStyle(color: activeColor.withValues(alpha: 0.75), fontSize: 28.sp, fontWeight: FontWeight.w700),
                ),
              ),
              SizedBox(width: 2.w),
              Text(
                amount,
                style: TextStyle(color: activeColor, fontSize: 58.sp, fontWeight: FontWeight.w800, letterSpacing: -1, height: 1.0),
              ),
            ],
          ),
        ),
        SizedBox(height: 12.h),
        Container(
          height: 1.5.h,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [Colors.transparent, activeColor.withValues(alpha: 0.4), activeColor.withValues(alpha: 0.4), Colors.transparent], stops: const [0.0, 0.2, 0.8, 1.0]),
          ),
        ),
      ],
    );
  }
}

// ─── Date Chip ────────────────────────────────────────────────────────────────

class _DateChip extends StatelessWidget {
  final DateTime date;
  final VoidCallback onTap;

  const _DateChip({required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BouncyPressable(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColors.cardBorder, width: 1.w),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.calendar_today_rounded, color: AppColors.accentGreen, size: 13.sp),
            SizedBox(width: 6.w),
            Text(
              DateFormat('d MMM yy').format(date),
              style: TextStyle(color: AppColors.textPrimary, fontSize: 12.sp, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Category Chip ────────────────────────────────────────────────────────────

class _CategoryChip extends StatelessWidget {
  final CategoryModel? selectedCategory;
  final Color activeColor;
  final VoidCallback onTap;

  const _CategoryChip({required this.selectedCategory, required this.activeColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BouncyPressable(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColors.cardBorder, width: 1.w),
        ),
        child: Row(
          children: [
            Icon(Icons.label_rounded, color: activeColor, size: 13.sp),
            SizedBox(width: 6.w),
            Expanded(
              child: Text(
                selectedCategory?.name ?? 'Category',
                style: TextStyle(color: selectedCategory != null ? AppColors.textPrimary : AppColors.textMuted, fontSize: 12.sp, fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(Icons.expand_more_rounded, color: AppColors.textMuted, size: 16.sp),
          ],
        ),
      ),
    );
  }
}

// ─── Note Field ───────────────────────────────────────────────────────────────

class _NoteField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final Color activeColor;

  const _NoteField({required this.controller, required this.focusNode, required this.activeColor});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      style: TextStyle(color: AppColors.textPrimary, fontSize: 13.sp),
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => focusNode.unfocus(),
      decoration: InputDecoration(
        hintText: 'Add a note  (e.g. Groceries, Coffee…)',
        hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 12.sp),
        prefixIcon: Icon(Icons.edit_note_rounded, color: AppColors.textMuted, size: 18.sp),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: activeColor, width: 1.5.w),
        ),
      ),
    );
  }
}

// ─── Category Bottom Sheet ────────────────────────────────────────────────────

class _CategorySheet extends StatelessWidget {
  final List<CategoryModel> categories;
  final String? selectedId;
  final Color activeColor;
  final ValueChanged<String> onSelected;

  const _CategorySheet({required this.categories, required this.selectedId, required this.activeColor, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          border: Border.all(color: AppColors.cardBorder, width: 1.w),
        ),
        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 36.w,
                height: 3.h,
                decoration: BoxDecoration(color: AppColors.cardBorder, borderRadius: BorderRadius.circular(2.r)),
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              'SELECT CATEGORY',
              style: TextStyle(color: AppColors.textMuted, fontSize: 10.sp, fontWeight: FontWeight.w700, letterSpacing: 1.4),
            ),
            SizedBox(height: 14.h),
            Wrap(
              spacing: 10.w,
              runSpacing: 10.h,
              children: categories.map((cat) {
                final isSelected = cat.id == selectedId;
                return BouncyPressable(
                  onTap: () => onSelected(cat.id),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                    decoration: BoxDecoration(
                      color: isSelected ? activeColor : AppColors.background,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: isSelected ? activeColor : AppColors.cardBorder, width: 1.w),
                    ),
                    child: Text(
                      cat.name,
                      style: TextStyle(color: isSelected ? AppColors.background : AppColors.textPrimary, fontSize: 13.sp, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500),
                    ),
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: MediaQuery.of(context).padding.bottom),
          ],
        ),
      ),
    );
  }
}

// ─── Keypad Panel ─────────────────────────────────────────────────────────────

class _KeypadPanel extends StatelessWidget {
  final ValueChanged<String> onKeyTap;
  final VoidCallback onSubmit;
  final bool isEditing;
  final Color activeColor;
  final double systemBottomPad;

  const _KeypadPanel({required this.onKeyTap, required this.onSubmit, required this.isEditing, required this.activeColor, required this.systemBottomPad});

  @override
  Widget build(BuildContext context) {
    final bottomInset = math.max(systemBottomPad, 18.h) + 16.h;

    return SafeArea(
      top: false,
      minimum: EdgeInsets.only(bottom: 12.h),
      child: Container(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, bottomInset),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.55),
          border: Border(
            top: BorderSide(color: AppColors.cardBorder, width: 1.w),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Keypad(onKeyTap: onKeyTap),
            SizedBox(height: 10.h),
            _SaveButton(onSubmit: onSubmit, isEditing: isEditing, activeColor: activeColor),
          ],
        ),
      ),
    );
  }
}

// ─── Numeric Keypad ───────────────────────────────────────────────────────────

class _Keypad extends StatelessWidget {
  final ValueChanged<String> onKeyTap;

  const _Keypad({required this.onKeyTap});

  @override
  Widget build(BuildContext context) {
    const keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '.', '0', '<'];

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      childAspectRatio: 2.0,
      crossAxisSpacing: 8.w,
      mainAxisSpacing: 6.h,
      children: keys.map((key) {
        return BouncyPressable(
          onTap: () => onKeyTap(key),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: AppColors.cardBorder, width: 1.w),
            ),
            child: key == '<'
                ? Icon(Icons.backspace_outlined, color: AppColors.textPrimary, size: 16.sp)
                : Text(
                    key,
                    style: TextStyle(color: AppColors.textPrimary, fontSize: 18.sp, fontWeight: FontWeight.w600),
                  ),
          ),
        );
      }).toList(),
    );
  }
}

// ─── Save Button ──────────────────────────────────────────────────────────────

class _SaveButton extends StatelessWidget {
  final VoidCallback onSubmit;
  final bool isEditing;
  final Color activeColor;

  const _SaveButton({required this.onSubmit, required this.isEditing, required this.activeColor});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52.h,
      child: BouncyPressable(
        onTap: onSubmit,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: activeColor,
            borderRadius: BorderRadius.circular(14.r),
            boxShadow: [BoxShadow(color: activeColor.withValues(alpha: 0.28), blurRadius: 16.r, offset: Offset(0, 4.h))],
          ),
          child: Text(
            isEditing ? 'UPDATE TRANSACTION' : 'SAVE TRANSACTION',
            style: TextStyle(color: AppColors.background, fontSize: 14.sp, fontWeight: FontWeight.w800, letterSpacing: 0.6),
          ),
        ),
      ),
    );
  }
}

// ─── Fixed Expense Chip Row ──────────────────────────────────────────────────

class _FixedExpenseChipRow extends StatelessWidget {
  final List<FixedExpenseModel> fixedExpenses;
  final String? selectedId;
  final ValueChanged<String?> onSelected;

  const _FixedExpenseChipRow({
    required this.fixedExpenses,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: fixedExpenses.length + 1,
        separatorBuilder: (_, __) => SizedBox(width: 6.w),
        itemBuilder: (context, idx) {
          if (idx == 0) {
            final isNone = selectedId == null;
            return BouncyPressable(
              onTap: () => onSelected(null),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: isNone ? AppColors.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(
                    color: isNone ? AppColors.primary : AppColors.cardBorder,
                    width: 1.w,
                  ),
                ),
                child: Center(
                  child: Text(
                    'Regular',
                    style: TextStyle(
                      color: isNone ? AppColors.primary : AppColors.textMuted,
                      fontSize: 11.sp,
                      fontWeight: isNone ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            );
          }

          final fe = fixedExpenses[idx - 1];
          final isSelected = selectedId == fe.id;

          return BouncyPressable(
            onTap: () => onSelected(isSelected ? null : fe.id),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withValues(alpha: 0.18)
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.cardBorder,
                  width: 1.w,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.repeat_rounded,
                    size: 13.sp,
                    color: isSelected ? AppColors.primary : AppColors.textMuted,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    fe.name,
                    style: TextStyle(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontSize: 11.sp,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
