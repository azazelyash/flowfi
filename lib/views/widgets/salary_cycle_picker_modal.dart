import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

import '../../controllers/salary_controller.dart';
import '../../core/theme/app_colors.dart';
import 'bouncy_pressable.dart';

class SalaryCyclePickerModal extends ConsumerWidget {
  const SalaryCyclePickerModal({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const SalaryCyclePickerModal(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salaryState = ref.watch(salaryPlannerProvider);
    final cycles = ref.read(salaryPlannerProvider.notifier).getAvailableCycles(count: 12);
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final dateFormat = DateFormat('d MMM');

    return Container(
      constraints: BoxConstraints(maxHeight: 0.75.sh),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        border: Border.all(color: AppColors.cardBorder, width: 1.w),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Padding(
              padding: EdgeInsets.only(top: 10.h, bottom: 8.h),
              child: Center(
                child: Container(
                  width: 38.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColors.textMuted.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
            ),
            // Header
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 8.h),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8.r),
                    decoration: BoxDecoration(
                      color: AppColors.accentGreen.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(
                      Icons.calendar_month_rounded,
                      color: AppColors.accentGreen,
                      size: 20.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Select Salary Cycle',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'Pick a past cycle to view historical budget and expenses',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  BouncyPressable(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: EdgeInsets.all(6.r),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.cardBorder, width: 1.w),
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        color: AppColors.textMuted,
                        size: 18.sp,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(color: AppColors.cardBorder, height: 1.h),
            // Cycle List
            Flexible(
              child: ListView.separated(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h + bottomInset),
                shrinkWrap: true,
                itemCount: cycles.length,
                separatorBuilder: (context, index) => SizedBox(height: 8.h),
                itemBuilder: (context, index) {
                  final cycle = cycles[index];
                  final isSelected = cycle.offset == salaryState.cycleOffset;
                  final rangeText = '${dateFormat.format(cycle.start)} – ${dateFormat.format(cycle.end)}';
                  final monthYearText = DateFormat('MMMM yyyy').format(cycle.start);

                  return BouncyPressable(
                    onTap: () {
                      ref.read(salaryPlannerProvider.notifier).setCycleOffset(cycle.offset);
                      Navigator.of(context).pop();
                    },
                    scaleFactor: 0.98,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.accentGreen.withValues(alpha: 0.10)
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.accentGreen.withValues(alpha: 0.6)
                              : AppColors.cardBorder,
                          width: isSelected ? 1.5.w : 1.w,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38.r,
                            height: 38.r,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.accentGreen.withValues(alpha: 0.2)
                                  : AppColors.surface,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.accentGreen.withValues(alpha: 0.5)
                                    : AppColors.cardBorder,
                                width: 1.w,
                              ),
                            ),
                            child: Icon(
                              cycle.isCurrent
                                  ? Icons.event_available_rounded
                                  : Icons.calendar_today_rounded,
                              color: isSelected
                                  ? AppColors.accentGreen
                                  : (cycle.isCurrent
                                      ? AppColors.primaryMint
                                      : AppColors.textMuted),
                              size: 18.sp,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      rangeText,
                                      style: TextStyle(
                                        color: isSelected
                                            ? AppColors.textPrimary
                                            : AppColors.textPrimary,
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(width: 6.w),
                                    if (cycle.isCurrent)
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 6.w, vertical: 2.h),
                                        decoration: BoxDecoration(
                                          color: AppColors.accentGreen.withValues(alpha: 0.18),
                                          borderRadius: BorderRadius.circular(6.r),
                                        ),
                                        child: Text(
                                          'ACTIVE',
                                          style: TextStyle(
                                            color: AppColors.accentGreen,
                                            fontSize: 9.sp,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                SizedBox(height: 3.h),
                                Row(
                                  children: [
                                    Text(
                                      monthYearText,
                                      style: TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 11.sp,
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    Text(
                                      '•',
                                      style: TextStyle(
                                          color: AppColors.textMuted, fontSize: 10.sp),
                                    ),
                                    SizedBox(width: 8.w),
                                    Text(
                                      cycle.isCurrent
                                          ? 'Current Cycle'
                                          : (cycle.hasData
                                              ? '${cycle.transactionCount} transactions'
                                              : 'No data (0)'),
                                      style: TextStyle(
                                        color: cycle.hasData
                                            ? AppColors.accentCyan
                                            : AppColors.textMuted,
                                        fontSize: 10.sp,
                                        fontWeight: cycle.hasData
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            Container(
                              padding: EdgeInsets.all(4.r),
                              decoration: const BoxDecoration(
                                color: AppColors.accentGreen,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.check_rounded,
                                color: AppColors.background,
                                size: 14.sp,
                              ),
                            )
                          else
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: AppColors.textMuted.withValues(alpha: 0.5),
                              size: 14.sp,
                            ),
                        ],
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 200.ms, delay: (20 * index).ms)
                      .slideY(begin: 0.05, end: 0, curve: Curves.easeOutCubic);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
