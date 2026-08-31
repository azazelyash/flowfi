import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

import '../../controllers/category_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/enums.dart';
import '../widgets/bouncy_pressable.dart';
import '../widgets/custom_date_picker_modal.dart';
import '../widgets/custom_month_picker_modal.dart';

enum TimeframeMode { allTime, month, day }

class TransactionFilterState {
  final TimeframeMode timeframeMode;
  final DateTime? selectedMonth;
  final DateTime? selectedDay;
  final String categoryId;
  final TransactionType? type;

  const TransactionFilterState({
    this.timeframeMode = TimeframeMode.month,
    this.selectedMonth,
    this.selectedDay,
    this.categoryId = 'ALL',
    this.type,
  });

  TransactionFilterState copyWith({
    TimeframeMode? timeframeMode,
    DateTime? selectedMonth,
    DateTime? selectedDay,
    String? categoryId,
    TransactionType? type,
    bool clearMonth = false,
    bool clearDay = false,
    bool clearType = false,
  }) {
    return TransactionFilterState(
      timeframeMode: timeframeMode ?? this.timeframeMode,
      selectedMonth: clearMonth ? null : (selectedMonth ?? this.selectedMonth),
      selectedDay: clearDay ? null : (selectedDay ?? this.selectedDay),
      categoryId: categoryId ?? this.categoryId,
      type: clearType ? null : (type ?? this.type),
    );
  }

  int get activeFilterCount {
    int count = 0;
    if (timeframeMode != TimeframeMode.allTime) count++;
    if (categoryId != 'ALL') count++;
    if (type != null) count++;
    return count;
  }
}

class TransactionFilterModal extends HookConsumerWidget {
  final TransactionFilterState initialState;
  final ValueChanged<TransactionFilterState> onApply;

  const TransactionFilterModal({
    super.key,
    required this.initialState,
    required this.onApply,
  });

  static Future<void> show(
    BuildContext context, {
    required TransactionFilterState initialState,
    required ValueChanged<TransactionFilterState> onApply,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TransactionFilterModal(
        initialState: initialState,
        onApply: onApply,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoryControllerProvider);

    final modeState = useState<TimeframeMode>(initialState.timeframeMode);
    final monthState = useState<DateTime?>(
      initialState.selectedMonth ?? DateTime.now(),
    );
    final dayState = useState<DateTime?>(
      initialState.selectedDay ?? DateTime.now(),
    );
    final categoryState = useState<String>(initialState.categoryId);
    final typeState = useState<TransactionType?>(initialState.type);

    return Container(
      padding: EdgeInsets.only(
        left: 20.w,
        right: 20.w,
        top: 20.h,
        bottom: 28.h +
            (MediaQuery.of(context).viewPadding.bottom > 0
                ? MediaQuery.of(context).viewPadding.bottom
                : 12.h),
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        border: Border.all(color: AppColors.cardBorder, width: 1.w),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle Bar
            Center(
              child: Container(
                width: 38.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColors.cardBorder,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            SizedBox(height: 16.h),

            // Header Title & Reset Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filter Transactions',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                BouncyPressable(
                  onTap: () {
                    modeState.value = TimeframeMode.allTime;
                    categoryState.value = 'ALL';
                    typeState.value = null;
                  },
                  child: Text(
                    'Reset All',
                    style: TextStyle(
                      color: AppColors.expenseRed,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20.h),

            // Section 1: Timeframe / Date Mode
            _SectionLabel(title: 'TIMEFRAME'),
            SizedBox(height: 8.h),
            Container(
              padding: EdgeInsets.all(4.r),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SegmentTab(
                      label: 'All Time',
                      isSelected: modeState.value == TimeframeMode.allTime,
                      onTap: () => modeState.value = TimeframeMode.allTime,
                    ),
                  ),
                  Expanded(
                    child: _SegmentTab(
                      label: 'By Month',
                      isSelected: modeState.value == TimeframeMode.month,
                      onTap: () => modeState.value = TimeframeMode.month,
                    ),
                  ),
                  Expanded(
                    child: _SegmentTab(
                      label: 'Specific Day',
                      isSelected: modeState.value == TimeframeMode.day,
                      onTap: () => modeState.value = TimeframeMode.day,
                    ),
                  ),
                ],
              ),
            ),

            if (modeState.value == TimeframeMode.month) ...[
              SizedBox(height: 10.h),
              BouncyPressable(
                onTap: () {
                  CustomMonthPickerModal.show(
                    context,
                    initialDate: monthState.value ?? DateTime.now(),
                    onMonthSelected: (picked) => monthState.value = picked,
                  );
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: AppColors.accentGreen, width: 1.w),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Selected Month: ${DateFormat('MMMM yyyy').format(monthState.value!)}',
                        style: TextStyle(
                          color: AppColors.accentGreen,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(Icons.calendar_today_rounded,
                          color: AppColors.accentGreen, size: 16.sp),
                    ],
                  ),
                ),
              ),
            ],

            if (modeState.value == TimeframeMode.day) ...[
              SizedBox(height: 10.h),
              BouncyPressable(
                onTap: () {
                  CustomDatePickerModal.show(
                    context,
                    initialDate: dayState.value ?? DateTime.now(),
                    onDateSelected: (picked) => dayState.value = picked,
                  );
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: AppColors.primaryMint, width: 1.w),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Selected Day: ${DateFormat('d MMMM yyyy').format(dayState.value!)}',
                        style: TextStyle(
                          color: AppColors.primaryMint,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(Icons.edit_calendar_rounded,
                          color: AppColors.primaryMint, size: 16.sp),
                    ],
                  ),
                ),
              ),
            ],

