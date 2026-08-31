import 'package:hive_flutter/hive_flutter.dart';
import 'package:home_widget/home_widget.dart';
import '../data/datasources/hive_service.dart';
import '../data/models/category_model.dart';
import '../data/models/enums.dart';
import '../data/models/transaction_model.dart';
import 'notification_service.dart';

class HomeWidgetService {
  const HomeWidgetService._();

  static const String _androidWidgetName = 'FlowfiWidgetProvider';
  static const String _androidOledWidgetName = 'FlowfiOledWidgetProvider';

  static Future<void> updateWidgetData({
    required List<TransactionModel> transactions,
    required List<CategoryModel> categories,
    required String currencySymbol,
    required int pendingDraftCount,
  }) async {
    try {
      final now = DateTime.now();
      final todayTxs = transactions.where((tx) =>
          tx.date.year == now.year &&
          tx.date.month == now.month &&
          tx.date.day == now.day &&
          tx.status == TransactionStatus.confirmed &&
          tx.type == TransactionType.expense);

      final double todaySpent =
          todayTxs.fold(0.0, (sum, tx) => sum + tx.amount);

      // Read daily spending cap
      double dailyCap = 0.0;
      if (Hive.isBoxOpen(HiveService.settingsBoxName)) {
        final val = HiveService.settingsBox.get('daily_spending_cap', defaultValue: 0.0);
        if (val is double) {
          dailyCap = val;
        } else if (val is int) {
          dailyCap = val.toDouble();
        }
      }

      final bool isCapExceeded = dailyCap > 0 && todaySpent > dailyCap;

      // Determine top category spent today
      String topCategoryStr = 'Top: None';
      if (todayTxs.isNotEmpty) {
        final Map<String, double> categoryMap = {};
        for (final tx in todayTxs) {
          categoryMap[tx.categoryId] =
              (categoryMap[tx.categoryId] ?? 0.0) + tx.amount;
        }
        String topCatId = categoryMap.keys.first;
        double maxAmount = categoryMap[topCatId]!;
        for (final entry in categoryMap.entries) {
          if (entry.value > maxAmount) {
            maxAmount = entry.value;
            topCatId = entry.key;
          }
        }
        final catName = categories
            .firstWhere(
              (c) => c.id == topCatId,
              orElse: () => const CategoryModel(
                id: '',
                name: 'General',
                iconName: 'category',
                colorHex: 0xFF9E9E9E,
                type: TransactionType.expense,
              ),
            )
            .name;
        topCategoryStr =
            'Top: $catName ($currencySymbol${maxAmount.toStringAsFixed(0)})';
      }

      final String draftStatusStr = pendingDraftCount > 0
          ? '📩 $pendingDraftCount Pending'
          : '';

      final String formattedSpent =
          '$currencySymbol${todaySpent.toStringAsFixed(todaySpent.truncateToDouble() == todaySpent ? 0 : 2)}';

      await HomeWidget.saveWidgetData<String>('today_spent', formattedSpent);
      await HomeWidget.saveWidgetData<String>('top_category', topCategoryStr);
      await HomeWidget.saveWidgetData<String>('draft_status', draftStatusStr);
      await HomeWidget.saveWidgetData<bool>('is_cap_exceeded', isCapExceeded);

      if (isCapExceeded) {
        final todayStr = '${now.year}-${now.month}-${now.day}';
        final lastNotifiedDate = HiveService.settingsBox.get('last_notified_cap_date');
        if (lastNotifiedDate != todayStr) {
          await HiveService.settingsBox.put('last_notified_cap_date', todayStr);
          await NotificationService.showDailyCapExceededNotification(
            spent: todaySpent,
            limit: dailyCap,
            currencySymbol: currencySymbol,
          );
        }
      }

      await HomeWidget.updateWidget(
        androidName: _androidWidgetName,
      );
      await HomeWidget.updateWidget(
        androidName: _androidOledWidgetName,
      );
    } catch (_) {}
  }
}
