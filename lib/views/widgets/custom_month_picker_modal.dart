import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
    final selectedMonth = useState<int>(initialDate.month);

    final months = const [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        border: Border.all(color: AppColors.cardBorder, width: 1.w),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: AppColors.cardBorder,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(height: 16.h),
          // Year Selector Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              BouncyPressable(
                onTap: () => selectedYear.value--,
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
              Text(
                '${selectedYear.value}',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              BouncyPressable(
                onTap: () => selectedYear.value++,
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
          // Month Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 12.h,
              crossAxisSpacing: 12.w,
              childAspectRatio: 1.8,
            ),
            itemCount: 12,
            itemBuilder: (context, index) {
              final monthNum = index + 1;
              final isSelected = selectedMonth.value == monthNum;

              return BouncyPressable(
                onTap: () {
                  selectedMonth.value = monthNum;
                  final newDate = DateTime(selectedYear.value, monthNum, 1);
                  onMonthSelected(newDate);
                  Navigator.of(context).pop();
                },
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.accentGreen.withOpacity(0.2)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(
                      color: isSelected ? AppColors.accentGreen : AppColors.cardBorder,
                      width: 1.5.w,
                    ),
                  ),
                  child: Text(
                    months[index],
                    style: TextStyle(
                      color: isSelected ? AppColors.accentGreen : AppColors.textPrimary,
                      fontSize: 13.sp,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    ),
                  ),
                ),
              );
            },
          ),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }
}
