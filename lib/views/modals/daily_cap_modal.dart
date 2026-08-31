import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../controllers/category_controller.dart';
import '../../controllers/currency_controller.dart';
import '../../controllers/daily_cap_controller.dart';
import '../../controllers/transaction_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../services/home_widget_service.dart';
import '../widgets/custom_toast.dart';

class DailyCapModal extends HookConsumerWidget {
  final double currentCap;
  final String currencySymbol;

  const DailyCapModal({
    super.key,
    required this.currentCap,
    required this.currencySymbol,
  });

  static Future<void> show(
    BuildContext context, {
    required double currentCap,
    required String currencySymbol,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (context) => DailyCapModal(
        currentCap: currentCap,
        currencySymbol: currencySymbol,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = useTextEditingController(
      text: currentCap > 0 ? currentCap.toStringAsFixed(0) : '',
    );

    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      title: Row(
        children: [
          Icon(Icons.shield_outlined, color: AppColors.accentGreen, size: 22.sp),
          SizedBox(width: 8.w),
          Text(
            'Daily Spending Cap',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Set a maximum daily spending limit. Exceeding this cap turns widget numbers red and triggers a notification alert.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12.sp,
            ),
          ),
          SizedBox(height: 16.h),
          TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            autofocus: true,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
            decoration: InputDecoration(
              prefixText: '$currencySymbol ',
              prefixStyle: TextStyle(
                color: AppColors.accentGreen,
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
              ),
              hintText: 'Enter amount (e.g. 1000)',
              hintStyle: TextStyle(
                color: AppColors.textMuted,
                fontSize: 13.sp,
              ),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: AppColors.accentGreen, width: 1.5.w),
              ),
            ),
          ),
        ],
      ),
      actions: [
        if (currentCap > 0)
          TextButton(
            onPressed: () async {
              await ref.read(dailyCapProvider.notifier).clearDailyCap();
              final txs = ref.read(transactionControllerProvider).transactions;
              final cats = ref.read(categoryControllerProvider);
              final drafts = ref.read(transactionControllerProvider).draftTransactions.length;
              await HomeWidgetService.updateWidgetData(
                transactions: txs,
                categories: cats,
                currencySymbol: currencySymbol,
                pendingDraftCount: drafts,
              );
              if (context.mounted) {
                Navigator.pop(context);
                CustomToast.show(
                  context,
                  message: 'Daily spending cap cleared',
                  icon: Icons.check_circle_outline_rounded,
                );
              }
            },
            child: Text(
              'Clear Cap',
              style: TextStyle(color: AppColors.expenseRed, fontSize: 13.sp),
            ),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13.sp),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.accentGreen,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
          ),
          onPressed: () async {
            final val = double.tryParse(controller.text.trim());
            if (val != null && val > 0) {
              await ref.read(dailyCapProvider.notifier).setDailyCap(val);
              final txs = ref.read(transactionControllerProvider).transactions;
              final cats = ref.read(categoryControllerProvider);
              final drafts = ref.read(transactionControllerProvider).draftTransactions.length;
              await HomeWidgetService.updateWidgetData(
                transactions: txs,
                categories: cats,
                currencySymbol: currencySymbol,
                pendingDraftCount: drafts,
              );
              if (context.mounted) {
                Navigator.pop(context);
                CustomToast.show(
                  context,
                  message: 'Daily cap set to $currencySymbol${val.toStringAsFixed(0)}',
                  icon: Icons.shield_rounded,
                );
              }
            } else {
              await ref.read(dailyCapProvider.notifier).clearDailyCap();
              if (context.mounted) {
                Navigator.pop(context);
              }
            }
          },
          child: Text(
            'Save',
            style: TextStyle(color: AppColors.background, fontSize: 13.sp, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
