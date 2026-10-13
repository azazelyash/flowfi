import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import 'bouncy_pressable.dart';
import 'salary_cycle_picker_modal.dart';

class SalaryCycleSelector extends StatelessWidget {
  final DateTime cycleStart;
  final DateTime cycleEnd;
  final int cycleOffset;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onResetToCurrent;

  const SalaryCycleSelector({
    super.key,
    required this.cycleStart,
    required this.cycleEnd,
    required this.cycleOffset,
    required this.onPrevious,
    required this.onNext,
    required this.onResetToCurrent,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('d MMM');
    final rangeText = '${dateFormat.format(cycleStart)} – ${dateFormat.format(cycleEnd)}';
    final isCurrent = cycleOffset == 0;
    final yearText = DateFormat('yyyy').format(cycleStart);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Main Selector Bar
        Container(
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(
              color: isCurrent
                  ? AppColors.cardBorder
                  : AppColors.accentCyan.withValues(alpha: 0.35),
              width: 1.2.w,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 12.r,
                offset: Offset(0, 4.h),
              ),
            ],
          ),
          child: Row(
            children: [
              // Previous cycle button
              BouncyPressable(
                onTap: onPrevious,
                scaleFactor: 0.92,
                child: Container(
                  width: 38.r,
                  height: 38.r,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.cardBorder, width: 1.w),
                  ),
                  child: Icon(
                    Icons.chevron_left_rounded,
                    color: AppColors.textPrimary,
                    size: 22.sp,
                  ),
                ),
              ),

              SizedBox(width: 8.w),

              // Interactive Center Picker Card
              Expanded(
                child: BouncyPressable(
                  onTap: () => SalaryCyclePickerModal.show(context),
                  scaleFactor: 0.98,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                    decoration: BoxDecoration(
                      color: AppColors.background.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: isCurrent
                            ? AppColors.cardBorder
                            : AppColors.accentCyan.withValues(alpha: 0.25),
                        width: 1.w,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 26.r,
                          height: 26.r,
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? AppColors.accentGreen.withValues(alpha: 0.16)
                                : AppColors.accentCyan.withValues(alpha: 0.16),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isCurrent
                                ? Icons.calendar_today_rounded
                                : Icons.history_rounded,
                            color: isCurrent
                                ? AppColors.accentGreen
                                : AppColors.accentCyan,
                            size: 13.sp,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Flexible(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      rangeText,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 6.w),
                                  if (isCurrent)
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 6.w, vertical: 2.h),
                                      decoration: BoxDecoration(
                                        color: AppColors.accentGreen
                                            .withValues(alpha: 0.18),
                                        borderRadius: BorderRadius.circular(6.r),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 5.r,
                                            height: 5.r,
                                            decoration: const BoxDecoration(
                                              color: AppColors.accentGreen,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          SizedBox(width: 4.w),
                                          Text(
                                            'ACTIVE',
                                            style: TextStyle(
                                              color: AppColors.accentGreen,
                                              fontSize: 8.5.sp,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  else
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 6.w, vertical: 2.h),
                                      decoration: BoxDecoration(
                                        color: AppColors.accentCyan
                                            .withValues(alpha: 0.18),
                                        borderRadius: BorderRadius.circular(6.r),
                                      ),
                                      child: Text(
                                        'PAST (${cycleOffset.abs()}M)',
                                        style: TextStyle(
                                          color: AppColors.accentCyan,
                                          fontSize: 8.5.sp,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              SizedBox(height: 2.h),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    yearText,
                                    style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  SizedBox(width: 4.w),
                                  Text(
                                    '• Tap to switch',
                                    style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 9.5.sp,
                                    ),
                                  ),
                                  SizedBox(width: 2.w),
                                  Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: AppColors.textMuted,
                                    size: 13.sp,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(width: 8.w),

              // Next cycle button
              BouncyPressable(
                onTap: isCurrent ? null : onNext,
                scaleFactor: 0.92,
                child: Container(
                  width: 38.r,
                  height: 38.r,
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? AppColors.background.withValues(alpha: 0.4)
                        : AppColors.background,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isCurrent
                          ? AppColors.cardBorder.withValues(alpha: 0.4)
                          : AppColors.cardBorder,
                      width: 1.w,
                    ),
                  ),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: isCurrent
                        ? AppColors.textMuted.withValues(alpha: 0.3)
                        : AppColors.textPrimary,
                    size: 22.sp,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Quick return button when viewing a past cycle
        if (!isCurrent) ...[
          SizedBox(height: 8.h),
          Align(
            alignment: Alignment.center,
            child: BouncyPressable(
              onTap: onResetToCurrent,
              scaleFactor: 0.96,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: AppColors.accentGreen.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: AppColors.accentGreen.withValues(alpha: 0.35),
                    width: 1.w,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.restore_rounded,
                      color: AppColors.accentGreen,
                      size: 13.sp,
                    ),
                    SizedBox(width: 5.w),
                    Text(
                      'Back to Active Cycle',
                      style: TextStyle(
                        color: AppColors.accentGreen,
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            )
                .animate()
                .fadeIn(duration: 250.ms)
                .slideY(begin: -0.15, end: 0, curve: Curves.easeOutCubic),
          ),
        ],
      ],
    );
  }
}
