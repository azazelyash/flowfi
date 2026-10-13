import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../controllers/currency_controller.dart';
import '../../controllers/salary_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/enums.dart';
import '../../data/models/fixed_expense_model.dart';
import '../../data/models/transaction_model.dart';
import '../widgets/bouncy_pressable.dart';
import '../widgets/custom_toast.dart';
import '../widgets/salary_cycle_selector.dart';
import '../widgets/salary_expense_item_card.dart';
import 'add_transaction_screen.dart';

class SalaryPlannerScreen extends HookConsumerWidget {
  const SalaryPlannerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salaryState = ref.watch(salaryPlannerProvider);
    final currencySymbol = ref.watch(currencySymbolProvider);
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(18.w, 14.h, 18.w, 120.h + bottomInset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Top Header & Cycle Switcher ──
              _SalaryHeader(
                cycleStart: salaryState.cycleStart,
                cycleEnd: salaryState.cycleEnd,
                cycleOffset: salaryState.cycleOffset,
                onPrevious: () => ref.read(salaryPlannerProvider.notifier).previousCycle(),
                onNext: () => ref.read(salaryPlannerProvider.notifier).nextCycle(),
                onResetToCurrent: () =>
                    ref.read(salaryPlannerProvider.notifier).resetToCurrentCycle(),
                onOpenSettings: () => _showSalaryConfigSheet(context, ref, salaryState),
              ),

              SizedBox(height: 16.h),

              // ── Hero Salary & Leftover Overview Card ──
              _SalaryHeroCard(
                currencySymbol: currencySymbol,
                state: salaryState,
              ),

              SizedBox(height: 18.h),

              // ── Fixed Expenses Section ──
              _FixedExpensesSection(
                currencySymbol: currencySymbol,
                cycleOffset: salaryState.cycleOffset,
                fixedExpenses: salaryState.fixedExpenses,
                cycleChecklist: salaryState.cycleChecklist,
                onCheckPressed: (fe, isPaid) =>
                    _onFixedExpenseCheckPressed(context, ref, fe, isPaid),
                onAddFixed: () => _showAddFixedExpenseSheet(context, ref),
                onEditFixed: (fe) => _showEditFixedExpenseSheet(context, ref, fe),
              ),

              SizedBox(height: 20.h),

              // ── Cycle Variable Expenses Breakdown ──
              _CycleExpensesSection(
                currencySymbol: currencySymbol,
                transactions: salaryState.cycleTransactions,
                fixedExpenses: salaryState.fixedExpenses,
                variableTotal: salaryState.variableExpenses,
                remainingBalance: salaryState.remainingCycleBalance,
                usedSavings: salaryState.usedSavings,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onFixedExpenseCheckPressed(
      BuildContext context, WidgetRef ref, FixedExpenseModel fe, bool isPaid) {
    if (isPaid) {
      ref.read(salaryPlannerProvider.notifier).toggleFixedExpensePaid(fe.id);
      if (context.mounted) {
        CustomToast.show(context,
            message: '${fe.name} marked as pending',
            icon: Icons.info_outline_rounded);
      }
    } else {
      AddTransactionScreen.navigate(context, prefilledFixedExpense: fe);
    }
  }

  void _showSalaryConfigSheet(
      BuildContext context, WidgetRef ref, SalaryPlannerState state) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SalaryConfigModal(
        initialSalaryDay: state.config.salaryDay,
        initialBaseSalary: state.config.baseSalary,
        onSave: (day, salary) async {
          await ref.read(salaryPlannerProvider.notifier).updateConfig(
                salaryDay: day,
                baseSalary: salary,
              );
          if (context.mounted) {
            CustomToast.show(context,
                message: 'Salary settings updated', icon: Icons.check_circle_rounded);
          }
        },
      ),
    );
  }

