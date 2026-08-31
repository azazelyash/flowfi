import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

import '../../controllers/category_controller.dart';
import '../../controllers/currency_controller.dart';
import '../../controllers/transaction_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/enums.dart';
import '../../data/models/transaction_model.dart';
import 'add_transaction_modal.dart';
import '../widgets/bouncy_pressable.dart';

class DraftReviewModal extends HookConsumerWidget {
  const DraftReviewModal({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const DraftReviewModal(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txState = ref.watch(transactionControllerProvider);
    final categories = ref.watch(categoryControllerProvider);
    final drafts = txState.draftTransactions;

    final selectedIndex = useState<int>(0);

    if (drafts.isEmpty) {
      return Container(
        padding: EdgeInsets.all(24.r),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
          border: Border.all(color: AppColors.cardBorder, width: 1.w),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_outline_rounded,
                color: AppColors.accentGreen, size: 48.sp),
            SizedBox(height: 12.h),
            Text(
              'All Drafts Reviewed!',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16.h),
            BouncyPressable(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 12.h),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: AppColors.cardBorder, width: 1.w),
                ),
                child: Text(
                  'Close',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final currentIdx = selectedIndex.value.clamp(0, drafts.length - 1);
    final draft = drafts[currentIdx];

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
        children: [
          // Drag handle
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: AppColors.cardBorder,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(height: 16.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Review Draft (${currentIdx + 1}/${drafts.length})',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: AppColors.warningYellow.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  'Auto-Tracked SMS',
                  style: TextStyle(
                    color: AppColors.warningYellow,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 20.h),

          // Card preview
          Container(
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(color: AppColors.cardBorder, width: 1.w),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      draft.type == TransactionType.expense ? 'Expense' : 'Income',
                      style: TextStyle(
                        color: draft.type == TransactionType.expense
                            ? AppColors.expenseRed
                            : AppColors.incomeGreen,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      DateFormat('MMM dd, yyyy • hh:mm a').format(draft.date),
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11.sp,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Text(
                  '${ref.watch(currencySymbolProvider)}${NumberFormat('#,##0.00').format(draft.amount)}',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 32.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  draft.note.isNotEmpty ? draft.note : 'No note provided',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          SizedBox(height: 16.h),

          // Category selection label
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Select Category',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(height: 8.h),

          // Category chips horizontal scroll
          SizedBox(
            height: 38.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (context, idx) {
                final cat = categories[idx];
                final isSelected = cat.id == draft.categoryId;

                return Padding(
                  padding: EdgeInsets.only(right: 8.w),
                  child: BouncyPressable(
                    onTap: () {
                      final updated = TransactionModel(
                        id: draft.id,
                        amount: draft.amount,
                        type: draft.type,
                        categoryId: cat.id,
                        date: draft.date,
                        note: draft.note,
                        receiptImagePath: draft.receiptImagePath,
                        status: TransactionStatus.draft,
                      );
                      ref.read(transactionControllerProvider.notifier).addTransaction(updated);
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.accentGreen.withOpacity(0.2)
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(10.r),
                        border: Border.all(
                          color: isSelected ? AppColors.accentGreen : AppColors.cardBorder,
                          width: 1.w,
                        ),
                      ),
                      child: Text(
                        cat.name,
                        style: TextStyle(
                          color: isSelected ? AppColors.accentGreen : AppColors.textPrimary,
                          fontSize: 12.sp,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          SizedBox(height: 24.h),

          // Action Buttons: Discard / Edit / Approve
          Row(
            children: [
              Expanded(
                child: BouncyPressable(
                  onTap: () {
                    ref.read(transactionControllerProvider.notifier).deleteTransaction(draft.id);
                  },
                  child: Container(
                    height: 48.h,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.errorRed.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: AppColors.errorRed.withOpacity(0.4), width: 1.w),
                    ),
                    child: Text(
                      'Discard',
                      style: TextStyle(
                        color: AppColors.errorRed,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: BouncyPressable(
                  onTap: () {
                    Navigator.of(context).pop();
                    AddTransactionModal.show(context, initialTransaction: draft);
                  },
                  child: Container(
                    height: 48.h,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.accentGreen.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: AppColors.accentGreen.withOpacity(0.4), width: 1.w),
                    ),
                    child: Text(
                      'Edit',
                      style: TextStyle(
                        color: AppColors.accentGreen,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                flex: 2,
                child: BouncyPressable(
                  onTap: () {
                    final approved = TransactionModel(
                      id: draft.id,
                      amount: draft.amount,
                      type: draft.type,
                      categoryId: draft.categoryId,
                      date: draft.date,
                      note: draft.note,
                      receiptImagePath: draft.receiptImagePath,
                      status: TransactionStatus.confirmed,
                    );
                    ref.read(transactionControllerProvider.notifier).approveDraftTransaction(approved);
                  },
                  child: Container(
                    height: 48.h,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primaryMint,
                      borderRadius: BorderRadius.circular(14.r),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryMint.withOpacity(0.3),
                          blurRadius: 12.r,
                          offset: Offset(0, 3.h),
                        ),
                      ],
                    ),
                    child: Text(
                      'Approve Draft',
                      style: TextStyle(
                        color: AppColors.background,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                      ),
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
}

class DraftPendingBanner extends HookConsumerWidget {
  final VoidCallback onTapReview;

  const DraftPendingBanner({super.key, required this.onTapReview});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txState = ref.watch(transactionControllerProvider);
    final drafts = txState.draftTransactions;

    if (drafts.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: BouncyPressable(
        onTap: onTapReview,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: AppColors.accentGreen.withOpacity(0.14),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
                color: AppColors.accentGreen.withOpacity(0.4), width: 1.w),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(6.r),
                decoration: BoxDecoration(
                  color: AppColors.accentGreen.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.mark_email_unread_rounded,
                    color: AppColors.accentGreen, size: 18.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${drafts.length} SMS Draft Pending',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Tap to review and approve auto-logged transactions',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.sp,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded,
                  color: AppColors.accentGreen, size: 20.sp),
            ],
          ),
        ),
      ),
    );
  }
}
