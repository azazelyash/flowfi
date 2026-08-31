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

    return summaryAsync.when(
      data: (summary) {
        final isPositive = summary.netSavings >= 0;
        final accentColor =
            isPositive ? AppColors.incomeGreen : AppColors.expenseRed;

        return Container(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 22.h),
          decoration: BoxDecoration(
            color: const Color(0xFF141E2F).withOpacity(0.96),
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(
              color: accentColor.withOpacity(0.25),
              width: 1.w,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 20.r,
                offset: Offset(0, 8.h),
              ),
              BoxShadow(
                color: accentColor.withOpacity(0.08),
                blurRadius: 24.r,
                spreadRadius: -2.r,
              ),
            ],
          ),
          child: Column(
            children: [
              // Center Aligned Header Title
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6.r,
                      height: 6.r,
                      decoration: BoxDecoration(
                        color: accentColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      'NET SAVINGS',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 10.h),

              // Center Aligned Animated Counter Amount
              Center(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: summary.netSavings),
                  duration: const Duration(milliseconds: 1200),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    final formattedVal = NumberFormat.currency(
                      symbol: currencySymbol,
                      decimalDigits: 2,
                    ).format(value);

                    return Text(
                      formattedVal,
                      style: TextStyle(
                        color: accentColor,
                        fontSize: 44.sp,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    );
                  },
                ),
              ),

              SizedBox(height: 22.h),
              Divider(color: AppColors.cardBorder.withOpacity(0.6), height: 1.h),
              SizedBox(height: 18.h),

              // Income & Expense Sub-stats Row
              Row(
                children: [
                  Expanded(
                    child: _SummaryStatItem(
                      label: 'INCOME',
                      amount: summary.totalIncome,
                      currencySymbol: currencySymbol,
                      color: AppColors.incomeGreen,
                      icon: Icons.arrow_downward_rounded,
                    ),
                  ),
                  Container(
                    width: 1.w,
                    height: 38.h,
                    color: AppColors.cardBorder.withOpacity(0.7),
                  ),
                  Expanded(
                    child: _SummaryStatItem(
                      label: 'EXPENSES',
                      amount: summary.totalExpenses,
                      currencySymbol: currencySymbol,
                      color: AppColors.expenseRed,
                      icon: Icons.arrow_upward_rounded,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
      loading: () => const ShimmerSummaryCard(),
      error: (e, st) => const SizedBox.shrink(),
    );
  }
}

class _SummaryStatItem extends StatelessWidget {
  final String label;
  final double amount;
  final String currencySymbol;
  final Color color;
  final IconData icon;

  const _SummaryStatItem({
    required this.label,
    required this.amount,
    required this.currencySymbol,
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
            Container(
              padding: EdgeInsets.all(3.r),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 12.sp),
            ),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 10.sp,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
        SizedBox(height: 6.h),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: amount),
          duration: const Duration(milliseconds: 1000),
          curve: Curves.easeOutCubic,
          builder: (context, val, _) {
            final formatted = NumberFormat.currency(
              symbol: currencySymbol,
              decimalDigits: 2,
            ).format(val);

            return Text(
              formatted,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15.sp,
                fontWeight: FontWeight.bold,
              ),
            );
          },
        ),
      ],
    );
  }
}
