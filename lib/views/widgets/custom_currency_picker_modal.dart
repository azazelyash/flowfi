import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../controllers/currency_controller.dart';
import '../../core/theme/app_colors.dart';
import 'bouncy_pressable.dart';

class CustomCurrencyPickerModal extends HookConsumerWidget {
  const CustomCurrencyPickerModal({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CustomCurrencyPickerModal(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeCurrency = ref.watch(currencyControllerProvider);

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

          Text(
            'Select Primary Currency',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'Applies across dashboard, summary cards and transactions',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12.sp,
            ),
          ),

          SizedBox(height: 20.h),

          // Currency Grid List
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: 380.h),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: supportedCurrencies.length,
              itemBuilder: (context, idx) {
                final curr = supportedCurrencies[idx];
                final isSelected = curr.code == activeCurrency.code;

                return Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: BouncyPressable(
                    onTap: () {
                      ref
                          .read(currencyControllerProvider.notifier)
                          .setCurrency(curr);
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 16.w, vertical: 14.h),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.accentGreen.withOpacity(0.14)
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.accentGreen
                              : AppColors.cardBorder,
                          width: 1.w,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38.r,
                            height: 38.r,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.accentGreen.withOpacity(0.2)
                                  : AppColors.background,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              curr.symbol,
                              style: TextStyle(
                                color: isSelected
                                    ? AppColors.accentGreen
                                    : AppColors.textPrimary,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          SizedBox(width: 14.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  curr.name,
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  curr.code,
                                  style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 11.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.accentGreen,
                              size: 20.sp,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    )
        .animate()
        .slideY(begin: 0.06, end: 0, duration: 300.ms, curve: Curves.easeOutCubic)
        .fadeIn(duration: 300.ms);
  }
}