  void _showAddFixedExpenseSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _FixedExpenseFormModal(
        onSave: (name, amount, dueDay) async {
          final fe = FixedExpenseModel(
            id: const Uuid().v4(),
            name: name,
            amount: amount,
            categoryId: 'cat_bills',
            dueDay: dueDay,
          );
          await ref.read(salaryPlannerProvider.notifier).addFixedExpense(fe);
          if (context.mounted) {
            CustomToast.show(context,
                message: 'Fixed expense added', icon: Icons.check_circle_rounded);
          }
        },
      ),
    );
  }

  void _showEditFixedExpenseSheet(
      BuildContext context, WidgetRef ref, FixedExpenseModel expense) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _FixedExpenseFormModal(
        initialExpense: expense,
        onSave: (name, amount, dueDay) async {
          final updated = expense.copyWith(
            name: name,
            amount: amount,
            dueDay: dueDay,
          );
          await ref.read(salaryPlannerProvider.notifier).updateFixedExpense(updated);
          if (context.mounted) {
            CustomToast.show(context,
                message: 'Fixed expense updated', icon: Icons.check_circle_rounded);
          }
        },
        onDelete: () async {
          await ref.read(salaryPlannerProvider.notifier).deleteFixedExpense(expense.id);
          if (context.mounted) {
            CustomToast.show(context,
                message: 'Fixed expense deleted', icon: Icons.delete_outline_rounded);
          }
        },
      ),
    );
  }
}

// ── Header & Cycle Navigation ──────────────────────────────────────────────────

class _SalaryHeader extends StatelessWidget {
  final DateTime cycleStart;
  final DateTime cycleEnd;
  final int cycleOffset;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onResetToCurrent;
  final VoidCallback onOpenSettings;

  const _SalaryHeader({
    required this.cycleStart,
    required this.cycleEnd,
    required this.cycleOffset,
    required this.onPrevious,
    required this.onNext,
    required this.onResetToCurrent,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Salary Planner',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Monthly cycle, fixed bills & savings buffer',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.sp,
                  ),
                ),
              ],
            ),
            BouncyPressable(
              onTap: onOpenSettings,
              child: Container(
                padding: EdgeInsets.all(9.r),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.cardBorder, width: 1.w),
                ),
                child: Icon(
                  Icons.tune_rounded,
                  color: AppColors.textPrimary,
                  size: 18.sp,
                ),
              ),
            ),
          ],
        )
            .animate()
            .fadeIn(duration: 350.ms)
            .slideY(begin: -0.06, end: 0, curve: Curves.easeOutCubic),
        SizedBox(height: 14.h),
        SalaryCycleSelector(
          cycleStart: cycleStart,
          cycleEnd: cycleEnd,
          cycleOffset: cycleOffset,
          onPrevious: onPrevious,
          onNext: onNext,
          onResetToCurrent: onResetToCurrent,
        )
            .animate()
            .fadeIn(duration: 350.ms, delay: 60.ms)
            .slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
      ],
    );
  }
}

// ── Hero Summary Card ──────────────────────────────────────────────────────────

class _SalaryHeroCard extends StatelessWidget {
  final String currencySymbol;
  final SalaryPlannerState state;

