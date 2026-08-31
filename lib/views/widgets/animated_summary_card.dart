import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import '../../controllers/currency_controller.dart';
import '../../controllers/summary_controller.dart';
import '../../core/theme/app_colors.dart';
import 'shimmer_loading.dart';

class AnimatedSummaryCard extends HookConsumerWidget {
  const AnimatedSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(monthlySummaryProvider);
    final currencySymbol = ref.watch(currencySymbolProvider);
    final currencyFormatter = NumberFormat.currency(symbol: currencySymbol, decimalDigits: 2);

    return summaryAsync.when(
      data: (summary) => Container(
        padding: EdgeInsets.all(20.r),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: AppColors.cardBorder, width: 1.w),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 15.r,
              offset: Offset(0, 8.h),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'NET SAVINGS',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: AppColors.accentGreen.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    'Safe Spend: ${currencyFormatter.format(summary.safeSpendDaily)}/day',
                    style: TextStyle(
                      color: AppColors.accentGreen,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              currencyFormatter.format(summary.netSavings),
              style: TextStyle(
                color: summary.netSavings >= 0 ? AppColors.incomeGreen : AppColors.expenseRed,
                fontSize: 32.sp,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            SizedBox(height: 20.h),
            Row(
              children: [
                Expanded(
                  child: _SummaryStatItem(
                    label: 'INCOME',
                    amount: currencyFormatter.format(summary.totalIncome),
                    color: AppColors.accentGreen,
                    icon: Icons.arrow_downward_rounded,
                  ),
                ),
                Container(
                  width: 1.w,
                  height: 40.h,
                  color: AppColors.cardBorder,
                ),
                Expanded(
                  child: _SummaryStatItem(
                    label: 'EXPENSES',
                    amount: currencyFormatter.format(summary.totalExpenses),
                    color: AppColors.expenseRed,
                    icon: Icons.arrow_upward_rounded,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      loading: () => const ShimmerSummaryCard(),
      error: (e, st) => const SizedBox.shrink(),
    );
  }
}

class _SummaryStatItem extends StatelessWidget {
  final String label;
  final String amount;
  final Color color;
  final IconData icon;

  const _SummaryStatItem({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14.sp, color: color),
            SizedBox(width: 4.w),
            Text(
              label,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        Text(
          amount,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
