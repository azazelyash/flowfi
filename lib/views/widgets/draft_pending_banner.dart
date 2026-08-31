import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../controllers/transaction_controller.dart';
import '../../core/theme/app_colors.dart';

class DraftPendingBanner extends HookConsumerWidget {
  final VoidCallback onTapReview;

  const DraftPendingBanner({super.key, required this.onTapReview});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txState = ref.watch(transactionControllerProvider);
    final draftsCount = txState.draftTransactions.length;

    if (draftsCount == 0) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: GestureDetector(
        onTap: onTapReview,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: AppColors.warningYellow.withOpacity(0.15),
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.warningYellow, width: 1.w),
          ),
          child: Row(
            children: [
              Icon(Icons.mark_email_unread_rounded,
                  color: AppColors.warningYellow, size: 20.sp),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  '$draftsCount auto-tracked transaction${draftsCount > 1 ? 's' : ''} pending review',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                'Review',
                style: TextStyle(
                  color: AppColors.warningYellow,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Icon(Icons.chevron_right_rounded,
                  color: AppColors.warningYellow, size: 18.sp),
            ],
          ),
        ),
      ),
    );
  }
}
