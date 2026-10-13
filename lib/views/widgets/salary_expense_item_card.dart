import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

import '../../controllers/category_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/fixed_expense_model.dart';
import '../../data/models/transaction_model.dart';
import '../modals/transaction_details_modal.dart';
import 'bouncy_pressable.dart';

class SalaryExpenseItemCard extends HookConsumerWidget {
  final TransactionModel transaction;
  final String currencySymbol;
  final List<FixedExpenseModel> fixedExpenses;

  const SalaryExpenseItemCard({
    super.key,
    required this.transaction,
    required this.currencySymbol,
    this.fixedExpenses = const [],
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoryControllerProvider);
    final category = categories.where((c) => c.id == transaction.categoryId).firstOrNull ??
        categories.where((c) => c.id == 'misc').firstOrNull;

    final catColor = Color(category?.colorHex ?? 0xFFFF7A59);
    final catName = category?.name ?? 'Expense';
    final hasNote = transaction.note.trim().isNotEmpty;
    final primaryTitle = hasNote ? transaction.note.trim() : catName;

    // Check if this expense matches a fixed bill
    final isLinkedFixed = fixedExpenses.any((fe) =>
        transaction.note.toLowerCase().contains(fe.name.toLowerCase()) ||
        transaction.note.contains('[Fixed: ${fe.id}]'));

    final formatter = NumberFormat.currency(
      symbol: currencySymbol,
      decimalDigits: transaction.amount.truncateToDouble() == transaction.amount ? 0 : 2,
    );

    return BouncyPressable(
      onTap: () => TransactionDetailsModal.show(context, transaction),
      scaleFactor: 0.98,
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isLinkedFixed
                ? AppColors.savingsIndigo.withValues(alpha: 0.35)
                : AppColors.cardBorder,
            width: 1.w,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Category Icon with colored background
            Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: catColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: catColor.withValues(alpha: 0.28),
                  width: 1.w,
                ),
              ),
              child: Icon(
                _getCategoryIcon(category?.iconName),
                color: catColor,
                size: 20.sp,
              ),
            ),

            SizedBox(width: 12.w),

            // Content details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title
                  Text(
                    primaryTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  SizedBox(height: 4.h),

                  // Metadata Badges & Date
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6.w,
                    runSpacing: 4.h,
                    children: [
                      // Category pill with color dot (shown if note was used as primary title)
                      if (hasNote)
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: catColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 5.r,
                                height: 5.r,
                                decoration: BoxDecoration(
                                  color: catColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                catName,
                                style: TextStyle(
                                  color: catColor,
                                  fontSize: 9.5.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Fixed bill badge if linked
                      if (isLinkedFixed)
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: AppColors.savingsIndigo.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.repeat_rounded,
                                color: AppColors.savingsIndigo,
                                size: 10.sp,
                              ),
                              SizedBox(width: 3.w),
                              Text(
                                'Fixed Bill',
                                style: TextStyle(
                                  color: AppColors.savingsIndigo,
                                  fontSize: 9.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),

                      // SMS Tag
                      if (transaction.smsSender != null &&
                          transaction.smsSender!.trim().isNotEmpty)
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: AppColors.accentCyan.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.sms_outlined,
                                color: AppColors.accentCyan,
                                size: 9.sp,
                              ),
                              SizedBox(width: 3.w),
                              Text(
                                transaction.smsSender!,
                                style: TextStyle(
                                  color: AppColors.accentCyan,
                                  fontSize: 8.5.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Receipt indicator
                      if (transaction.receiptImagePath != null)
                        Icon(
                          Icons.receipt_long_rounded,
                          color: AppColors.textMuted,
                          size: 12.sp,
                        ),

                      // Date and time
                      Text(
                        DateFormat('d MMM, h:mm a').format(transaction.date),
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(width: 10.w),

            // Amount
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '-${formatter.format(transaction.amount)}',
                  style: TextStyle(
                    color: AppColors.expenseRed,
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2.h),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textMuted.withValues(alpha: 0.4),
                  size: 14.sp,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String? iconName) {
    switch (iconName) {
      case 'restaurant':
        return Icons.restaurant_rounded;
      case 'local_grocery_store':
        return Icons.local_grocery_store_rounded;
      case 'home':
        return Icons.home_rounded;
      case 'directions_car':
        return Icons.directions_car_rounded;
      case 'shopping_bag':
        return Icons.shopping_bag_rounded;
      case 'movie':
        return Icons.movie_rounded;
      case 'devices':
        return Icons.devices_rounded;
      case 'local_hospital':
        return Icons.local_hospital_rounded;
      case 'school':
        return Icons.school_rounded;
      case 'flight':
        return Icons.flight_rounded;
      case 'account_balance':
        return Icons.account_balance_rounded;
      case 'spa':
        return Icons.spa_rounded;
      case 'account_balance_wallet':
        return Icons.account_balance_wallet_rounded;
      case 'work':
        return Icons.work_rounded;
      case 'trending_up':
        return Icons.trending_up_rounded;
      case 'apartment':
        return Icons.apartment_rounded;
      case 'storefront':
        return Icons.storefront_rounded;
      case 'card_giftcard':
        return Icons.card_giftcard_rounded;
      case 'attach_money':
        return Icons.attach_money_rounded;
      default:
        return Icons.category_rounded;
    }
  }
}
