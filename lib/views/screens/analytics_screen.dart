import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

import '../../controllers/category_controller.dart';
import '../../controllers/currency_controller.dart';
import '../../controllers/summary_controller.dart';
import '../../controllers/transaction_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/category_model.dart';
import '../../data/models/enums.dart';
import '../widgets/bouncy_pressable.dart';
import '../widgets/custom_month_picker_modal.dart';

class AnalyticsScreen extends HookConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txState = ref.watch(transactionControllerProvider);
    final summary = ref.watch(summaryControllerProvider);
    final categories = ref.watch(categoryControllerProvider);
    final selectedMonth = txState.selectedMonth;

    final confirmedTxs = txState.confirmedTransactions;
    final totalExpense = summary.totalExpenses;
    final totalIncome = summary.totalIncome;

    // Daily average spend
    final daysInMonth = DateTime(selectedMonth.year, selectedMonth.month + 1, 0).day;
    final dailyAvg = daysInMonth > 0 ? totalExpense / daysInMonth : 0.0;

    // Peak spend day calculation
    final Map<int, double> dailySpends = {};
    for (final tx in confirmedTxs) {
      if (tx.type == TransactionType.expense) {
        dailySpends[tx.date.day] = (dailySpends[tx.date.day] ?? 0) + tx.amount;
      }
    }
    int peakDay = 1;
    double peakSpend = 0;
    dailySpends.forEach((day, amount) {
      if (amount > peakSpend) {
        peakSpend = amount;
        peakDay = day;
      }
    });

    final currencySymbol = ref.watch(currencySymbolProvider);
    final currencyFormatter = NumberFormat.currency(symbol: currencySymbol, decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Analytics & Insights',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 22.sp,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'Cashflow breakdown and trends',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                  // Month Picker Chip
                  BouncyPressable(
                    onTap: () {
                      CustomMonthPickerModal.show(
                        context,
                        initialDate: selectedMonth,
                        onMonthSelected: (date) {
                          ref
                              .read(transactionControllerProvider.notifier)
                              .loadMonthTransactions(date);
                        },
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: AppColors.cardBorder, width: 1.w),
                      ),
                      child: Row(
                        children: [
                          Text(
                            DateFormat('MMM yyyy').format(selectedMonth),
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Icon(Icons.calendar_month_rounded,
                              color: AppColors.accentGreen, size: 16.sp),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 20.h),

              // Cashflow Income vs Expense Bar Chart Card
              Container(
                padding: EdgeInsets.all(18.r),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: AppColors.cardBorder, width: 1.w),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'CASHFLOW COMPARISON',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                          ),
                        ),
                        Row(
                          children: [
                            _LegendDot(color: AppColors.incomeGreen, label: 'Income'),
                            SizedBox(width: 12.w),
                            _LegendDot(color: AppColors.expenseRed, label: 'Expense'),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),
                    // Build daily spots for cumulative line chart
                    Builder(builder: (context) {
                      final daysInMonth = DateTime(selectedMonth.year, selectedMonth.month + 1, 0).day;
                      final List<FlSpot> incomeSpots = [];
                      final List<FlSpot> expenseSpots = [];

                      double accumIncome = 0.0;
                      double accumExpense = 0.0;

                      for (int day = 1; day <= daysInMonth; day++) {
                        for (final tx in confirmedTxs) {
                          if (tx.date.day == day) {
                            if (tx.type == TransactionType.income) accumIncome += tx.amount;
                            if (tx.type == TransactionType.expense) accumExpense += tx.amount;
                          }
                        }
                        incomeSpots.add(FlSpot(day.toDouble(), accumIncome));
                        expenseSpots.add(FlSpot(day.toDouble(), accumExpense));
                      }

                      final maxY = (accumIncome > accumExpense ? accumIncome : accumExpense);
                      final chartMaxY = maxY > 0 ? maxY * 1.2 : 500.0;

                      return SizedBox(
                        height: 180.h,
                        child: LineChart(
                          LineChartData(
                            minX: 1,
                            maxX: daysInMonth.toDouble(),
                            minY: 0,
                            maxY: chartMaxY,
                            gridData: FlGridData(
                              show: true,
                              drawVerticalLine: false,
                              horizontalInterval: chartMaxY / 4,
                              getDrawingHorizontalLine: (value) => FlLine(
                                color: AppColors.cardBorder.withOpacity(0.5),
                                strokeWidth: 1.w,
                              ),
                            ),
                            titlesData: FlTitlesData(
                              show: true,
                              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 22.h,
                                  interval: (daysInMonth / 4).ceilToDouble(),
                                  getTitlesWidget: (val, meta) {
                                    // Skip first and last to prevent edge overlap
                                    if (val == meta.min || val == meta.max) {
                                      return const SizedBox.shrink();
                                    }
                                    return Text(
                                      'D${val.toInt()}',
                                      style: TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: 10.sp,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            borderData: FlBorderData(show: false),
                            lineTouchData: LineTouchData(
                              enabled: true,
                              touchTooltipData: LineTouchTooltipData(
                                getTooltipColor: (_) => const Color(0xFF141E2F).withOpacity(0.96),
                                getTooltipItems: (touchedSpots) {
                                  return touchedSpots.map((spot) {
                                    final isInc = spot.barIndex == 0;
                                    return LineTooltipItem(
                                      '${isInc ? "Income" : "Expense"}: $currencySymbol${spot.y.toStringAsFixed(0)}',
                                      TextStyle(
                                        color: isInc ? AppColors.incomeGreen : AppColors.expenseRed,
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    );
                                  }).toList();
                                },
                              ),
                            ),
                            lineBarsData: [
                              LineChartBarData(
                                spots: incomeSpots,
                                isCurved: true,
                                color: AppColors.incomeGreen,
                                barWidth: 3.w,
                                isStrokeCapRound: true,
                                dotData: const FlDotData(show: false),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: AppColors.incomeGreen.withOpacity(0.12),
                                ),
                              ),
                              LineChartBarData(
                                spots: expenseSpots,
                                isCurved: true,
                                color: AppColors.expenseRed,
                                barWidth: 3.w,
                                isStrokeCapRound: true,
                                dotData: const FlDotData(show: false),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: AppColors.expenseRed.withOpacity(0.12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(duration: 350.ms)
                  .slideY(begin: 0.08, end: 0, duration: 350.ms, curve: Curves.easeOutCubic),

              SizedBox(height: 16.h),

              // Key Stats Row
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      title: 'DAILY AVG SPEND',
                      value: currencyFormatter.format(dailyAvg),
                      subtitle: 'per day this month',
                      icon: Icons.speed_rounded,
                      iconColor: AppColors.accentGreen,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: _StatCard(
                      title: 'PEAK SPEND DAY',
                      value: peakSpend > 0 ? 'Day $peakDay' : 'N/A',
                      subtitle: peakSpend > 0 ? '$currencySymbol${peakSpend.toStringAsFixed(0)} spent' : 'Zero spend',
                      icon: Icons.show_chart_rounded,
                      iconColor: AppColors.warningYellow,
                    ),
                  ),
                ],
              )
                  .animate()
                  .fadeIn(duration: 380.ms, delay: 100.ms)
                  .slideY(begin: 0.08, end: 0, duration: 380.ms, curve: Curves.easeOutCubic),

              SizedBox(height: 16.h),

              // ── Expense Pie Chart ─────────────────────────────────────────
              if (summary.categoryTotals.isNotEmpty)
                _CategoryPieChart(
                  categoryTotals: summary.categoryTotals,
                  categories: categories,
                  totalExpense: totalExpense,
                  currencySymbol: currencySymbol,
                )
                    .animate()
                    .fadeIn(duration: 400.ms, delay: 120.ms)
                    .scale(begin: const Offset(0.94, 0.94), end: const Offset(1, 1), duration: 400.ms, curve: Curves.easeOutCubic),

              SizedBox(height: 24.h),

              // Category Deep-Dive Section
              Text(
                'CATEGORY BREAKDOWN',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
              SizedBox(height: 12.h),

              if (summary.categoryTotals.isEmpty)
                Container(
                  padding: EdgeInsets.symmetric(vertical: 32.h),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18.r),
                    border: Border.all(color: AppColors.cardBorder, width: 1.w),
                  ),
                  child: Text(
                    'No expenses recorded for this month',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13.sp,
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: summary.categoryTotals.length,
                  itemBuilder: (context, index) {
                    final item = summary.categoryTotals[index];
                    final cat = categories.firstWhere(
                      (c) => c.id == item.categoryId,
                      orElse: () => categories.first,
                    );
                    final percent = totalExpense > 0 ? (item.amount / totalExpense) * 100 : 0.0;
                    final catColor = Color(cat.colorHex);

                    return Container(
                      margin: EdgeInsets.only(bottom: 10.h),
                      padding: EdgeInsets.all(14.r),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: AppColors.cardBorder, width: 1.w),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 36.r,
                                height: 36.r,
                                decoration: BoxDecoration(
                                  color: catColor.withOpacity(0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.category_rounded,
                                  color: catColor,
                                  size: 18.sp,
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Text(
                                  cat.name,
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '$currencySymbol${item.amount.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '${percent.toStringAsFixed(1)}%',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 11.sp,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 8.h),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4.r),
                            child: LinearProgressIndicator(
                              value: (percent / 100).clamp(0.0, 1.0),
                              backgroundColor: AppColors.cardBorder,
                              color: catColor,
                              minHeight: 5.h,
                            ),
                          ),
                        ],
                      ),
                    )
                        .animate()
                        .fadeIn(duration: 320.ms, delay: (150 + index * 40).ms)
                        .slideY(begin: 0.08, end: 0, duration: 320.ms, curve: Curves.easeOutCubic);
                  },
                ),

              SizedBox(height: 110.h + MediaQuery.of(context).padding.bottom),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8.r,
          height: 8.r,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 4.w),
        Text(
          label,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 11.sp),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color iconColor;

  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.cardBorder, width: 1.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              Icon(icon, color: iconColor, size: 16.sp),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            value,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18.sp,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            subtitle,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10.sp,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Animated Donut Pie Chart ─────────────────────────────────────────────────

class _CategoryPieChart extends HookWidget {
  final List<CategoryTotalItem> categoryTotals;
  final List<CategoryModel> categories;
  final double totalExpense;
  final String currencySymbol;

  const _CategoryPieChart({
    required this.categoryTotals,
    required this.categories,
    required this.totalExpense,
    required this.currencySymbol,
  });

  @override
  Widget build(BuildContext context) {
    final touchedIndex = useState<int>(-1);

    final sections = <PieChartSectionData>[];
    for (int i = 0; i < categoryTotals.length; i++) {
      final item = categoryTotals[i];
      final cat = categories.firstWhere(
        (c) => c.id == item.categoryId,
        orElse: () => categories.first,
      );
      final catColor = Color(cat.colorHex);
      final percent = totalExpense > 0 ? (item.amount / totalExpense) * 100 : 0.0;
      final isTouched = touchedIndex.value == i;

      sections.add(
        PieChartSectionData(
          value: item.amount,
          color: catColor,
          radius: isTouched ? 66.r : 54.r,
          title: percent >= 5 ? '${percent.toStringAsFixed(0)}%' : '',
          titleStyle: TextStyle(
            fontSize: isTouched ? 13.sp : 11.sp,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            shadows: const [Shadow(color: Colors.black26, blurRadius: 4)],
          ),
          borderSide: isTouched
              ? BorderSide(color: catColor.withValues(alpha: 0.6), width: 2.w)
              : const BorderSide(color: Colors.transparent),
        ),
      );
    }

    // Center label
    final touched = touchedIndex.value >= 0 && touchedIndex.value < categoryTotals.length;
    final centerCat = touched
        ? categories.firstWhere(
            (c) => c.id == categoryTotals[touchedIndex.value].categoryId,
            orElse: () => categories.first,
          )
        : null;
    final centerLabel = touched ? centerCat!.name : 'Expenses';
    final centerAmount = touched
        ? '$currencySymbol${categoryTotals[touchedIndex.value].amount.toStringAsFixed(0)}'
        : '$currencySymbol${totalExpense.toStringAsFixed(0)}';

    return Container(
      padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 16.h),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.cardBorder, width: 1.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'EXPENSE DISTRIBUTION',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'Tap a slice to inspect',
            style: TextStyle(color: AppColors.textMuted, fontSize: 11.sp),
          ),
          SizedBox(height: 16.h),

          SizedBox(
            height: 240.h,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                    PieChartData(
                      sections: sections,
                      centerSpaceRadius: 62.r,
                      sectionsSpace: 2.5,
                      startDegreeOffset: -90,
                      pieTouchData: PieTouchData(
                        touchCallback: (event, response) {
                          if (!event.isInterestedForInteractions ||
                              response == null ||
                              response.touchedSection == null) {
                            touchedIndex.value = -1;
                            return;
                          }
                          touchedIndex.value =
                              response.touchedSection!.touchedSectionIndex;
                        },
                      ),
                    ),
                    swapAnimationDuration: const Duration(milliseconds: 280),
                    swapAnimationCurve: Curves.easeOutCubic,
                  ),
                  // Center hole label
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Column(
                      key: ValueKey('$centerLabel$centerAmount'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          centerAmount,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        SizedBox(
                          width: 90.w,
                          child: Text(
                            centerLabel,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
            ),
          ),

          SizedBox(height: 14.h),

          // Scrollable legend
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(categoryTotals.length, (i) {
                final item = categoryTotals[i];
                final cat = categories.firstWhere(
                  (c) => c.id == item.categoryId,
                  orElse: () => categories.first,
                );
                final catColor = Color(cat.colorHex);
                final isActive = touchedIndex.value == i;

                return GestureDetector(
                  onTap: () =>
                      touchedIndex.value = isActive ? -1 : i,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: EdgeInsets.only(right: 8.w),
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                    decoration: BoxDecoration(
                      color: isActive
                          ? catColor.withValues(alpha: 0.18)
                          : AppColors.background,
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(
                        color: isActive ? catColor : AppColors.cardBorder,
                        width: 1.w,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8.r,
                          height: 8.r,
                          decoration: BoxDecoration(
                            color: catColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 5.w),
                        Text(
                          cat.name,
                          style: TextStyle(
                            color: isActive
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                            fontSize: 11.sp,
                            fontWeight: isActive
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

