import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:intl/intl.dart';
import '../../controllers/budget_controller.dart';
import '../../controllers/category_controller.dart';
import '../../controllers/currency_controller.dart';
import '../../controllers/summary_controller.dart';
import '../../controllers/transaction_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/budget_model.dart';
import '../modals/avatar_picker_modal.dart';
import '../widgets/bouncy_pressable.dart';
import '../widgets/custom_animated_dialog.dart';
import '../widgets/custom_month_picker_modal.dart';
import '../widgets/custom_toast.dart';
import 'category_transactions_screen.dart';

class CategoriesScreen extends HookConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoryControllerProvider);
    final summary = ref.watch(summaryControllerProvider);
    final budgets = ref.watch(budgetControllerProvider);
    final txState = ref.watch(transactionControllerProvider);
    final selectedMonth = txState.selectedMonth;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Categories & Limits',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 22.sp,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'Manage spending caps and category history',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                  BouncyPressable(
                    onTap: () {
                      CustomMonthPickerModal.show(
                        context,
                        initialDate: selectedMonth,
                        onMonthSelected: (picked) {
                          ref
                              .read(transactionControllerProvider.notifier)
                              .changeMonth(picked);
                        },
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 12.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12.r),
                        border:
                            Border.all(color: AppColors.cardBorder, width: 1.w),
                      ),
                      child: Row(
                        children: [
                          Text(
                            DateFormat('MMM yyyy').format(selectedMonth),
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Icon(Icons.calendar_today_rounded,
                              color: AppColors.accentGreen, size: 14.sp),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),

              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  final catColor = Color(cat.colorHex);

                  // Find spent amount in this category
                  final catTotalItem = summary.categoryTotals.firstWhere(
                    (item) => item.categoryId == cat.id,
                    orElse: () => CategoryTotalItem(categoryId: cat.id, amount: 0),
                  );
                  final spent = catTotalItem.amount;

                  final defaultCap = ref.watch(defaultCategoryCapProvider);
                  // Find budget cap if configured
                  final budget = budgets.firstWhere(
                    (b) => b.categoryId == cat.id,
                    orElse: () => BudgetModel(
                      id: '',
                      categoryId: cat.id,
                      limitAmount: defaultCap,
                      month: DateTime.now().month,
                      year: DateTime.now().year,
                    ),
                  );
                  final limit = budget.monthlyLimit;
                  final progress = limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0;
                  final isOver = spent > limit && limit > 0;

                  final catTxs = txState.confirmedTransactions
                      .where((t) => t.categoryId == cat.id)
                      .toList();

                  return Container(
                    margin: EdgeInsets.only(bottom: 12.h),
                    padding: EdgeInsets.all(16.r),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(color: AppColors.cardBorder, width: 1.w),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: BouncyPressable(
                                onTap: () => CategoryTransactionsScreen.navigate(context, cat),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 40.r,
                                      height: 40.r,
                                      decoration: BoxDecoration(
                                        color: catColor.withOpacity(0.15),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        _getCategoryIcon(cat.iconName),
                                        color: catColor,
                                        size: 20.sp,
                                      ),
                                    ),
                                    SizedBox(width: 14.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            cat.name,
                                            style: TextStyle(
                                              color: AppColors.textPrimary,
                                              fontSize: 15.sp,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            '${ref.watch(currencySymbolProvider)}${spent.toStringAsFixed(0)} spent of ${ref.watch(currencySymbolProvider)}${limit.toStringAsFixed(0)} cap',
                                            style: TextStyle(
                                              color: isOver ? AppColors.expenseRed : AppColors.textSecondary,
                                              fontSize: 11.sp,
                                              fontWeight: isOver ? FontWeight.bold : FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            BouncyPressable(
                              onTap: () {
                                _showEditLimitDialog(
                                  context,
                                  ref,
                                  cat.id,
                                  limit,
                                  ref.read(currencySymbolProvider),
                                  ref.read(defaultCategoryCapProvider),
                                );
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: BorderRadius.circular(10.r),
                                  border: Border.all(color: AppColors.cardBorder, width: 1.w),
                                ),
                                child: Text(
                                  'Set Limit',
                                  style: TextStyle(
                                    color: AppColors.accentGreen,
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4.r),
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor: AppColors.cardBorder,
                            color: isOver
                                ? AppColors.expenseRed
                                : progress > 0.8
                                    ? AppColors.warningYellow
                                    : catColor,
                            minHeight: 6.h,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        BouncyPressable(
                          onTap: () => CategoryTransactionsScreen.navigate(context, cat),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${catTxs.length} transaction${catTxs.length == 1 ? "" : "s"} logged',
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    'View all',
                                    style: TextStyle(
                                      color: AppColors.accentGreen,
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(width: 2.w),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    color: AppColors.accentGreen,
                                    size: 14.sp,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 320.ms, delay: (80 + index * 40).ms)
                      .slideY(begin: 0.08, end: 0, duration: 320.ms, curve: Curves.easeOutCubic);
                },
              ),

              SizedBox(height: 110.h + MediaQuery.of(context).padding.bottom),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditLimitDialog(
    BuildContext context,
    WidgetRef ref,
    String categoryId,
    double currentLimit,
    String currencySymbol,
    double defaultCap,
  ) {
    CustomAnimatedDialog.show(
      context: context,
      title: 'Set Monthly Budget Cap',
      subtitle: 'Adjust spending target for this category',
      icon: Icons.speed_rounded,
      content: _PremiumLimitInput(
        currentLimit: currentLimit,
        currencySymbol: currencySymbol,
        defaultCap: defaultCap,
        onSave: (newLimit) {
          ref.read(budgetControllerProvider.notifier).setCategoryBudget(categoryId, newLimit);
          CustomToast.show(
            context,
            message: 'Budget cap updated to $currencySymbol${newLimit.toStringAsFixed(0)}',
            icon: Icons.check_circle_rounded,
          );
        },
      ),
      actions: [],
    );
  }

  IconData _getCategoryIcon(String iconName) {
    switch (iconName) {
      case 'restaurant':
        return Icons.restaurant_rounded;
      case 'home':
        return Icons.home_rounded;
      case 'directions_car':
        return Icons.directions_car_rounded;
      case 'shopping_bag':
        return Icons.shopping_bag_rounded;
      case 'movie':
        return Icons.movie_rounded;
      case 'account_balance_wallet':
        return Icons.account_balance_wallet_rounded;
      case 'work':
        return Icons.work_rounded;
      case 'trending_up':
        return Icons.trending_up_rounded;
      default:
        return Icons.category_rounded;
    }
  }
}

class _PremiumLimitInput extends HookWidget {
  final double currentLimit;
  final String currencySymbol;
  final double defaultCap;
  final ValueChanged<double> onSave;

  const _PremiumLimitInput({
    required this.currentLimit,
    required this.currencySymbol,
    required this.defaultCap,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final controller = useTextEditingController(text: currentLimit.toInt().toString());
    final isFocused = useState<bool>(false);
    final focusNode = useFocusNode();

    useEffect(() {
      focusNode.addListener(() {
        isFocused.value = focusNode.hasFocus;
      });
      return null;
    }, [focusNode]);

    final increments = [
      (defaultCap * 0.1).roundToDouble(),
      (defaultCap * 0.25).roundToDouble(),
      (defaultCap * 0.5).roundToDouble(),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Premium Input Field Container
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: isFocused.value ? AppColors.accentGreen : AppColors.cardBorder,
              width: isFocused.value ? 2.w : 1.w,
            ),
            boxShadow: isFocused.value
                ? [
                    BoxShadow(
                      color: AppColors.accentGreen.withOpacity(0.2),
                      blurRadius: 12.r,
                      spreadRadius: 1.r,
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: AppColors.accentGreen.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  currencySymbol,
                  style: TextStyle(
                    color: AppColors.accentGreen,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 22.sp,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 14.h),

        // Quick Increment Chips
        Row(
          children: [
            Text(
              'QUICK ADD:',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 10.sp,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: increments.map((inc) {
                    return Padding(
                      padding: EdgeInsets.only(right: 6.w),
                      child: BouncyPressable(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          final current = double.tryParse(controller.text) ?? 0;
                          controller.text = (current + inc).toInt().toString();
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(8.r),
                            border: Border.all(color: AppColors.cardBorder, width: 1.w),
                          ),
                          child: Text(
                            '+$currencySymbol${inc.toInt()}',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: 14.h),

        // Action Buttons Row
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            BouncyPressable(
              onTap: () => Navigator.of(context).pop(),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(width: 10.w),
            BouncyPressable(
              onTap: () {
                HapticFeedback.lightImpact();
                final val = double.tryParse(controller.text) ?? defaultCap;
                onSave(val);
                Navigator.of(context).pop();
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: AppColors.primaryMint,
                  borderRadius: BorderRadius.circular(14.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryMint.withOpacity(0.35),
                      blurRadius: 12.r,
                      offset: Offset(0, 4.h),
                    ),
                  ],
                ),
                child: Text(
                  'Save Cap',
                  style: TextStyle(
                    color: AppColors.background,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
