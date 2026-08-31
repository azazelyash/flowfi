import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

import '../../controllers/category_controller.dart';
import '../../controllers/currency_controller.dart';
import '../../controllers/transaction_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/enums.dart';
import '../../data/models/transaction_model.dart';
import '../widgets/bouncy_pressable.dart';
import '../widgets/custom_toast.dart';
import 'add_transaction_modal.dart';

class TransactionDetailsModal extends HookConsumerWidget {
  final TransactionModel transaction;

  const TransactionDetailsModal({super.key, required this.transaction});

  static Future<void> show(BuildContext context, TransactionModel transaction) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TransactionDetailsModal(transaction: transaction),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoryControllerProvider);
    final currencySymbol = ref.watch(currencySymbolProvider);

    final category = categories.firstWhere(
      (c) => c.id == transaction.categoryId,
      orElse: () => categories.first,
    );

    final catColor = Color(category.colorHex);
    final isExpense = transaction.type == TransactionType.expense;
    final isSavings = transaction.type == TransactionType.savings;

    final typeLabel = isExpense
        ? 'EXPENSE'
        : isSavings
            ? 'SAVINGS'
            : 'INCOME';

    final typeColor = isExpense
        ? AppColors.expenseRed
        : isSavings
            ? AppColors.savingsIndigo
            : AppColors.incomeGreen;

    final sign = isExpense ? '-' : '+';
    final formattedAmount =
        '$sign$currencySymbol${NumberFormat('#,##0.00').format(transaction.amount)}';

    final formattedDate =
        DateFormat('EEEE, d MMMM yyyy').format(transaction.date);
    final formattedTime = DateFormat('hh:mm a').format(transaction.date);

    return Container(
      padding: EdgeInsets.only(
        left: 20.w,
        right: 20.w,
        top: 16.h,
        bottom: MediaQuery.of(context).viewInsets.bottom +
            (MediaQuery.of(context).viewPadding.bottom > 0
                ? MediaQuery.of(context).viewPadding.bottom
                : 12.h) +
            28.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        border: Border.all(color: AppColors.cardBorder, width: 1.w),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.cardBorder,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ),
          SizedBox(height: 16.h),

          // Header Row with Type Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Transaction Details',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.4,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: typeColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  typeLabel,
                  style: TextStyle(
                    color: typeColor,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 20.h),

          // Amount Card
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(20.r),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: AppColors.cardBorder, width: 1.w),
            ),
            child: Column(
              children: [
                Container(
                  width: 50.r,
                  height: 50.r,
                  decoration: BoxDecoration(
                    color: catColor.withOpacity(0.18),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getIcon(category.iconName),
                    color: catColor,
                    size: 24.sp,
                  ),
                ),
                SizedBox(height: 10.h),
                Text(
                  formattedAmount,
                  style: TextStyle(
                    color: typeColor,
                    fontSize: 32.sp,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  category.name,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 16.h),

          // Metadata List Card
          Container(
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(color: AppColors.cardBorder, width: 1.w),
            ),
            child: Column(
              children: [
                _DetailRow(
                  icon: Icons.calendar_today_rounded,
                  label: 'Date',
                  value: formattedDate,
                ),
                Divider(color: AppColors.cardBorder, height: 20.h),
                _DetailRow(
                  icon: Icons.access_time_rounded,
                  label: 'Time',
                  value: formattedTime,
                ),
                if (transaction.note != null &&
                    transaction.note!.isNotEmpty) ...[
                  Divider(color: AppColors.cardBorder, height: 20.h),
                  _DetailRow(
                    icon: Icons.notes_rounded,
                    label: 'Note',
                    value: transaction.note!,
                  ),
                ],
              ],
            ),
          ),

          SizedBox(height: 24.h),

          // Actions Row (Edit & Delete)
          Row(
            children: [
              Expanded(
                child: BouncyPressable(
                  onTap: () {
                    Navigator.of(context).pop();
                    AddTransactionModal.show(context,
                        initialTransaction: transaction);
                  },
                  child: Container(
                    height: 48.h,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.accentGreen.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: AppColors.accentGreen.withOpacity(0.4),
                        width: 1.w,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.edit_rounded,
                          color: AppColors.accentGreen,
                          size: 18.sp,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          'Edit',
                          style: TextStyle(
                            color: AppColors.accentGreen,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: BouncyPressable(
                  onTap: () async {
                    HapticFeedback.mediumImpact();
                    await ref
                        .read(transactionControllerProvider.notifier)
                        .deleteTransaction(transaction.id);
                    if (context.mounted) {
                      Navigator.of(context).pop();
                      CustomToast.show(
                        context,
                        message: 'Transaction deleted',
                        icon: Icons.delete_outline_rounded,
                        iconColor: AppColors.expenseRed,
                      );
                    }
                  },
                  child: Container(
                    height: 48.h,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.expenseRed.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: AppColors.expenseRed.withOpacity(0.4),
                        width: 1.w,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.expenseRed,
                          size: 18.sp,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          'Delete',
                          style: TextStyle(
                            color: AppColors.expenseRed,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    )
        .animate()
        .slideY(begin: 0.06, end: 0, duration: 300.ms, curve: Curves.easeOutCubic)
        .fadeIn(duration: 300.ms);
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

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.accentGreen, size: 18.sp),
        SizedBox(width: 12.w),
        Text(
          label,
          style: TextStyle(
            color: AppColors.textMuted,
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
