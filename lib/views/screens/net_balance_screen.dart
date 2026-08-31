import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

import '../../controllers/currency_controller.dart';
import '../../controllers/net_balance_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../services/net_balance_calculator.dart';
import '../widgets/bouncy_pressable.dart';

class NetBalanceScreen extends HookConsumerWidget {
  const NetBalanceScreen({super.key});

  static Future<void> navigate(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const NetBalanceScreen()),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currencySymbol = ref.watch(currencySymbolProvider);
    final netBalanceAsync = ref.watch(netBalanceProvider);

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
          'Lifetime Net Balance',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: netBalanceAsync.when(
          loading: () => Center(
            child: CircularProgressIndicator(
              color: AppColors.accentGreen,
              strokeWidth: 2.5.w,
            ),
          ),
          error: (err, stack) => Center(
            child: Text(
              'Unable to calculate net balance',
              style: TextStyle(color: AppColors.textMuted, fontSize: 13.sp),
            ),
          ),
          data: (stats) {
            final isPositive = stats.netBalance >= 0;
            final netColor = isPositive ? AppColors.incomeGreen : AppColors.expenseRed;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Subtitle Label
                  Text(
                    'All-Time Money Remaining & Historical Savings',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.sp,
                    ),
                  ),

                  SizedBox(height: 16.h),

                  // Hero Net Balance Card
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20.r),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(24.r),
                      border: Border.all(
                        color: netColor.withOpacity(0.4),
                        width: 1.5.w,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: netColor.withOpacity(0.12),
                          blurRadius: 20.r,
                          offset: Offset(0, 6.h),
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
                              'TOTAL NET BALANCE',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 10.sp,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 10.w, vertical: 4.h),
                              decoration: BoxDecoration(
                                color: netColor.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: Text(
                                'Savings Rate: ${stats.savingsRatePercentage.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  color: netColor,
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 10.h),

                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${isPositive ? '+' : ''}$currencySymbol${NumberFormat('#,##0.00').format(stats.netBalance)}',
                            style: TextStyle(
                              color: netColor,
                              fontSize: 36.sp,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ),

                        SizedBox(height: 6.h),

                        Text(
                          'Calculated across ${stats.totalMonthsCount} active month${stats.totalMonthsCount == 1 ? '' : 's'} of history',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11.sp,
                          ),
                        ),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 350.ms)
                      .slideY(begin: 0.08, end: 0, duration: 350.ms, curve: Curves.easeOutCubic),

                  SizedBox(height: 20.h),

                  // Lifetime Income vs Expense Grid
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          title: 'LIFETIME INCOME',
                          amount: '$currencySymbol${NumberFormat('#,##0').format(stats.lifetimeIncome)}',
                          color: AppColors.incomeGreen,
                          icon: Icons.arrow_upward_rounded,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: _StatCard(
                          title: 'LIFETIME EXPENSES',
                          amount: '$currencySymbol${NumberFormat('#,##0').format(stats.lifetimeExpense)}',
                          color: AppColors.expenseRed,
                          icon: Icons.arrow_downward_rounded,
                        ),
                      ),
                    ],
                  )
                      .animate()
                      .fadeIn(duration: 380.ms, delay: 60.ms)
                      .slideY(begin: 0.08, end: 0, duration: 380.ms, curve: Curves.easeOutCubic),

                  SizedBox(height: 24.h),

                  // Historical Monthly Breakdown Section Title
                  Text(
                    'HISTORICAL MONTHLY PROGRESSION',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 400.ms, delay: 120.ms),

                  SizedBox(height: 10.h),

                  // Monthly Breakdown Cards
                  if (stats.monthlySnapshots.isEmpty)
                    Container(
                      padding: EdgeInsets.all(20.r),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: Text(
                        'No historical data recorded yet.',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 12.sp),
                      ),
                    )
                  else
                    ...stats.monthlySnapshots.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final snap = entry.value;
                      final isSnapPositive = snap.netBalance >= 0;
                      final snapColor = isSnapPositive
                          ? AppColors.incomeGreen
                          : AppColors.expenseRed;

                      return Container(
                        margin: EdgeInsets.only(bottom: 10.h),
                        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(18.r),
                          border: Border.all(color: AppColors.cardBorder, width: 1.w),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  snap.displayMonth,
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 3.h),
                                Text(
                                  'In: $currencySymbol${snap.income.toStringAsFixed(0)} • Out: $currencySymbol${snap.expense.toStringAsFixed(0)}',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 11.sp,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${isSnapPositive ? '+' : ''}$currencySymbol${NumberFormat('#,##0').format(snap.netBalance)}',
                                  style: TextStyle(
                                    color: snapColor,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                SizedBox(height: 3.h),
                                Text(
                                  isSnapPositive ? 'Saved' : 'Deficit',
                                  style: TextStyle(
                                    color: snapColor,
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .fadeIn(
                              duration: 350.ms, delay: (140 + idx * 30).ms)
                          .slideY(
                              begin: 0.05,
                              end: 0,
                              duration: 350.ms,
                              curve: Curves.easeOutCubic);
                    }),

                  SizedBox(height: 28.h + MediaQuery.of(context).padding.bottom),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String amount;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.amount,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.r),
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
              Icon(icon, color: color, size: 14.sp),
              SizedBox(width: 4.w),
              Text(
                title,
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 9.sp,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              amount,
              style: TextStyle(
                color: color,
                fontSize: 16.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
