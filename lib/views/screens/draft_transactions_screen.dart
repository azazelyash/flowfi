import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

import '../../controllers/audio_controller.dart';
import '../../controllers/category_controller.dart';
import '../../controllers/currency_controller.dart';
import '../../controllers/transaction_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/enums.dart';
import '../modals/add_transaction_modal.dart';
import '../widgets/bouncy_pressable.dart';
import '../widgets/custom_toast.dart';

class DraftTransactionsScreen extends HookConsumerWidget {
  const DraftTransactionsScreen({super.key});

  static Future<void> navigate(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const DraftTransactionsScreen()),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txState = ref.watch(transactionControllerProvider);
    final categories = ref.watch(categoryControllerProvider);
    final currencySymbol = ref.watch(currencySymbolProvider);

    final drafts = txState.draftTransactions;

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
          'Pending SMS Drafts (${drafts.length})',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (drafts.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(right: 16.w),
              child: BouncyPressable(
                onTap: () async {
                  for (final draft in drafts) {
                    final approved = draft.copyWith(
                        status: TransactionStatus.confirmed);
                    await ref
                        .read(transactionControllerProvider.notifier)
                        .approveDraftTransaction(approved);
                  }
                  await ref
                      .read(audioControllerProvider.notifier)
                      .playExpenseAddedChime();
                  if (context.mounted) {
                    CustomToast.show(
                      context,
                      message: 'All ${drafts.length} drafts approved!',
                      icon: Icons.done_all_rounded,
                    );
                  }
                },
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: AppColors.accentGreen.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                        color: AppColors.accentGreen.withValues(alpha: 0.4),
                        width: 1.w),
                  ),
                  child: Text(
                    'Approve All',
                    style: TextStyle(
                      color: AppColors.accentGreen,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: drafts.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.mark_email_read_rounded,
                        color: AppColors.accentGreen, size: 54.sp),
                    SizedBox(height: 16.h),
                    Text(
                      'No Pending Drafts!',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'All bank SMS transactions have been reviewed',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13.sp,
                      ),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: EdgeInsets.only(
                  left: 20.w,
                  right: 20.w,
                  top: 20.h,
                  bottom: 20.h + MediaQuery.of(context).padding.bottom,
                ),
                itemCount: drafts.length,
                itemBuilder: (context, idx) {
                  final draft = drafts[idx];
                  final category = categories.firstWhere(
                    (c) => c.id == draft.categoryId,
                    orElse: () => categories.first,
                  );
                  final catColor = Color(category.colorHex);

                  final isExpense = draft.type == TransactionType.expense;
                  final isSavings = draft.type == TransactionType.savings;
                  final amountColor = isExpense
                      ? AppColors.expenseRed
                      : isSavings
                          ? AppColors.savingsIndigo
                          : AppColors.incomeGreen;
                  final sign = isExpense ? '-' : '+';

                  return Container(
                    margin: EdgeInsets.only(bottom: 12.h),
                    padding: EdgeInsets.all(16.r),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20.r),
                      border:
                          Border.all(color: AppColors.cardBorder, width: 1.w),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 12.r,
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
                              width: 40.r,
                              height: 40.r,
                              decoration: BoxDecoration(
                                color: catColor.withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _getCategoryIcon(category.iconName),
                                color: catColor,
                                size: 20.sp,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    draft.note.isNotEmpty
                                        ? draft.note
                                        : 'Auto SMS Draft',
                                    style: TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    DateFormat('d MMM yyyy, h:mm a')
                                        .format(draft.date),
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 11.sp,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '$sign$currencySymbol${draft.amount.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: amountColor,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 14.h),
                        Divider(color: AppColors.cardBorder, height: 1.h),
                        SizedBox(height: 12.h),
                        Row(
                          children: [
                            // Type Badge
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 8.w, vertical: 4.h),
                              decoration: BoxDecoration(
                                color: amountColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Text(
                                draft.type.name[0].toUpperCase() +
                                    draft.type.name.substring(1),
                                style: TextStyle(
                                  color: amountColor,
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            SizedBox(width: 6.w),
                            // Category Badge
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 10.w, vertical: 4.h),
                              decoration: BoxDecoration(
                                color: catColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Text(
                                category.name,
                                style: TextStyle(
                                  color: catColor,
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const Spacer(),
                            // Edit Button
                            BouncyPressable(
                              onTap: () => AddTransactionModal.show(context, initialTransaction: draft),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 10.w, vertical: 6.h),
                                decoration: BoxDecoration(
                                  color: AppColors.accentGreen.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10.r),
                                  border: Border.all(
                                      color: AppColors.accentGreen.withValues(alpha: 0.4), width: 1.w),
                                ),
                                child: Text(
                                  'Edit',
                                  style: TextStyle(
                                    color: AppColors.accentGreen,
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 6.w),
                            // Dismiss Button
                            BouncyPressable(
                              onTap: () async {
                                await ref
                                    .read(transactionControllerProvider
                                        .notifier)
                                    .deleteTransaction(draft.id);
                                if (context.mounted) {
                                  CustomToast.show(
                                    context,
                                    message: 'Draft dismissed',
                                    icon: Icons.delete_outline_rounded,
                                    iconColor: AppColors.expenseRed,
                                  );
                                }
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 12.w, vertical: 6.h),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: BorderRadius.circular(10.r),
                                  border: Border.all(
                                      color: AppColors.cardBorder, width: 1.w),
                                ),
                                child: Text(
                                  'Dismiss',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            // Approve Button
                            BouncyPressable(
                              onTap: () async {
                                final approved = draft.copyWith(
                                    status: TransactionStatus.confirmed);
                                await ref
                                    .read(transactionControllerProvider
                                        .notifier)
                                    .approveDraftTransaction(approved);
                                await ref
                                    .read(audioControllerProvider.notifier)
                                    .playExpenseAddedChime();
                                if (context.mounted) {
                                  CustomToast.show(
                                    context,
                                    message: 'Draft approved!',
                                    icon: Icons.check_circle_rounded,
                                  );
                                }
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 16.w, vertical: 6.h),
                                decoration: BoxDecoration(
                                  color: AppColors.accentGreen,
                                  borderRadius: BorderRadius.circular(10.r),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          AppColors.accentGreen.withValues(alpha: 0.3),
                                      blurRadius: 8.r,
                                      offset: Offset(0, 2.h),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  'Approve',
                                  style: TextStyle(
                                    color: AppColors.background,
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.bold,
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
                      .fadeIn(duration: 250.ms)
                      .slideY(begin: 0.05, end: 0, duration: 250.ms);
                },
              ),
      ),
    );
  }

  IconData _getCategoryIcon(String name) {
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
