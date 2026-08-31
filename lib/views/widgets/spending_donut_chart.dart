import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../controllers/category_controller.dart';
import '../../controllers/transaction_controller.dart';
import '../../core/theme/app_colors.dart';

class SpendingDonutChart extends HookConsumerWidget {
  const SpendingDonutChart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txState = ref.watch(transactionControllerProvider);
    final categories = ref.watch(categoryControllerProvider);

    final confirmedTxs = txState.confirmedTransactions;
    if (confirmedTxs.isEmpty) {
      return Container(
        height: 180.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: AppColors.cardBorder, width: 1.w),
        ),
        child: Text(
          'No transactions logged this month',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13.sp,
          ),
        ),
      );
    }

    final categoryTotals = <String, double>{};
    double totalSpent = 0.0;

    for (final tx in confirmedTxs) {
      categoryTotals[tx.categoryId] = (categoryTotals[tx.categoryId] ?? 0.0) + tx.amount;
      totalSpent += tx.amount;
    }

    final sections = categoryTotals.entries.map((entry) {
      final category = categories.firstWhere(
        (c) => c.id == entry.key,
        orElse: () => categories.first,
      );
      final double value = entry.value;

      return PieChartSectionData(
        color: Color(category.colorHex),
        value: value,
        title: totalSpent > 0 ? '${((value / totalSpent) * 100).toStringAsFixed(0)}%' : '',
        radius: 40.r,
        titleStyle: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.cardBorder, width: 1.w),
      ),
      child: Row(
        children: [
          SizedBox(
            height: 140.h,
            width: 140.w,
            child: PieChart(
              PieChartData(
                sectionsSpace: 3,
                centerSpaceRadius: 35.r,
                sections: sections,
              ),
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: categoryTotals.entries.take(4).map((entry) {
                final category = categories.firstWhere(
                  (c) => c.id == entry.key,
                  orElse: () => categories.first,
                );
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 4.h),
                  child: Row(
                    children: [
                      Container(
                        width: 10.r,
                        height: 10.r,
                        decoration: BoxDecoration(
                          color: Color(category.colorHex),
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          category.name,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '\$${entry.value.toStringAsFixed(0)}',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
