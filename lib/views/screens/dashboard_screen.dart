import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../controllers/bank_balance_controller.dart';
import '../../controllers/category_controller.dart';
import '../../controllers/currency_controller.dart';
import '../../controllers/net_balance_controller.dart';
import '../../controllers/notification_preferences_controller.dart';
import '../../controllers/profile_controller.dart';
import '../../controllers/summary_controller.dart';
import '../../controllers/transaction_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/user_profile_model.dart';
import '../modals/draft_review_modal.dart';
import '../modals/transaction_details_modal.dart';
import '../screens/net_balance_screen.dart';
import '../widgets/animated_summary_card.dart';
import '../widgets/bouncy_pressable.dart';
import '../widgets/custom_month_picker_modal.dart';
import '../widgets/custom_pull_to_refresh.dart';
import '../widgets/transaction_tile.dart';
import 'category_transactions_screen.dart';
import 'draft_transactions_screen.dart';
import 'transaction_history_screen.dart';

class DashboardScreen extends HookConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileControllerProvider);
    final txState = ref.watch(transactionControllerProvider);
    final selectedMonth = txState.selectedMonth;

    useEffect(() {
      Future.microtask(() async {
        final prefs = ref.read(notificationPreferencesProvider);
        if (!prefs.isAutoSmsEnabled) return;

        final status = await Permission.sms.status;
        if (status.isGranted) {
          ref.read(transactionControllerProvider.notifier).scanSmsDrafts(
                categories: ref.read(categoryControllerProvider),
                currencySymbol: ref.read(currencySymbolProvider),
              );
        }
      });
      return null;
    }, const []);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomPullToRefresh(
          onRefresh: () async {
            await ref
                .read(transactionControllerProvider.notifier)
                .refreshTransactions();
          },
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header
                Row(
                  children: [
                    BouncyPressable(
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 44.r,
                            height: 44.r,
                            padding: EdgeInsets.all(3.r),
                            decoration: BoxDecoration(
                              color: AppColors.accentGreen.withOpacity(0.14),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.accentGreen.withOpacity(0.5),
                                width: 1.5.w,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.accentGreen.withOpacity(0.2),
                                  blurRadius: 10.r,
                                ),
                              ],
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
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 12.r,
                              height: 12.r,
                              decoration: BoxDecoration(
                                color: AppColors.incomeGreen,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.background,
                                  width: 2.w,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Builder(builder: (context) {
                          final hr = DateTime.now().hour;
                          final greet = hr < 12
                              ? 'Good morning,'
                              : hr < 17
                                  ? 'Good afternoon,'
                                  : 'Good evening,';
                          return Text(
                            greet,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          );
                        }),
                        Text(
                          profile.username,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 17.sp,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.3,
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
                  onTapReview: () => DraftTransactionsScreen.navigate(context),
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
                SizedBox(height: 12.h),

                // Lifetime Net Balance Card
                const _LifetimeNetCard()
                    .animate()
                    .fadeIn(duration: 420.ms, delay: 60.ms)
                    .slideY(begin: 0.08, end: 0, duration: 420.ms, curve: Curves.easeOutCubic),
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

                // Today's Activity Header with "See All" button
                Builder(
                  builder: (context) {
                    final todayTxs = txState.todayConfirmedTransactions;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text(
                                  "TODAY'S ACTIVITY",
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                if (todayTxs.isNotEmpty) ...[
                                  SizedBox(width: 8.w),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 7.w, vertical: 2.h),
                                    decoration: BoxDecoration(
                                      color: AppColors.accentGreen.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(8.r),
                                    ),
                                    child: Text(
                                      '${todayTxs.length}',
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

                        // Today's Transactions List
                        if (todayTxs.isEmpty)
                          Container(
                            width: double.infinity,
                            margin: EdgeInsets.symmetric(vertical: 8.h),
                            padding: EdgeInsets.symmetric(vertical: 32.h),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(18.r),
                              border: Border.all(color: AppColors.cardBorder, width: 1.w),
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
                                  'No transactions logged today',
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
                            itemCount: todayTxs.length,
                            itemBuilder: (context, index) {
                              final tx = todayTxs[index];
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
                      ],
                    );
                  },
                ),
                SizedBox(height: 110.h + MediaQuery.of(context).padding.bottom),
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
            padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 20.w),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: AppColors.cardBorder, width: 1.w),
            ),
            child: Text(
              'No category spending recorded this month',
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
        final topCategories = sortedTotals.take(5).toList();

        return SizedBox(
          height: 122.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: topCategories.length,
            itemBuilder: (context, idx) {
              final item = topCategories[idx];
              final category = categories.firstWhere(
                (c) => c.id == item.categoryId,
                orElse: () => categories.first,
              );
              final catColor = Color(category.colorHex);
              final percent = ((item.amount / totalExpense) * 100).clamp(0.0, 100.0);

              return Padding(
                padding: EdgeInsets.only(right: 12.w),
                child: BouncyPressable(
                  onTap: () => CategoryTransactionsScreen.navigate(context, category),
                  child: Container(
                    width: 148.w,
                    padding: EdgeInsets.all(12.r),
                    decoration: BoxDecoration(
                      color: const Color(0xFF141E2F).withOpacity(0.96),
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(
                        color: catColor.withOpacity(0.35),
                        width: 1.w,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: catColor.withOpacity(0.08),
                          blurRadius: 12.r,
                          offset: Offset(0, 4.h),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 32.r,
                              height: 32.r,
                              decoration: BoxDecoration(
                                color: catColor.withOpacity(0.18),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _getIcon(category.iconName),
                                color: catColor,
                                size: 16.sp,
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                              decoration: BoxDecoration(
                                color: catColor.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                              child: Text(
                                '${percent.toStringAsFixed(0)}%',
                                style: TextStyle(
                                  color: catColor,
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          category.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '$currencySymbol${item.amount.toStringAsFixed(0)}',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.4,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(3.r),
                          child: LinearProgressIndicator(
                            value: (percent / 100).clamp(0.0, 1.0),
                            backgroundColor: AppColors.cardBorder,
                            color: catColor,
                            minHeight: 4.h,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
      loading: () => Container(
        height: 122.h,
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

// ── Lifetime Net Balance Card ─────────────────────────────────────

class _LifetimeNetCard extends ConsumerWidget {
  const _LifetimeNetCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final netAsync = ref.watch(netBalanceProvider);
    final currencySymbol = ref.watch(currencySymbolProvider);
    final syncState = ref.watch(bankBalanceSyncProvider);

    return netAsync.when(
      loading: () => Container(
        height: 72.h,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18.r),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (result) {
        final net = result.netBalance;
        final isPositive = net >= 0;
        final netColor = isPositive ? AppColors.incomeGreen : AppColors.expenseRed;
        final formatter = NumberFormat.currency(symbol: currencySymbol, decimalDigits: 0);

        return BouncyPressable(
          onTap: () => NetBalanceScreen.navigate(context),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(
                color: syncState.hasDiscrepancy
                    ? AppColors.expenseRed.withValues(alpha: 0.5)
                    : AppColors.cardBorder,
                width: 1.w,
              ),
            ),
            child: Row(
              children: [
                // Left — icon
                Container(
                  width: 38.r,
                  height: 38.r,
                  decoration: BoxDecoration(
                    color: netColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isPositive ? Icons.savings_rounded : Icons.trending_down_rounded,
                    color: netColor,
                    size: 18.sp,
                  ),
                ),
                SizedBox(width: 12.w),
                // Labels
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'LIFETIME NET BALANCE',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                        if (syncState.hasDiscrepancy) ...[
                          SizedBox(width: 6.w),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.5.h),
                            decoration: BoxDecoration(
                              color: AppColors.expenseRed.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            child: Text(
                              'BANK DIFF',
                              style: TextStyle(
                                color: AppColors.expenseRed,
                                fontSize: 7.5.sp,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      syncState.hasDiscrepancy
                          ? 'Tap to reconcile with SMS bank balance'
                          : 'All-time income minus expenses',
                      style: TextStyle(
                        color: syncState.hasDiscrepancy
                            ? AppColors.expenseRed
                            : AppColors.textSecondary,
                        fontSize: 10.sp,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                // Animated amount
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: net),
                  duration: const Duration(milliseconds: 1100),
                  curve: Curves.easeOutCubic,
                  builder: (context, val, _) => Text(
                    '${isPositive ? '+' : ''}${formatter.format(val)}',
                    style: TextStyle(
                      color: netColor,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                      shadows: [
                        Shadow(
                          color: netColor.withValues(alpha: 0.3),
                          blurRadius: 8.r,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 6.w),
                Icon(Icons.chevron_right_rounded,
                    color: AppColors.textMuted, size: 18.sp),
              ],
            ),
          ),
        );
      },
    );
  }
}