            SizedBox(height: 20.h),

            // Section 2: Transaction Type
            _SectionLabel(title: 'TRANSACTION TYPE'),
            SizedBox(height: 8.h),
            Row(
              children: [
                Expanded(
                  child: _OptionChip(
                    label: 'All Types',
                    isSelected: typeState.value == null,
                    onTap: () => typeState.value = null,
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: _OptionChip(
                    label: 'Expenses',
                    isSelected: typeState.value == TransactionType.expense,
                    activeColor: AppColors.expenseRed,
                    onTap: () => typeState.value = TransactionType.expense,
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: _OptionChip(
                    label: 'Income',
                    isSelected: typeState.value == TransactionType.income,
                    activeColor: AppColors.incomeGreen,
                    onTap: () => typeState.value = TransactionType.income,
                  ),
                ),
              ],
            ),

            SizedBox(height: 20.h),

            // Section 3: Categories
            _SectionLabel(title: 'CATEGORY'),
            SizedBox(height: 8.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                _OptionChip(
                  label: 'All Categories',
                  isSelected: categoryState.value == 'ALL',
                  onTap: () => categoryState.value = 'ALL',
                ),
                ...categories.map((c) {
                  return _OptionChip(
                    label: c.name,
                    isSelected: categoryState.value == c.id,
                    onTap: () => categoryState.value = c.id,
                  );
                }),
              ],
            ),

            SizedBox(height: 24.h),

            // Apply Button
            SizedBox(
              width: double.infinity,
              height: 50.h,
              child: BouncyPressable(
                onTap: () {
                  final applied = TransactionFilterState(
                    timeframeMode: modeState.value,
                    selectedMonth: monthState.value,
                    selectedDay: dayState.value,
                    categoryId: categoryState.value,
                    type: typeState.value,
                  );
                  onApply(applied);
                  Navigator.of(context).pop();
                },
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primaryMint,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryMint.withOpacity(0.3),
                        blurRadius: 12.r,
                        offset: Offset(0, 4.h),
                      ),
                    ],
                  ),
                  child: Text(
                    'APPLY FILTERS',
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
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String title;

  const _SectionLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        color: AppColors.textMuted,
        fontSize: 10.sp,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.0,
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SegmentTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BouncyPressable(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.accentGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.background : AppColors.textSecondary,
            fontSize: 11.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _OptionChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color? activeColor;
  final VoidCallback onTap;

  const _OptionChip({
    required this.label,
    required this.isSelected,
    this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = activeColor ?? AppColors.accentGreen;

    return BouncyPressable(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? bg : AppColors.surface,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? bg : AppColors.cardBorder,
            width: 1.w,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.background : AppColors.textPrimary,
            fontSize: 11.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
