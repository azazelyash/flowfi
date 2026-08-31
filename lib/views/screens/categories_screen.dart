import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../controllers/budget_controller.dart';
import '../../controllers/category_controller.dart';
import '../../controllers/currency_controller.dart';
import '../../controllers/summary_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/budget_model.dart';
import '../widgets/bouncy_pressable.dart';

class CategoriesScreen extends HookConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoryControllerProvider);
    final summary = ref.watch(summaryControllerProvider);
    final budgets = ref.watch(budgetControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Column(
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
                'Manage spending caps and category caps',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.sp,
                ),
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

                  // Find budget cap if configured
                  final budget = budgets.firstWhere(
                    (b) => b.categoryId == cat.id,
                    orElse: () => BudgetModel(
                      id: '',
                      categoryId: cat.id,
                      limitAmount: 500,
                      month: DateTime.now().month,
                      year: DateTime.now().year,
                    ),
                  );
                  final limit = budget.monthlyLimit;
                  final progress = limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0;
                  final isOver = spent > limit && limit > 0;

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
                            BouncyPressable(
                              onTap: () {
                                _showEditLimitDialog(context, ref, cat.id, limit);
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
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 320.ms, delay: (80 + index * 40).ms)
                      .slideY(begin: 0.08, end: 0, duration: 320.ms, curve: Curves.easeOutCubic);
                },
              ),

              SizedBox(height: 90.h),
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
  ) {
    showDialog(
      context: context,
      builder: (ctx) {
        return _LimitDialog(
          categoryId: categoryId,
          currentLimit: currentLimit,
          onSave: (newLimit) {
            ref.read(budgetControllerProvider.notifier).setCategoryBudget(categoryId, newLimit);
          },
        );
      },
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

class _LimitDialog extends HookWidget {
  final String categoryId;
  final double currentLimit;
  final ValueChanged<double> onSave;

  const _LimitDialog({
    required this.categoryId,
    required this.currentLimit,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final controller = useTextEditingController(text: currentLimit.toInt().toString());

    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      title: Text(
        'Set Monthly Budget Cap',
        style: TextStyle(color: AppColors.textPrimary, fontSize: 16.sp, fontWeight: FontWeight.bold),
      ),
      content: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        style: TextStyle(color: AppColors.textPrimary, fontSize: 16.sp),
        decoration: InputDecoration(
          prefixText: '\$ ',
          prefixStyle: TextStyle(color: AppColors.accentGreen, fontSize: 16.sp, fontWeight: FontWeight.bold),
          filled: true,
          fillColor: AppColors.background,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: BorderSide(color: AppColors.cardBorder),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel', style: TextStyle(color: AppColors.textMuted, fontSize: 13.sp)),
        ),
        BouncyPressable(
          onTap: () {
            final val = double.tryParse(controller.text) ?? 500;
            onSave(val);
            Navigator.of(context).pop();
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: AppColors.incomeGreen,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Text(
              'Save',
              style: TextStyle(color: AppColors.background, fontSize: 13.sp, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
}
