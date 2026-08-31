import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

import '../../controllers/category_controller.dart';
import '../../controllers/currency_controller.dart';
import '../../controllers/profile_controller.dart';
import '../../controllers/summary_controller.dart';
import '../../controllers/transaction_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/enums.dart';
import '../../data/models/user_profile_model.dart';
import '../modals/draft_review_modal.dart';
import '../modals/transaction_details_modal.dart';
import '../widgets/animated_summary_card.dart';
import '../widgets/bouncy_pressable.dart';
import '../widgets/custom_month_picker_modal.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_history_screen.dart';

class DashboardScreen extends HookConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txState = ref.watch(transactionControllerProvider);
    final profile = ref.watch(profileControllerProvider);
    final selectedMonth = txState.selectedMonth;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await ref
                .read(transactionControllerProvider.notifier)
                .refreshTransactions();
          },
          backgroundColor: AppColors.surface,
          color: AppColors.incomeGreen,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header
                Row(
                  children: [
                    BouncyPressable(
                      child: Container(
                        width: 42.r,
                        height: 42.r,
                        padding: EdgeInsets.all(3.r),
                        decoration: BoxDecoration(
                          color: AppColors.accentGreen.withOpacity(0.14),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.accentGreen.withOpacity(0.4),
                            width: 1.w,
                          ),
                        ),
                        child: SvgPicture.asset(
                          profile.avatarAsset,
                          fit: BoxFit.contain,
                          placeholderBuilder: (_) => Icon(
                            Icons.person_rounded,
                            color: AppColors.accentGreen,
                            size: 22.sp,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back,',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12.sp,
                          ),
                        ),
                        Text(
                          profile.username,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    // Custom Month Picker Selector
                    BouncyPressable(
                      onTap: () {
                        CustomMonthPickerModal.show(
                          context,
                          initialDate: selectedMonth,
                          onMonthSelected: (picked) {
                            ref
                                .read(transactionControllerProvider.notifier)
                                .changeMonth(picked);
                          },
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 12.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                              color: AppColors.cardBorder, width: 1.w),
                        ),
                        child: Row(
                          children: [
                            Text(
                              DateFormat('MMM yyyy').format(selectedMonth),
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(width: 6.w),
                            Icon(Icons.calendar_today_rounded,
                                color: AppColors.accentGreen, size: 14.sp),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),

                // Pending Drafts Banner
                DraftPendingBanner(
                  onTapReview: () => DraftReviewModal.show(context),
                ),

                // Animated Summary Card
                const AnimatedSummaryCard()
                    .animate()
                    .fadeIn(duration: 400.ms)
                    .slideY(
                        begin: 0.1,
                        end: 0,
                        duration: 400.ms,
                        curve: Curves.easeOutCubic),
                SizedBox(height: 20.h),

                // Category Breakdown Section
                Text(
                  'TOP SPENDING CATEGORIES',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                  ),
                ),
                SizedBox(height: 10.h),
                const _DashboardCategoryBreakdown()
                    .animate()
                    .fadeIn(duration: 450.ms, delay: 100.ms)
                    .slideY(
                        begin: 0.1,
                        end: 0,
                        duration: 450.ms,
                        curve: Curves.easeOutCubic),
                SizedBox(height: 24.h),

                // Recent Activity Header with "See All" button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          'RECENT ACTIVITY',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                        ),
                        if (txState.confirmedTransactions.isNotEmpty) ...[
                          SizedBox(width: 8.w),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 7.w, vertical: 2.h),
                            decoration: BoxDecoration(
                              color: AppColors.accentGreen.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Text(
                              '${txState.confirmedTransactions.length}',
                              style: TextStyle(
                                color: AppColors.accentGreen,
                                fontSize: 10.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    BouncyPressable(
                      onTap: () => TransactionHistoryScreen.navigate(context),
                      child: Text(
                        'See All',
                        style: TextStyle(
                          color: AppColors.accentGreen,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),

                // Transactions List
                if (txState.confirmedTransactions.isEmpty)
                  Container(
                    width: double.infinity,
                    margin: EdgeInsets.symmetric(vertical: 8.h),
                    padding: EdgeInsets.symmetric(vertical: 32.h),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18.r),
                      border:
                          Border.all(color: AppColors.cardBorder, width: 1.w),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.receipt_long_rounded,
                          color: AppColors.textMuted,
                          size: 36.sp,
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          'No transactions this month',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Tap + to log your first one',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12.sp,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: txState.confirmedTransactions.length > 6
                        ? 6
                        : txState.confirmedTransactions.length,
                    itemBuilder: (context, index) {
                      final tx = txState.confirmedTransactions[index];
                      return TransactionTile(
                        transaction: tx,
                        onTap: () => TransactionDetailsModal.show(context, tx),
                      )
                          .animate()
                          .fadeIn(
                              duration: 320.ms, delay: (80 + index * 40).ms)
                          .slideY(
                              begin: 0.08,
                              end: 0,
                              duration: 320.ms,
                              curve: Curves.easeOutCubic);
                    },
                  ),
                SizedBox(height: 90.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardCategoryBreakdown extends HookConsumerWidget {
  const _DashboardCategoryBreakdown();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(monthlySummaryProvider);
    final categories = ref.watch(categoryControllerProvider);
    final currencySymbol = ref.watch(currencySymbolProvider);

    return summaryAsync.when(
      data: (summary) {
        final categoryTotals = summary.categoryTotals;
        if (categoryTotals.isEmpty) {
          return Container(
            width: double.infinity,
            padding: EdgeInsets.all(20.r),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: AppColors.cardBorder, width: 1.w),
            ),
            child: Text(
              'No category spending recorded yet',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 12.sp,
              ),
              textAlign: TextAlign.center,
            ),
          );
        }

        final totalExpense = summary.totalExpenses > 0 ? summary.totalExpenses : 1.0;
        final sortedTotals = List.of(categoryTotals)
          ..sort((a, b) => b.amount.compareTo(a.amount));
        final topCategories = sortedTotals.take(4).toList();

        return Container(
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: AppColors.cardBorder, width: 1.w),
          ),
          child: Column(
            children: topCategories.asMap().entries.map((entry) {
              final idx = entry.key;
              final item = entry.value;
              final category = categories.firstWhere(
                (c) => c.id == item.categoryId,
                orElse: () => categories.first,
              );
              final catColor = Color(category.colorHex);
              final percent = (item.amount / totalExpense).clamp(0.0, 1.0);

              return Padding(
                padding: EdgeInsets.only(bottom: idx == topCategories.length - 1 ? 0 : 14.h),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 32.r,
                          height: 32.r,
                          decoration: BoxDecoration(
                            color: catColor.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _getIcon(category.iconName),
                            color: catColor,
                            size: 16.sp,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Text(
                            category.name,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          '$currencySymbol${item.amount.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4.r),
                      child: LinearProgressIndicator(
                        value: percent,
                        backgroundColor: AppColors.background,
                        color: catColor,
                        minHeight: 5.h,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        );
      },
      loading: () => Container(
        height: 120.h,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20.r),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  IconData _getIcon(String name) {
    switch (name) {
      case 'restaurant':
        return Icons.restaurant_rounded;
      case 'home':
        return Icons.home_rounded;
      case 'directions_car':
        return Icons.directions_car_rounded;
      case 'shopping_bag':
        return Icons.shopping_bag_rounded;
      case 'movie':
        return Icons.movie_rounded;
      case 'account_balance_wallet':
        return Icons.account_balance_wallet_rounded;
      case 'work':
        return Icons.work_rounded;
      case 'trending_up':
        return Icons.trending_up_rounded;
      default:
        return Icons.category_rounded;
    }
  }
}
