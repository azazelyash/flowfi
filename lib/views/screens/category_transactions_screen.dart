import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

import '../../controllers/budget_controller.dart';
import '../../controllers/currency_controller.dart';
import '../../controllers/transaction_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/budget_model.dart';
import '../../data/models/category_model.dart';
import '../../data/models/enums.dart';
import '../modals/transaction_details_modal.dart';
import '../widgets/bouncy_pressable.dart';
import '../widgets/custom_month_picker_modal.dart';
import '../widgets/transaction_tile.dart';

class CategoryTransactionsScreen extends HookConsumerWidget {
  final CategoryModel category;

  const CategoryTransactionsScreen({super.key, required this.category});

  static Future<void> navigate(BuildContext context, CategoryModel category) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CategoryTransactionsScreen(category: category),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txState = ref.watch(transactionControllerProvider);
    final budgets = ref.watch(budgetControllerProvider);
    final currencySymbol = ref.watch(currencySymbolProvider);
    final defaultCap = ref.watch(defaultCategoryCapProvider);

    final selectedMonth = txState.selectedMonth;
    final catColor = Color(category.colorHex);

    // Get transactions for this category in selected month
    final catTxs = txState.confirmedTransactions
        .where((t) => t.categoryId == category.id)
        .toList();

    // Compute total spent
    double totalSpent = 0;
    for (final t in catTxs) {
      if (t.type == TransactionType.expense) {
        totalSpent += t.amount;
      }
    }

    // Get budget cap
    final budget = budgets.firstWhere(
      (b) => b.categoryId == category.id,
      orElse: () => BudgetModel(
        id: '',
        categoryId: category.id,
        limitAmount: defaultCap,
        month: selectedMonth.month,
        year: selectedMonth.year,
      ),
    );

    final limit = budget.monthlyLimit;
    final progress = limit > 0 ? (totalSpent / limit).clamp(0.0, 1.0) : 0.0;
    final isOver = totalSpent > limit && limit > 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded,
              color: AppColors.textPrimary, size: 22.sp),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          category.name,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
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
              margin: EdgeInsets.only(right: 16.w),
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: AppColors.cardBorder, width: 1.w),
              ),
              child: Row(
                children: [
                  Text(
                    DateFormat('MMM yyyy').format(selectedMonth),
                    style: TextStyle(
                      color: AppColors.accentGreen,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Icon(Icons.calendar_today_rounded,
                      color: AppColors.accentGreen, size: 12.sp),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Category Summary Header Card
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
              child: Container(
                padding: EdgeInsets.all(18.r),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: AppColors.cardBorder, width: 1.w),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 16.r,
                      offset: Offset(0, 6.h),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44.r,
                          height: 44.r,
                          decoration: BoxDecoration(
                            color: catColor.withOpacity(0.18),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _getIcon(category.iconName),
                            color: catColor,
                            size: 22.sp,
                          ),
                        ),
                        SizedBox(width: 14.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$currencySymbol${totalSpent.toStringAsFixed(0)} spent',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                'Monthly Cap: $currencySymbol${limit.toStringAsFixed(0)}',
                                style: TextStyle(
                                  color: isOver
                                      ? AppColors.expenseRed
                                      : AppColors.textSecondary,
                                  fontSize: 12.sp,
                                  fontWeight: isOver
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 10.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: isOver
                                ? AppColors.expenseRed.withOpacity(0.15)
                                : AppColors.accentGreen.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Text(
                            '${catTxs.length} txns',
                            style: TextStyle(
                              color: isOver
                                  ? AppColors.expenseRed
                                  : AppColors.accentGreen,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),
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
              ),
            ),

            SizedBox(height: 12.h),

            // Transactions List Title
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Row(
                children: [
                  Text(
                    'TRANSACTIONS FOR ${DateFormat('MMMM yyyy').format(selectedMonth).toUpperCase()}',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 10.h),

            // Category Transactions List
            Expanded(
              child: catTxs.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.receipt_long_rounded,
                              color: AppColors.textMuted, size: 44.sp),
                          SizedBox(height: 12.h),
                          Text(
                            'No expenses in ${category.name} this month',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.only(
                        left: 20.w,
                        right: 20.w,
                        bottom: 28.h +
                            (MediaQuery.of(context).viewPadding.bottom > 0
                                ? MediaQuery.of(context).viewPadding.bottom
                                : 12.h),
                      ),
                      itemCount: catTxs.length,
                      itemBuilder: (context, idx) {
                        final tx = catTxs[idx];
                        return TransactionTile(
                          transaction: tx,
                          onTap: () =>
                              TransactionDetailsModal.show(context, tx),
                        )
                            .animate()
                            .fadeIn(duration: 250.ms)
                            .slideY(begin: 0.05, end: 0, duration: 250.ms);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIcon(String name) {
    switch (name) {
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
