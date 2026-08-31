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
import '../modals/transaction_details_modal.dart';
import '../widgets/bouncy_pressable.dart';
import '../widgets/custom_month_picker_modal.dart';
import '../widgets/transaction_tile.dart';

class TransactionHistoryScreen extends HookConsumerWidget {
  const TransactionHistoryScreen({super.key});

  static Future<void> navigate(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const TransactionHistoryScreen()),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txState = ref.watch(transactionControllerProvider);
    final categories = ref.watch(categoryControllerProvider);
    final currencySymbol = ref.watch(currencySymbolProvider);

    final selectedMonth = useState<DateTime?>(txState.selectedMonth);
    final selectedCategoryId = useState<String?>('ALL');
    final selectedType = useState<TransactionType?>(null);
    final searchQuery = useState<String>('');

    final allTxs = txState.allTransactions;

    // Filter logic
    final filteredTxs = allTxs.where((tx) {
      // Month filter
      if (selectedMonth.value != null) {
        if (tx.date.month != selectedMonth.value!.month ||
            tx.date.year != selectedMonth.value!.year) {
          return false;
        }
      }
      // Category filter
      if (selectedCategoryId.value != null &&
          selectedCategoryId.value != 'ALL') {
        if (tx.categoryId != selectedCategoryId.value) return false;
      }
      // Type filter
      if (selectedType.value != null) {
        if (tx.type != selectedType.value) return false;
      }
      // Search query
      if (searchQuery.value.isNotEmpty) {
        final query = searchQuery.value.toLowerCase();
        final cat = categories.firstWhere(
          (c) => c.id == tx.categoryId,
          orElse: () => categories.first,
        );
        final note = tx.note?.toLowerCase() ?? '';
        if (!cat.name.toLowerCase().contains(query) && !note.contains(query)) {
          return false;
        }
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded,
              color: AppColors.textPrimary, size: 22.sp),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'All Transactions',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          // Month Selector Filter Button
          BouncyPressable(
            onTap: () {
              CustomMonthPickerModal.show(
                context,
                initialDate: selectedMonth.value ?? DateTime.now(),
                onMonthSelected: (picked) {
                  selectedMonth.value = picked;
                },
              );
            },
            child: Container(
              margin: EdgeInsets.only(right: 16.w),
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: AppColors.cardBorder, width: 1.w),
              ),
              child: Row(
                children: [
                  Text(
                    selectedMonth.value != null
                        ? DateFormat('MMM yyyy').format(selectedMonth.value!)
                        : 'All Time',
                    style: TextStyle(
                      color: AppColors.accentGreen,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Icon(Icons.calendar_today_rounded,
                      color: AppColors.accentGreen, size: 12.sp),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Bar & Filter Bar
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
              child: Column(
                children: [
                  // Search Input
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 14.w),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14.r),
                      border:
                          Border.all(color: AppColors.cardBorder, width: 1.w),
                    ),
                    child: TextField(
                      onChanged: (val) => searchQuery.value = val,
                      style: TextStyle(
                          color: AppColors.textPrimary, fontSize: 13.sp),
                      decoration: InputDecoration(
                        hintText: 'Search by category or note...',
                        hintStyle: TextStyle(
                            color: AppColors.textMuted, fontSize: 12.sp),
                        icon: Icon(Icons.search_rounded,
                            color: AppColors.textMuted, size: 18.sp),
                        border: InputBorder.none,
                      ),
                    ),
                  ),

                  SizedBox(height: 10.h),

                  // Category Filter Chips Carousel
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChip(
                          label: 'All Categories',
                          isSelected: selectedCategoryId.value == 'ALL',
                          onTap: () => selectedCategoryId.value = 'ALL',
                        ),
                        ...categories.map((c) {
                          return _FilterChip(
                            label: c.name,
                            isSelected: selectedCategoryId.value == c.id,
                            onTap: () => selectedCategoryId.value = c.id,
                          );
                        }),
                      ],
                    ),
                  ),

                  SizedBox(height: 8.h),

                  // Type Filter Chips Row
                  Row(
                    children: [
                      _TypeChip(
                        label: 'All Types',
                        isSelected: selectedType.value == null,
                        onTap: () => selectedType.value = null,
                      ),
                      SizedBox(width: 6.w),
                      _TypeChip(
                        label: 'Expenses',
                        isSelected:
                            selectedType.value == TransactionType.expense,
                        color: AppColors.expenseRed,
                        onTap: () =>
                            selectedType.value = TransactionType.expense,
                      ),
                      SizedBox(width: 6.w),
                      _TypeChip(
                        label: 'Income',
                        isSelected:
                            selectedType.value == TransactionType.income,
                        color: AppColors.incomeGreen,
                        onTap: () =>
                            selectedType.value = TransactionType.income,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: 8.h),

            // Transactions List
            Expanded(
              child: filteredTxs.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off_rounded,
                              color: AppColors.textMuted, size: 48.sp),
                          SizedBox(height: 12.h),
                          Text(
                            'No transactions match filters',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      itemCount: filteredTxs.length,
                      itemBuilder: (context, idx) {
                        final tx = filteredTxs[idx];
                        return TransactionTile(
                          transaction: tx,
                          onTap: () =>
                              TransactionDetailsModal.show(context, tx),
                        )
                            .animate()
                            .fadeIn(duration: 250.ms)
                            .slideY(begin: 0.05, end: 0, duration: 250.ms);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(right: 6.w),
      child: BouncyPressable(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.accentGreen.withOpacity(0.18)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(
              color: isSelected ? AppColors.accentGreen : AppColors.cardBorder,
              width: 1.w,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? AppColors.accentGreen
                  : AppColors.textSecondary,
              fontSize: 11.sp,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color? color;
  final VoidCallback onTap;

  const _TypeChip({
    required this.label,
    required this.isSelected,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppColors.accentGreen;
    return BouncyPressable(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withOpacity(0.18) : AppColors.surface,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: isSelected ? activeColor : AppColors.cardBorder,
            width: 1.w,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? activeColor : AppColors.textMuted,
            fontSize: 10.sp,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
