import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

import '../../controllers/currency_controller.dart';
import '../../controllers/summary_controller.dart';
import '../../core/theme/app_colors.dart';
import '../screens/net_balance_screen.dart';
import 'bouncy_pressable.dart';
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

        return ClipRRect(
          borderRadius: BorderRadius.circular(26.r),
          child: Stack(
            children: [
              // Background Radial Glow Overlay
              Positioned(
                top: -25.h,
                right: -25.w,
                child: Container(
                  width: 130.r,
                  height: 130.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accentColor.withOpacity(0.14),
                    boxShadow: [
                      BoxShadow(
                        color: accentColor.withOpacity(0.2),
                        blurRadius: 40.r,
                      ),
                    ],
                  ),
                ),
              ),

              Container(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 22.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF19253A).withOpacity(0.98),
                      const Color(0xFF0F1726).withOpacity(0.98),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(26.r),
                  border: Border.all(
                    color: accentColor.withOpacity(0.25),
                    width: 1.w,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.45),
                      blurRadius: 24.r,
                      offset: Offset(0, 10.h),
                    ),
                    BoxShadow(
                      color: accentColor.withOpacity(0.06),
                      blurRadius: 28.r,
                      spreadRadius: -4.r,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Top Row Header with Net Savings Label & Lifetime Net Balance Chip
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 10.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: accentColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: accentColor.withOpacity(0.3),
                              width: 1.w,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6.r,
                                height: 6.r,
                                decoration: BoxDecoration(
                                  color: accentColor,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: accentColor,
                                      blurRadius: 6.r,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 6.w),
                              Text(
                                'NET SAVINGS',
                                style: TextStyle(
                                  color: accentColor,
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Lifetime Net Balance Navigation Pill
                        BouncyPressable(
                          onTap: () => NetBalanceScreen.navigate(context),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 10.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: AppColors.accentGreen.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(
                                color: AppColors.accentGreen.withOpacity(0.4),
                                width: 1.w,
                              ),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  'Net Balance',
                                  style: TextStyle(
                                    color: AppColors.accentGreen,
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 3.w),
                                Icon(Icons.chevron_right_rounded,
                                    color: AppColors.accentGreen, size: 14.sp),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 14.h),

                    // Animated Large Net Savings Figure
                    Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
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
                                letterSpacing: -0.8,
                                shadows: [
                                  Shadow(
                                    color: accentColor.withOpacity(0.3),
                                    blurRadius: 16.r,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    SizedBox(height: 20.h),
                    Divider(
                        color: AppColors.cardBorder.withOpacity(0.5), height: 1.h),
                    SizedBox(height: 16.h),

                    // Income & Expense Sub-stats Cards Row
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryStatCard(
                            label: 'INCOME',
                            amount: summary.totalIncome,
                            currencySymbol: currencySymbol,
                            color: AppColors.incomeGreen,
                            icon: Icons.arrow_downward_rounded,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: _SummaryStatCard(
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

class _SummaryStatCard extends StatelessWidget {
  final String label;
  final double amount;
  final String currencySymbol;
  final Color color;
  final IconData icon;

  const _SummaryStatCard({
    required this.label,
    required this.amount,
    required this.currencySymbol,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.surface.withOpacity(0.7),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1.w,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(4.r),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.16),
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
                  fontWeight: FontWeight.w800,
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
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
