import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import 'bouncy_pressable.dart';

class CustomMonthPickerModal extends HookWidget {
  final DateTime initialDate;
  final ValueChanged<DateTime> onMonthSelected;

  const CustomMonthPickerModal({
    super.key,
    required this.initialDate,
    required this.onMonthSelected,
  });

  static Future<void> show(
    BuildContext context, {
    required DateTime initialDate,
    required ValueChanged<DateTime> onMonthSelected,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CustomMonthPickerModal(
        initialDate: initialDate,
        onMonthSelected: onMonthSelected,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedYear = useState<int>(initialDate.year);
    final now = DateTime.now();

    final months = const [
      'Jan', 'Feb', 'Mar', 'Apr',
      'May', 'Jun', 'Jul', 'Aug',
      'Sep', 'Oct', 'Nov', 'Dec',
    ];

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

          // Header with Year Switcher
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              BouncyPressable(
                onTap: () {
                  HapticFeedback.selectionClick();
                  selectedYear.value -= 1;
                },
                child: Container(
                  padding: EdgeInsets.all(8.r),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.cardBorder, width: 1.w),
                  ),
                  child: Icon(Icons.chevron_left_rounded,
                      color: AppColors.accentGreen, size: 20.sp),
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.2),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
                child: Text(
                  '${selectedYear.value}',
                  key: ValueKey(selectedYear.value),
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              BouncyPressable(
                onTap: () {
                  HapticFeedback.selectionClick();
                  selectedYear.value += 1;
                },
                child: Container(
                  padding: EdgeInsets.all(8.r),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.cardBorder, width: 1.w),
                  ),
                  child: Icon(Icons.chevron_right_rounded,
                      color: AppColors.accentGreen, size: 20.sp),
                ),
              ),
            ],
          ),

          SizedBox(height: 20.h),

          // 12 Months Grid (3 columns x 4 rows)
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: ScaleTransition(
                  scale: Tween<double>(begin: 0.96, end: 1.0).animate(anim),
                  child: child),
            ),
            child: GridView.builder(
              key: ValueKey(selectedYear.value),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12.w,
                mainAxisSpacing: 12.h,
                childAspectRatio: 2.2,
              ),
              itemCount: 12,
              itemBuilder: (context, idx) {
                final monthNum = idx + 1;
                final isSelected = selectedYear.value == initialDate.year &&
                    monthNum == initialDate.month;
                final isCurrent =
                    selectedYear.value == now.year && monthNum == now.month;

                return BouncyPressable(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onMonthSelected(DateTime(selectedYear.value, monthNum, 1));
                    Navigator.of(context).pop();
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.accentGreen
                          : isCurrent
                              ? AppColors.accentGreen.withOpacity(0.14)
                              : AppColors.surface,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.accentGreen
                            : isCurrent
                                ? AppColors.accentGreen.withOpacity(0.5)
                                : AppColors.cardBorder,
                        width: 1.w,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppColors.accentGreen.withOpacity(0.35),
                                blurRadius: 10.r,
                                offset: Offset(0, 3.h),
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      months[idx],
                      style: TextStyle(
                        color: isSelected
                            ? AppColors.background
                            : isCurrent
                                ? AppColors.accentGreen
                                : AppColors.textPrimary,
                        fontSize: 14.sp,
                        fontWeight:
                            isSelected || isCurrent ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 8.h),
        ],
      ),
    )
        .animate()
        .slideY(begin: 0.06, end: 0, duration: 300.ms, curve: Curves.easeOutCubic)
        .fadeIn(duration: 300.ms);
  }
}
