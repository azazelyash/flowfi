import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import 'bouncy_pressable.dart';

class CustomDatePickerModal extends HookWidget {
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onDateSelected;

  CustomDatePickerModal({
    super.key,
    required this.initialDate,
    required this.onDateSelected,
    DateTime? firstDate,
    DateTime? lastDate,
  })  : firstDate = firstDate ?? DateTime(2020),
        lastDate = lastDate ?? DateTime(2030, 12, 31);

  static Future<void> show(
    BuildContext context, {
    required DateTime initialDate,
    required ValueChanged<DateTime> onDateSelected,
    DateTime? firstDate,
    DateTime? lastDate,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CustomDatePickerModal(
        initialDate: initialDate,
        onDateSelected: onDateSelected,
        firstDate: firstDate,
        lastDate: lastDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewedMonth = useState<DateTime>(DateTime(initialDate.year, initialDate.month, 1));
    final selectedDate = useState<DateTime>(initialDate);

    final daysInMonth = DateTime(viewedMonth.value.year, viewedMonth.value.month + 1, 0).day;
    final firstWeekday = DateTime(viewedMonth.value.year, viewedMonth.value.month, 1).weekday % 7;
    // Always 6 rows so the sheet height never shifts when months have 4/5/6 row layouts
    const int fixedRows = 6;

    void prevMonth() {
      final d = viewedMonth.value;
      viewedMonth.value = DateTime(d.year, d.month - 1, 1);
    }

    void nextMonth() {
      final d = viewedMonth.value;
      viewedMonth.value = DateTime(d.year, d.month + 1, 1);
    }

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
          SizedBox(height: 20.h),

          // Month / Year navigation header
          Row(
            children: [
              BouncyPressable(
                onTap: prevMonth,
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
              Expanded(
                child: AnimatedSwitcher(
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
                    DateFormat('MMMM yyyy').format(viewedMonth.value),
                    key: ValueKey(viewedMonth.value),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              BouncyPressable(
                onTap: nextMonth,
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
          SizedBox(height: 16.h),

          // Weekday headers
          Row(
            children: ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa']
                .map((d) => Expanded(
                      child: Text(
                        d,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ))
                .toList(),
          ),
          SizedBox(height: 8.h),

          // Calendar grid
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: ScaleTransition(scale: Tween<double>(begin: 0.96, end: 1.0).animate(anim), child: child),
            ),
            child: SizedBox(
              key: ValueKey(viewedMonth.value),
              child: Column(
                children: List.generate(fixedRows, (rowIdx) {
                  return Row(
                    children: List.generate(7, (colIdx) {
                      final cellIdx = rowIdx * 7 + colIdx;
                      final dayNum = cellIdx - firstWeekday + 1;
                      final isValid = dayNum >= 1 && dayNum <= daysInMonth;

                      if (!isValid) {
                        // Empty cells maintain height so grid is always 6 rows tall
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.all(3.r),
                            child: SizedBox(height: 40.h),
                          ),
                        );
                      }

                      final thisDate = DateTime(viewedMonth.value.year, viewedMonth.value.month, dayNum);
                      final isSelected = selectedDate.value.year == thisDate.year &&
                          selectedDate.value.month == thisDate.month &&
                          selectedDate.value.day == thisDate.day;
                      final isToday = DateTime.now().year == thisDate.year &&
                          DateTime.now().month == thisDate.month &&
                          DateTime.now().day == thisDate.day;
                      final isOutOfRange = thisDate.isBefore(firstDate) || thisDate.isAfter(lastDate);

                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(3.r),
                          child: BouncyPressable(
                            onTap: isOutOfRange
                                ? null
                                : () {
                                    selectedDate.value = thisDate;
                                    onDateSelected(thisDate);
                                    Navigator.of(context).pop();
                                  },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeOutCubic,
                              height: 40.h,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.accentGreen
                                    : isToday
                                        ? AppColors.accentGreen.withOpacity(0.12)
                                        : Colors.transparent,
                                borderRadius: BorderRadius.circular(12.r),
                                border: isToday && !isSelected
                                    ? Border.all(color: AppColors.accentGreen.withOpacity(0.4), width: 1.w)
                                    : null,
                              ),
                              child: Text(
                                '$dayNum',
                                style: TextStyle(
                                  color: isSelected
                                      ? AppColors.background
                                      : isOutOfRange
                                          ? AppColors.textMuted
                                          : AppColors.textPrimary,
                                  fontSize: 13.sp,
                                  fontWeight: isSelected || isToday ? FontWeight.bold : FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  );
                }),
              ),
            ),
          ),
          SizedBox(height: 8.h),
        ],
      ),
    )
        .animate()
        .slideY(begin: 0.06, end: 0, duration: 320.ms, curve: Curves.easeOutCubic)
        .fadeIn(duration: 320.ms);
  }
}
