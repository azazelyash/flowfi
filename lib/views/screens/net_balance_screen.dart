import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

import '../../controllers/bank_balance_controller.dart';
import '../../controllers/currency_controller.dart';
import '../../controllers/net_balance_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/enums.dart';
import '../../data/models/transaction_model.dart';
import '../modals/add_transaction_modal.dart';
import '../widgets/bouncy_pressable.dart';
import 'package:uuid/uuid.dart';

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
    final syncState = ref.watch(bankBalanceSyncProvider);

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

                  if (syncState.hasDiscrepancy) ...[
                    SizedBox(height: 12.h),
                    _BankDiscrepancyCard(
                      currencySymbol: currencySymbol,
                      syncState: syncState,
                      onReconcile: () => _showReconcileSheet(
                          context, ref, syncState, currencySymbol),
                    ),
                  ],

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

  void _showReconcileSheet(
    BuildContext context,
    WidgetRef ref,
    BankBalanceSyncState syncState,
    String currencySymbol,
  ) {
    final formatter = NumberFormat.currency(symbol: currencySymbol, decimalDigits: 0);
    final diffAbs = syncState.difference.abs();
    final bottomInset = math.max(MediaQuery.of(context).padding.bottom, 16.h);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => SafeArea(
        top: false,
        child: Container(
          padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, bottomInset + 14.h),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Reconcile Balance',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close_rounded,
                      color: AppColors.textMuted, size: 20.sp),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Container(
              padding: EdgeInsets.all(14.r),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: AppColors.cardBorder, width: 1.w),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('SMS Bank Balance:',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 12.sp)),
                      Text(formatter.format(syncState.bankBalance ?? 0),
                          style: TextStyle(color: AppColors.textPrimary, fontSize: 12.sp, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Flowfi Net Balance:',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 12.sp)),
                      Text(formatter.format(syncState.netBalance),
                          style: TextStyle(color: AppColors.textPrimary, fontSize: 12.sp, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Divider(color: AppColors.cardBorder, height: 1.h),
                  SizedBox(height: 8.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Difference Amount:',
                          style: TextStyle(color: AppColors.textPrimary, fontSize: 13.sp, fontWeight: FontWeight.w700)),
                      Text(formatter.format(diffAbs),
                          style: TextStyle(color: AppColors.expenseRed, fontSize: 14.sp, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 14.h),
            Text(
              'Align your tracker with your bank by logging the difference:',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11.sp),
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: BouncyPressable(
                    onTap: () {
                      Navigator.of(context).pop();
                      AddTransactionModal.show(
                        context,
                        initialTransaction: TransactionModel(
                          id: const Uuid().v4(),
                          amount: diffAbs,
                          type: TransactionType.income,
                          categoryId: 'cat_salary',
                          date: DateTime.now(),
                          note: 'Bank Balance Sync (Income/Salary)',
                          status: TransactionStatus.confirmed,
                        ),
                      );
                    },
                    child: Container(
                      height: 46.h,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.incomeGreen.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                            color: AppColors.incomeGreen.withValues(alpha: 0.4),
                            width: 1.w),
                      ),
                      child: Text(
                        'LOG AS INCOME',
                        style: TextStyle(
                          color: AppColors.incomeGreen,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: BouncyPressable(
                    onTap: () {
                      Navigator.of(context).pop();
                      AddTransactionModal.show(
                        context,
                        initialTransaction: TransactionModel(
                          id: const Uuid().v4(),
                          amount: diffAbs,
                          type: TransactionType.expense,
                          categoryId: 'cat_bills',
                          date: DateTime.now(),
                          note: 'Bank Balance Sync (Expense)',
                          status: TransactionStatus.confirmed,
                        ),
                      );
                    },
                    child: Container(
                      height: 46.h,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.expenseRed.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                            color: AppColors.expenseRed.withValues(alpha: 0.4),
                            width: 1.w),
                      ),
                      child: Text(
                        'LOG AS EXPENSE',
                        style: TextStyle(
                          color: AppColors.expenseRed,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Center(
              child: TextButton(
                onPressed: () async {
                  await ref.read(bankBalanceSyncProvider.notifier).dismissDiscrepancy();
                  if (context.mounted) Navigator.of(context).pop();
                },
                child: Text(
                  'Dismiss Discrepancy Warning',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11.sp),
                ),
              ),
            ),
          ],
        ),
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

class _BankDiscrepancyCard extends StatelessWidget {
  final String currencySymbol;
  final BankBalanceSyncState syncState;
  final VoidCallback onReconcile;

  const _BankDiscrepancyCard({
    required this.currencySymbol,
    required this.syncState,
    required this.onReconcile,
  });

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(symbol: currencySymbol, decimalDigits: 0);
    final isBankHigher = syncState.difference > 0;
    final diffAbs = syncState.difference.abs();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: AppColors.expenseRed.withValues(alpha: 0.45),
          width: 1.2.w,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.expenseRed.withValues(alpha: 0.1),
            blurRadius: 14.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(6.r),
                decoration: BoxDecoration(
                  color: AppColors.expenseRed.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.sync_problem_rounded,
                    color: AppColors.expenseRed, size: 16.sp),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  'Bank Balance Mismatch Detected',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: AppColors.expenseRed.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Text(
                  'DIFF ${formatter.format(diffAbs)}',
                  style: TextStyle(
                    color: AppColors.expenseRed,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Text(
            isBankHigher
                ? 'Your bank SMS reports ${formatter.format(syncState.bankBalance ?? 0)}, which is ${formatter.format(diffAbs)} HIGHER than Flowfi net balance.'
                : 'Your bank SMS reports ${formatter.format(syncState.bankBalance ?? 0)}, which is ${formatter.format(diffAbs)} LOWER than Flowfi net balance.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.sp,
              height: 1.35,
            ),
          ),
          SizedBox(height: 12.h),
          SizedBox(
            width: double.infinity,
            height: 38.h,
            child: BouncyPressable(
              onTap: onReconcile,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.expenseRed.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(
                      color: AppColors.expenseRed.withValues(alpha: 0.4),
                      width: 1.w),
                ),
                child: Text(
                  'VIEW DIFFERENCE & RECONCILE',
                  style: TextStyle(
                    color: AppColors.expenseRed,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
