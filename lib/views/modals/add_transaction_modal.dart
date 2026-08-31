import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../controllers/audio_controller.dart';
import '../../controllers/category_controller.dart';
import '../../controllers/currency_controller.dart';
import '../../controllers/transaction_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/enums.dart';
import '../../data/models/transaction_model.dart';
import '../widgets/bouncy_pressable.dart';
import '../widgets/custom_date_picker_modal.dart';
import '../widgets/custom_toast.dart';

class AddTransactionModal extends HookConsumerWidget {
  final TransactionModel? initialTransaction;

  const AddTransactionModal({super.key, this.initialTransaction});

  static Future<void> show(BuildContext context, {TransactionModel? initialTransaction}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTransactionModal(initialTransaction: initialTransaction),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEditing = initialTransaction != null;

    final typeState = useState<TransactionType>(
      initialTransaction?.type ?? TransactionType.expense,
    );
    final amountState = useState<String>(
      initialTransaction != null
          ? (initialTransaction!.amount.truncateToDouble() == initialTransaction!.amount
              ? initialTransaction!.amount.toInt().toString()
              : initialTransaction!.amount.toStringAsFixed(2))
          : '0',
    );
    final selectedCategoryState = useState<String?>(
      initialTransaction?.categoryId,
    );
    final selectedDateState = useState<DateTime>(
      initialTransaction?.date ?? DateTime.now(),
    );
    final noteController = useTextEditingController(
      text: initialTransaction?.note ?? '',
    );

    final categories = ref.watch(categoryControllerProvider);
    final filteredCategories = categories.where((c) => c.type == typeState.value).toList();

    useEffect(() {
      if (filteredCategories.isNotEmpty && selectedCategoryState.value == null) {
        selectedCategoryState.value = filteredCategories.first.id;
      }
      return null;
    }, [typeState.value, filteredCategories]);

    void onKeyTap(String value) {
      if (value == '<') {
        if (amountState.value.length > 1) {
          amountState.value = amountState.value.substring(0, amountState.value.length - 1);
        } else {
          amountState.value = '0';
        }
      } else if (value == '.') {
        if (!amountState.value.contains('.')) {
          amountState.value += '.';
        }
      } else {
        if (amountState.value == '0') {
          amountState.value = value;
        } else {
          amountState.value += value;
        }
      }
    }

    Future<void> submitTransaction() async {
      final double? parsedAmount = double.tryParse(amountState.value);
      if (parsedAmount == null || parsedAmount <= 0) return;
      if (selectedCategoryState.value == null) return;

      final newTx = TransactionModel(
        id: isEditing ? initialTransaction!.id : const Uuid().v4(),
        amount: parsedAmount,
        type: typeState.value,
        categoryId: selectedCategoryState.value!,
        date: selectedDateState.value,
        note: noteController.text.trim(),
        status: TransactionStatus.confirmed,
      );

      await ref.read(transactionControllerProvider.notifier).addTransaction(newTx);
      await ref.read(audioControllerProvider.notifier).playExpenseAddedChime();

      if (context.mounted) {
        Navigator.of(context).pop();
        CustomToast.show(
          context,
          message: isEditing ? 'Transaction updated' : 'Transaction logged',
          icon: Icons.check_circle_rounded,
        );
      }
    }

    return Container(
      height: 0.85.sh,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        border: Border.all(color: AppColors.cardBorder, width: 1.w),
      ),
      child: Column(
        children: [
          SizedBox(height: 12.h),
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: AppColors.cardBorder,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(height: 16.h),

          // Type Switcher Tabs
          Container(
            margin: EdgeInsets.symmetric(horizontal: 20.w),
            padding: EdgeInsets.all(4.r),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _TypeTab(
                    label: 'EXPENSE',
                    isSelected: typeState.value == TransactionType.expense,
                    color: AppColors.expenseRed,
                    onTap: () {
                      typeState.value = TransactionType.expense;
                      selectedCategoryState.value = null;
                    },
                  ),
                ),
                Expanded(
                  child: _TypeTab(
                    label: 'INCOME',
                    isSelected: typeState.value == TransactionType.income,
                    color: AppColors.incomeGreen,
                    onTap: () {
                      typeState.value = TransactionType.income;
                      selectedCategoryState.value = null;
                    },
                  ),
                ),
                Expanded(
                  child: _TypeTab(
                    label: 'SAVINGS',
                    isSelected: typeState.value == TransactionType.savings,
                    color: AppColors.savingsIndigo,
                    onTap: () {
                      typeState.value = TransactionType.savings;
                      selectedCategoryState.value = null;
                    },
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),

          // Amount Display
          Text(
            '${ref.watch(currencySymbolProvider)}${amountState.value}',
            style: TextStyle(
              color: typeState.value == TransactionType.expense
                  ? AppColors.expenseRed
                  : typeState.value == TransactionType.income
                      ? AppColors.incomeGreen
                      : AppColors.savingsIndigo,
              fontSize: 36.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 14.h),

          // Date Selector Chip
          BouncyPressable(
            onTap: () {
              CustomDatePickerModal.show(
                context,
                initialDate: selectedDateState.value,
                onDateSelected: (picked) {
                  selectedDateState.value = picked;
                },
              );
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: AppColors.cardBorder, width: 1.w),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.calendar_today_rounded, color: AppColors.accentGreen, size: 14.sp),
                  SizedBox(width: 6.w),
                  Text(
                    DateFormat('d MMM yyyy').format(selectedDateState.value),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 16.h),

          // Horizontal Category Selector
          SizedBox(
            height: 40.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              itemCount: filteredCategories.length,
              itemBuilder: (context, index) {
                final cat = filteredCategories[index];
                final isSelected = selectedCategoryState.value == cat.id;

                return Padding(
                  padding: EdgeInsets.only(right: 8.w),
                  child: BouncyPressable(
                    onTap: () => selectedCategoryState.value = cat.id,
                    child: Container(
                      alignment: Alignment.center,
                      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.accentGreen : AppColors.surface,
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(
                          color: isSelected ? AppColors.accentGreen : AppColors.cardBorder,
                          width: 1.w,
                        ),
                      ),
                      child: Text(
                        cat.name,
                        style: TextStyle(
                          color: isSelected ? AppColors.background : AppColors.textPrimary,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 14.h),

          // Optional Note Input Field
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: TextField(
              controller: noteController,
              style: TextStyle(color: AppColors.textPrimary, fontSize: 13.sp),
              decoration: InputDecoration(
                hintText: 'Add note (e.g. Starbucks coffee)...',
                hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 12.sp),
                filled: true,
                fillColor: AppColors.surface,
                contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  borderSide: const BorderSide(color: AppColors.cardBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  borderSide: const BorderSide(color: AppColors.cardBorder),
                ),
              ),
            ),
          ),
          SizedBox(height: 16.h),

          // Numeric Keypad Grid
          _Keypad(onKeyTap: onKeyTap),
          SizedBox(height: 16.h),

          // Save Button
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: SizedBox(
              width: double.infinity,
              height: 50.h,
              child: BouncyPressable(
                onTap: submitTransaction,
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.accentGreen,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accentGreen.withOpacity(0.3),
                        blurRadius: 12.r,
                        offset: Offset(0, 4.h),
                      ),
                    ],
                  ),
                  child: Text(
                    isEditing ? 'UPDATE TRANSACTION' : 'SAVE TRANSACTION',
                    style: TextStyle(
                      color: AppColors.background,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 16.h + MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}

class _TypeTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _TypeTab({
    required this.label,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BouncyPressable(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.background : AppColors.textSecondary,
            fontSize: 11.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  final ValueChanged<String> onKeyTap;

  const _Keypad({required this.onKeyTap});

  @override
  Widget build(BuildContext context) {
    final keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '.', '0', '<'];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 2.3,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 10.h,
        ),
        itemCount: keys.length,
        itemBuilder: (context, index) {
          final keyStr = keys[index];
          return BouncyPressable(
            onTap: () => onKeyTap(keyStr),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: AppColors.cardBorder, width: 1.w),
              ),
              child: keyStr == '<'
                  ? Icon(Icons.backspace_rounded, color: AppColors.textPrimary, size: 18.sp)
                  : Text(
                      keyStr,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }
}
