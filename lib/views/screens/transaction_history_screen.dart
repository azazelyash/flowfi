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
import '../modals/transaction_details_modal.dart';
import '../modals/transaction_filter_modal.dart';
import '../widgets/bouncy_pressable.dart';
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

    final searchQuery = useState<String>('');
    final filterState = useState<TransactionFilterState>(
      TransactionFilterState(selectedMonth: txState.selectedMonth),
    );

    final allTxs = txState.allTransactions;

    // Filter Logic
    final filteredTxs = allTxs.where((tx) {
      final filter = filterState.value;

      // 1. Timeframe Filter
      if (filter.timeframeMode == TimeframeMode.day &&
          filter.selectedDay != null) {
        if (tx.date.year != filter.selectedDay!.year ||
            tx.date.month != filter.selectedDay!.month ||
            tx.date.day != filter.selectedDay!.day) {
          return false;
        }
      } else if (filter.timeframeMode == TimeframeMode.month &&
          filter.selectedMonth != null) {
        if (tx.date.month != filter.selectedMonth!.month ||
            tx.date.year != filter.selectedMonth!.year) {
          return false;
        }
      }

      // 2. Category Filter
      if (filter.categoryId != 'ALL') {
        if (tx.categoryId != filter.categoryId) return false;
      }

      // 3. Type Filter
      if (filter.type != null) {
        if (tx.type != filter.type) return false;
      }

      // 4. Search Query Filter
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

    final activeFilterCount = filterState.value.activeFilterCount;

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
          'All Transactions (${filteredTxs.length})',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top Search & Filter Bar
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 6.h),
              child: Row(
                children: [
                  // Search Field
                  Expanded(
                    child: Container(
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
                          hintText: 'Search transactions...',
                          hintStyle: TextStyle(
                              color: AppColors.textMuted, fontSize: 12.sp),
                          icon: Icon(Icons.search_rounded,
                              color: AppColors.textMuted, size: 18.sp),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding:
                              EdgeInsets.symmetric(vertical: 12.h),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(width: 10.w),

                  // Filter Trigger Button (with Active Badge)
                  BouncyPressable(
                    onTap: () {
                      TransactionFilterModal.show(
                        context,
                        initialState: filterState.value,
                        onApply: (newState) => filterState.value = newState,
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 14.w, vertical: 11.h),
                      decoration: BoxDecoration(
                        color: activeFilterCount > 0
                            ? AppColors.accentGreen.withOpacity(0.16)
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(
                          color: activeFilterCount > 0
                              ? AppColors.accentGreen
                              : AppColors.cardBorder,
                          width: 1.w,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.tune_rounded,
                            color: activeFilterCount > 0
                                ? AppColors.accentGreen
                                : AppColors.textPrimary,
                            size: 18.sp,
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            activeFilterCount > 0
                                ? 'Filter ($activeFilterCount)'
                                : 'Filter',
                            style: TextStyle(
                              color: activeFilterCount > 0
                                  ? AppColors.accentGreen
                                  : AppColors.textPrimary,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Filter Summary Bar (if filters are active)
            if (activeFilterCount > 0)
              Padding(
                padding:
                    EdgeInsets.symmetric(horizontal: 20.w, vertical: 6.h),
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12.r),
                    border:
                        Border.all(color: AppColors.cardBorder, width: 1.w),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.filter_alt_rounded,
                          color: AppColors.accentGreen, size: 14.sp),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: Text(
                          _getFilterSummaryText(
                              filterState.value, categories),
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      BouncyPressable(
                        onTap: () {
                          filterState.value = const TransactionFilterState(
                              timeframeMode: TimeframeMode.allTime);
                        },
                        child: Icon(Icons.close_rounded,
                            color: AppColors.textMuted, size: 16.sp),
                      ),
                    ],
                  ),
                ),
              ),

            SizedBox(height: 6.h),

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
                            'No transactions match your filters',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          if (activeFilterCount > 0)
                            BouncyPressable(
                              onTap: () {
                                filterState.value =
                                    const TransactionFilterState(
                                        timeframeMode: TimeframeMode.allTime);
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 14.w, vertical: 8.h),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(10.r),
                                  border: Border.all(
                                      color: AppColors.cardBorder, width: 1.w),
                                ),
                                child: Text(
                                  'Clear All Filters',
                                  style: TextStyle(
                                    color: AppColors.accentGreen,
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.only(
                        left: 20.w,
                        right: 20.w,
                        bottom: 24.h + MediaQuery.of(context).padding.bottom,
                      ),
                      itemCount: filteredTxs.length,
                      itemBuilder: (context, index) {
                        final tx = filteredTxs[index];
                        return TransactionTile(
                          transaction: tx,
                          onTap: () =>
                              TransactionDetailsModal.show(context, tx),
                        )
                            .animate()
                            .fadeIn(
                                duration: 320.ms, delay: (40 + index * 20).ms)
                            .slideY(
                                begin: 0.05,
                                end: 0,
                                duration: 320.ms,
                                curve: Curves.easeOutCubic);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _getFilterSummaryText(
    TransactionFilterState filter,
    List<dynamic> categories,
  ) {
    final parts = <String>[];

    if (filter.timeframeMode == TimeframeMode.month &&
        filter.selectedMonth != null) {
      parts.add(DateFormat('MMM yyyy').format(filter.selectedMonth!));
    } else if (filter.timeframeMode == TimeframeMode.day &&
        filter.selectedDay != null) {
      parts.add(DateFormat('d MMM yyyy').format(filter.selectedDay!));
    } else if (filter.timeframeMode == TimeframeMode.allTime) {
      parts.add('All Time');
    }

    if (filter.categoryId != 'ALL') {
      final cat = categories.firstWhere(
        (c) => c.id == filter.categoryId,
        orElse: () => null,
      );
      if (cat != null) parts.add(cat.name);
    }

    if (filter.type != null) {
      parts.add(filter.type!.name.toUpperCase());
    }

    return parts.join(' • ');
  }
}
