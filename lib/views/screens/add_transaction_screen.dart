import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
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

class AddTransactionScreen extends HookConsumerWidget {
  final TransactionModel? initialTransaction;

  const AddTransactionScreen({super.key, this.initialTransaction});

  static Future<void> navigate(BuildContext context, {TransactionModel? initialTransaction}) {
    return Navigator.of(context).push<void>(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            AddTransactionScreen(initialTransaction: initialTransaction),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final tween = Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).chain(CurveTween(curve: Curves.easeOutCubic));
          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 320),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEditing = initialTransaction != null;

    final typeState = useState<TransactionType>(
      (initialTransaction?.type == TransactionType.savings)
          ? TransactionType.expense
          : (initialTransaction?.type ?? TransactionType.expense),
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
    final noteFocusNode = useFocusNode();
    final isNoteFocused = useState<bool>(false);

    useEffect(() {
      void listener() {
        isNoteFocused.value = noteFocusNode.hasFocus;
      }
      noteFocusNode.addListener(listener);
      return () => noteFocusNode.removeListener(listener);
    }, [noteFocusNode]);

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

    final currencySymbol = ref.watch(currencySymbolProvider);
    final isExpense = typeState.value == TransactionType.expense;
    final activeColor = isExpense ? AppColors.expenseRed : AppColors.incomeGreen;

    return GestureDetector(
      onTap: () {
        noteFocusNode.unfocus();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.close_rounded, color: AppColors.textPrimary, size: 22.sp),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            isEditing ? 'Edit Transaction' : 'Log Transaction',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            Padding(
              padding: EdgeInsets.only(right: 16.w),
              child: Center(
                child: BouncyPressable(
                  onTap: submitTransaction,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
                    decoration: BoxDecoration(
                      color: AppColors.accentGreen,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      isEditing ? 'UPDATE' : 'SAVE',
                      style: TextStyle(
                        color: AppColors.background,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                  child: Column(
                    children: [
                      // Type Segmented Switcher (EXPENSE & INCOME)
                      Container(
                        padding: EdgeInsets.all(4.r),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(color: AppColors.cardBorder, width: 1.w),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _TypeTab(
                                label: 'EXPENSE',
                                isSelected: isExpense,
                                color: AppColors.expenseRed,
                                onTap: () {
                                  noteFocusNode.unfocus();
                                  typeState.value = TransactionType.expense;
                                  selectedCategoryState.value = null;
                                },
                              ),
                            ),
                            Expanded(
                              child: _TypeTab(
                                label: 'INCOME',
                                isSelected: !isExpense,
                                color: AppColors.incomeGreen,
                                onTap: () {
                                  noteFocusNode.unfocus();
                                  typeState.value = TransactionType.income;
                                  selectedCategoryState.value = null;
                                },
                              ),
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 350.ms)
                          .slideY(begin: 0.08, end: 0, duration: 350.ms, curve: Curves.easeOutCubic),

                      SizedBox(height: 20.h),

                      // Hero Amount Display Card
                      BouncyPressable(
                        onTap: () => noteFocusNode.unfocus(),
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 16.w),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(24.r),
                            border: Border.all(color: AppColors.cardBorder, width: 1.w),
                          ),
                          child: Column(
                            children: [
                              Text(
                                'AMOUNT',
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '$currencySymbol${amountState.value}',
                                  style: TextStyle(
                                    color: activeColor,
                                    fontSize: 44.sp,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 380.ms, delay: 60.ms)
                          .slideY(begin: 0.08, end: 0, duration: 380.ms, curve: Curves.easeOutCubic),

                      SizedBox(height: 18.h),

                      // Date Chip Selector
                      BouncyPressable(
                        onTap: () {
                          noteFocusNode.unfocus();
                          CustomDatePickerModal.show(
                            context,
                            initialDate: selectedDateState.value,
                            onDateSelected: (picked) {
                              selectedDateState.value = picked;
                            },
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(color: AppColors.cardBorder, width: 1.w),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.calendar_today_rounded, color: AppColors.accentGreen, size: 16.sp),
                              SizedBox(width: 8.w),
                              Text(
                                DateFormat('EEEE, d MMM yyyy').format(selectedDateState.value),
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(width: 4.w),
                              Icon(Icons.arrow_drop_down_rounded, color: AppColors.textMuted, size: 20.sp),
                            ],
                          ),
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 400.ms, delay: 120.ms)
                          .slideY(begin: 0.08, end: 0, duration: 400.ms, curve: Curves.easeOutCubic),

                      SizedBox(height: 20.h),

                      // Category Selector Section Title
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'CATEGORY',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                      SizedBox(height: 10.h),

                      // Horizontal Category Selector Chips
                      SizedBox(
                        height: 44.h,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: filteredCategories.length,
                          itemBuilder: (context, index) {
                            final cat = filteredCategories[index];
                            final isSelected = selectedCategoryState.value == cat.id;

                            return Padding(
                              padding: EdgeInsets.only(right: 8.w),
                              child: BouncyPressable(
                                onTap: () {
                                  noteFocusNode.unfocus();
                                  selectedCategoryState.value = cat.id;
                                },
                                child: Container(
                                  alignment: Alignment.center,
                                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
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
                                      fontSize: 13.sp,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 420.ms, delay: 180.ms)
                          .slideY(begin: 0.08, end: 0, duration: 420.ms, curve: Curves.easeOutCubic),

                      SizedBox(height: 20.h),

                      // Note Input TextField
                      TextField(
                        controller: noteController,
                        focusNode: noteFocusNode,
                        style: TextStyle(color: AppColors.textPrimary, fontSize: 13.sp),
                        decoration: InputDecoration(
                          hintText: 'Add note (e.g. Groceries, Coffee)...',
                          hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 12.sp),
                          prefixIcon: Icon(Icons.edit_note_rounded, color: AppColors.textMuted, size: 20.sp),
                          filled: true,
                          fillColor: AppColors.surface,
                          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16.r),
                            borderSide: const BorderSide(color: AppColors.cardBorder),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16.r),
                            borderSide: const BorderSide(color: AppColors.cardBorder),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16.r),
                            borderSide: BorderSide(color: AppColors.accentGreen, width: 1.5.w),
                          ),
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 440.ms, delay: 240.ms)
                          .slideY(begin: 0.08, end: 0, duration: 440.ms, curve: Curves.easeOutCubic),

                      SizedBox(height: 16.h),
                    ],
                  ),
                ),
              ),

              // Integrated Custom Keypad (hidden automatically when Note input field is focused)
              if (!isNoteFocused.value)
                Container(
                  padding: EdgeInsets.only(
                    left: 20.w,
                    right: 20.w,
                    top: 12.h,
                    bottom: 16.h +
                        (MediaQuery.of(context).viewPadding.bottom > 0
                            ? MediaQuery.of(context).viewPadding.bottom
                            : 8.h),
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface.withOpacity(0.5),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
                    border: Border.all(color: AppColors.cardBorder, width: 1.w),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _Keypad(onKeyTap: onKeyTap),
                      SizedBox(height: 12.h),
                      SizedBox(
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
                                  blurRadius: 14.r,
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
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(duration: 460.ms, delay: 300.ms)
                    .slideY(begin: 0.08, end: 0, duration: 460.ms, curve: Curves.easeOutCubic),
            ],
          ),
        ),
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
        padding: EdgeInsets.symmetric(vertical: 11.h),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.background : AppColors.textSecondary,
            fontSize: 12.sp,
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

    return GridView.builder(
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
    );
  }
}