  const _SalaryHeroCard({
    required this.currencySymbol,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(symbol: currencySymbol, decimalDigits: 0);
    final hasConfiguredSalary = state.baseSalary > 0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(
          color: state.usedSavings
              ? AppColors.expenseRed.withValues(alpha: 0.5)
              : AppColors.cardBorder,
          width: 1.2.w,
        ),
        boxShadow: [
          BoxShadow(
            color: state.usedSavings
                ? AppColors.expenseRed.withValues(alpha: 0.12)
                : Colors.black.withValues(alpha: 0.25),
            blurRadius: 18.r,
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
                'TOTAL CYCLE INCOME',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              if (state.freelanceIncome > 0)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: AppColors.accentCyan.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    '+${formatter.format(state.freelanceIncome)} freelance',
                    style: TextStyle(
                      color: AppColors.accentCyan,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 6.h),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: state.totalCycleSalary),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, val, _) => Text(
              (state.cycleOffset != 0 || hasConfiguredSalary)
                  ? formatter.format(val)
                  : 'Not Set (Tap ⚙ to setup)',
              style: TextStyle(
                color: AppColors.incomeGreen,
                fontSize: 26.sp,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
          ),
          SizedBox(height: 14.h),
          Divider(color: AppColors.cardBorder, height: 1.h),
          SizedBox(height: 14.h),

          // Two key stats: Leftover after fixed & Spent so far
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Discretionary Leftover',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.sp,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: state.leftoverAfterFixed),
                      duration: const Duration(milliseconds: 800),
                      curve: Curves.easeOutCubic,
                      builder: (context, val, _) => Text(
                        formatter.format(val),
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'After ${formatter.format(state.totalPlannedFixedExpenses)} fixed bills',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 9.sp,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 1.w,
                height: 36.h,
                color: AppColors.cardBorder,
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.usedSavings ? 'Savings Used' : 'Remaining Balance',
                      style: TextStyle(
                        color: state.usedSavings
                            ? AppColors.expenseRed
                            : AppColors.textSecondary,
                        fontSize: 11.sp,
                        fontWeight: state.usedSavings ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: state.remainingCycleBalance),
                      duration: const Duration(milliseconds: 950),
                      curve: Curves.easeOutCubic,
                      builder: (context, val, _) => Text(
                        formatter.format(val),
                        style: TextStyle(
                          color: state.usedSavings
                              ? AppColors.expenseRed
                              : AppColors.accentGreen,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      state.usedSavings
                          ? 'Over budget this cycle!'
                          : 'Buffer before next salary',
                      style: TextStyle(
                        color: state.usedSavings ? AppColors.expenseRed : AppColors.textMuted,
                        fontSize: 9.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (state.usedSavings) ...[
            SizedBox(height: 14.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: AppColors.expenseRed.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(
                    color: AppColors.expenseRed.withValues(alpha: 0.35), width: 1.w),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded,
                      color: AppColors.expenseRed, size: 16.sp),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      'You dipped into past savings by ${formatter.format(state.savingsDeficit)} this cycle.',
                      style: TextStyle(
                        color: AppColors.expenseRed,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(duration: 350.ms)
                .shake(duration: 350.ms, hz: 4),
          ],
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms, delay: 100.ms)
        .slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic);
  }
}

// ── Fixed Expenses Section ─────────────────────────────────────────────────────

class _FixedExpensesSection extends StatelessWidget {
  final String currencySymbol;
  final int cycleOffset;
  final List<FixedExpenseModel> fixedExpenses;
  final Map<String, bool> cycleChecklist;
  final void Function(FixedExpenseModel fe, bool isPaid) onCheckPressed;
  final VoidCallback onAddFixed;
  final ValueChanged<FixedExpenseModel> onEditFixed;

  const _FixedExpensesSection({
    required this.currencySymbol,
    required this.cycleOffset,
    required this.fixedExpenses,
    required this.cycleChecklist,
    required this.onCheckPressed,
    required this.onAddFixed,
    required this.onEditFixed,
  });

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(symbol: currencySymbol, decimalDigits: 0);
    final paidCount = fixedExpenses.where((f) => cycleChecklist[f.id] == true).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Monthly Fixed Expenses',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'EMIs, Rent & Subscriptions ($paidCount/${fixedExpenses.length} confirmed)',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10.sp,
                  ),
                ),
              ],
            ),
            BouncyPressable(
              onTap: onAddFixed,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.35), width: 1.w),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_rounded, color: AppColors.primary, size: 14.sp),
                    SizedBox(width: 4.w),
                    Text(
                      'Add Fixed',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        )
            .animate()
            .fadeIn(duration: 350.ms, delay: 120.ms)
            .slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
        SizedBox(height: 10.h),
        if (fixedExpenses.isEmpty)
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(18.r),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: AppColors.cardBorder, width: 1.w),
            ),
            child: Column(
              children: [
                Icon(Icons.event_repeat_rounded,
                    color: AppColors.textMuted, size: 30.sp),
                SizedBox(height: 8.h),
                Text(
                  cycleOffset != 0
                      ? 'No Fixed Expenses Recorded'
                      : 'No Fixed Expenses Added Yet',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  cycleOffset != 0
                      ? 'No bills or fixed expenses were recorded for this salary cycle.'
                      : 'Add rent, loan EMIs, gym, and subscriptions to track leftover salary automatically.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11.sp,
                  ),
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(duration: 350.ms, delay: 140.ms)
              .scale(begin: const Offset(0.97, 0.97), end: const Offset(1, 1), curve: Curves.easeOutCubic)
        else
          ...fixedExpenses.asMap().entries.map((entry) {
            final idx = entry.key;
            final fe = entry.value;
            final isPaid = cycleChecklist[fe.id] == true;
            return Container(
              margin: EdgeInsets.only(bottom: 8.h),
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: isPaid
                      ? AppColors.accentGreen.withValues(alpha: 0.4)
                      : AppColors.cardBorder,
                  width: 1.w,
                ),
              ),
              child: Row(
                children: [
                  BouncyPressable(
                    onTap: () => onCheckPressed(fe, isPaid),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      width: 24.r,
                      height: 24.r,
                      decoration: BoxDecoration(
                        color: isPaid
                            ? AppColors.accentGreen
                            : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isPaid
                              ? AppColors.accentGreen
                              : AppColors.textMuted,
                          width: 1.8.w,
                        ),
                      ),
                      child: Center(
                        child: AnimatedScale(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOutBack,
                          scale: isPaid ? 1.0 : 0.0,
                          child: Icon(Icons.check_rounded,
                              color: AppColors.background, size: 16.sp),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => onEditFixed(fe),
                      behavior: HitTestBehavior.opaque,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOutCubic,
                            style: TextStyle(
                              color: isPaid
                                  ? AppColors.textSecondary
                                  : AppColors.textPrimary,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                              decoration: isPaid
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                            child: Text(fe.name),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            'Due ${fe.dueDay}th of month',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 10.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => onEditFixed(fe),
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatter.format(fe.amount),
                          style: TextStyle(
                            color: isPaid
                                ? AppColors.accentGreen
                                : AppColors.textPrimary,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          padding: EdgeInsets.symmetric(
                              horizontal: 6.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: isPaid
                                ? AppColors.accentGreen.withValues(alpha: 0.15)
                                : AppColors.expenseRed.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Text(
                            isPaid ? 'PAID' : 'PENDING',
                            style: TextStyle(
                              color: isPaid
                                  ? AppColors.accentGreen
                                  : AppColors.expenseRed,
                              fontSize: 8.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(duration: 300.ms, delay: (140 + idx * 35).ms)
                .slideX(begin: 0.04, end: 0, curve: Curves.easeOutCubic);
          }),
      ],
    );
  }
}

// ── Cycle Variable Expenses Breakdown ─────────────────────────────────────────

class _CycleExpensesSection extends HookWidget {
  final String currencySymbol;
  final List<TransactionModel> transactions;
  final List<FixedExpenseModel> fixedExpenses;
  final double variableTotal;
  final double remainingBalance;
  final bool usedSavings;

  const _CycleExpensesSection({
    required this.currencySymbol,
    required this.transactions,
    required this.fixedExpenses,
    required this.variableTotal,
    required this.remainingBalance,
    required this.usedSavings,
  });

  @override
  Widget build(BuildContext context) {
    final showAll = useState(false);
    final formatter = NumberFormat.currency(symbol: currencySymbol, decimalDigits: 0);

    // Filter confirmed expenses from cycle
    final expenseTxs =
        transactions.where((t) => t.type == TransactionType.expense).toList();

    final displayedTxs = showAll.value
        ? expenseTxs
        : expenseTxs.take(10).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cycle Spending Stream',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Discretionary expenses: ${formatter.format(variableTotal)}',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10.sp,
                  ),
                ),
              ],
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: AppColors.cardBorder, width: 1.w),
              ),
              child: Text(
                '${expenseTxs.length} payments',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        )
            .animate()
            .fadeIn(duration: 350.ms, delay: 180.ms)
            .slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic),
        SizedBox(height: 10.h),
        if (expenseTxs.isEmpty)
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 16.w),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: AppColors.cardBorder, width: 1.w),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  color: AppColors.textMuted.withValues(alpha: 0.5),
                  size: 28.sp,
                ),
                SizedBox(height: 8.h),
                Text(
                  'No expenses logged in this salary cycle.',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(duration: 300.ms, delay: 200.ms)
        else ...[
          ...displayedTxs.asMap().entries.map((entry) {
            final idx = entry.key;
            final tx = entry.value;
            return SalaryExpenseItemCard(
              transaction: tx,
              currencySymbol: currencySymbol,
              fixedExpenses: fixedExpenses,
            )
                .animate()
                .fadeIn(duration: 250.ms, delay: (35 * idx.clamp(0, 8)).ms)
                .slideY(begin: 0.04, end: 0, curve: Curves.easeOutCubic);
          }),
          if (expenseTxs.length > 10) ...[
            SizedBox(height: 4.h),
            Center(
              child: BouncyPressable(
                onTap: () => showAll.value = !showAll.value,
                scaleFactor: 0.96,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: AppColors.cardBorder, width: 1.w),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        showAll.value
                            ? 'Show less'
                            : 'View all (${expenseTxs.length}) expenses',
                        style: TextStyle(
                          color: AppColors.primaryMint,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Icon(
                        showAll.value
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: AppColors.primaryMint,
                        size: 16.sp,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }
}

// ── Modals for Salary Settings & Fixed Expenses ────────────────────────────────

class _SalaryConfigModal extends HookWidget {
  final int initialSalaryDay;
  final double initialBaseSalary;
  final Future<void> Function(int day, double salary) onSave;

  const _SalaryConfigModal({
    required this.initialSalaryDay,
    required this.initialBaseSalary,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final dayController =
        useTextEditingController(text: initialSalaryDay.toString());
    final salaryController = useTextEditingController(
        text: initialBaseSalary > 0 ? initialBaseSalary.toStringAsFixed(0) : '');
    final bottomInset = math.max(MediaQuery.of(context).padding.bottom, 16.h);

    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.fromLTRB(
            20.w, 20.h, 20.w, MediaQuery.of(context).viewInsets.bottom + bottomInset + 12.h),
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
                'Configure Salary Cycle',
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
          SizedBox(height: 14.h),
          Text(
            'Salary Credit Day of Month (1 - 28)',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11.sp),
          ),
          SizedBox(height: 6.h),
          TextField(
            controller: dayController,
            keyboardType: TextInputType.number,
            style: TextStyle(color: AppColors.textPrimary, fontSize: 14.sp),
            decoration: InputDecoration(
              hintText: 'e.g. 1 or 5 or 25',
              hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 13.sp),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: AppColors.cardBorder, width: 1.w),
              ),
            ),
          ),
          SizedBox(height: 14.h),
          Text(
            'Base Monthly Fixed Salary',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11.sp),
          ),
          SizedBox(height: 6.h),
          TextField(
            controller: salaryController,
            keyboardType: TextInputType.number,
            style: TextStyle(color: AppColors.textPrimary, fontSize: 14.sp),
            decoration: InputDecoration(
              hintText: 'e.g. 80000',
              hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 13.sp),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: AppColors.cardBorder, width: 1.w),
              ),
            ),
          ),
          SizedBox(height: 20.h),
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: BouncyPressable(
              onTap: () async {
                final day = int.tryParse(dayController.text.trim()) ?? 1;
                final sal = double.tryParse(salaryController.text.trim()) ?? 0.0;
                await onSave(day.clamp(1, 28), sal);
                if (context.mounted) Navigator.of(context).pop();
              },
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Text(
                  'SAVE SETTINGS',
                  style: TextStyle(
                    color: AppColors.background,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
  }
}

class _FixedExpenseFormModal extends HookWidget {
  final FixedExpenseModel? initialExpense;
  final Future<void> Function(String name, double amount, int dueDay) onSave;
  final Future<void> Function()? onDelete;

  const _FixedExpenseFormModal({
    this.initialExpense,
    required this.onSave,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final nameController =
        useTextEditingController(text: initialExpense?.name ?? '');
    final amountController = useTextEditingController(
        text: initialExpense != null
            ? initialExpense!.amount.toStringAsFixed(0)
            : '');
    final dayController = useTextEditingController(
        text: (initialExpense?.dueDay ?? 5).toString());

    final isEditing = initialExpense != null;
    final bottomInset = math.max(MediaQuery.of(context).padding.bottom, 16.h);

    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.fromLTRB(
            20.w, 20.h, 20.w, MediaQuery.of(context).viewInsets.bottom + bottomInset + 12.h),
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
                isEditing ? 'Edit Fixed Expense' : 'Add Fixed Expense',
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
          SizedBox(height: 12.h),
          Text('Expense Name',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11.sp)),
          SizedBox(height: 4.h),
          TextField(
            controller: nameController,
            style: TextStyle(color: AppColors.textPrimary, fontSize: 14.sp),
            decoration: InputDecoration(
              hintText: 'e.g. Rent, Car Loan EMI, Netflix, Gym',
              hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 13.sp),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: AppColors.cardBorder, width: 1.w),
              ),
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Amount',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 11.sp)),
                    SizedBox(height: 4.h),
                    TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(
                          color: AppColors.textPrimary, fontSize: 14.sp),
                      decoration: InputDecoration(
                        hintText: 'e.g. 15000',
                        hintStyle: TextStyle(
                            color: AppColors.textMuted, fontSize: 13.sp),
                        filled: true,
                        fillColor: AppColors.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide(
                              color: AppColors.cardBorder, width: 1.w),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Due Day',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 11.sp)),
                    SizedBox(height: 4.h),
                    TextField(
                      controller: dayController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(
                          color: AppColors.textPrimary, fontSize: 14.sp),
                      decoration: InputDecoration(
                        hintText: '1 - 28',
                        hintStyle: TextStyle(
                            color: AppColors.textMuted, fontSize: 13.sp),
                        filled: true,
                        fillColor: AppColors.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide(
                              color: AppColors.cardBorder, width: 1.w),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 18.h),
          Row(
            children: [
              if (isEditing && onDelete != null) ...[
                Expanded(
                  flex: 1,
                  child: SizedBox(
                    height: 48.h,
                    child: BouncyPressable(
                      onTap: () async {
                        await onDelete!();
                        if (context.mounted) Navigator.of(context).pop();
                      },
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.expenseRed.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(14.r),
                          border: Border.all(
                              color: AppColors.expenseRed.withValues(alpha: 0.4),
                              width: 1.w),
                        ),
                        child: Text(
                          'DELETE',
                          style: TextStyle(
                            color: AppColors.expenseRed,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
              ],
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 48.h,
                  child: BouncyPressable(
                    onTap: () async {
                      final name = nameController.text.trim();
                      final amt = double.tryParse(amountController.text.trim()) ?? 0.0;
                      final day = int.tryParse(dayController.text.trim()) ?? 1;
                      if (name.isEmpty || amt <= 0) return;
                      await onSave(name, amt, day.clamp(1, 28));
                      if (context.mounted) Navigator.of(context).pop();
                    },
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Text(
                        isEditing ? 'UPDATE' : 'SAVE EXPENSE',
                        style: TextStyle(
                          color: AppColors.background,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
  }
}
