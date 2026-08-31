import 'package:home_widget/home_widget.dart';
import '../data/models/category_model.dart';
import '../data/models/enums.dart';
import '../data/models/transaction_model.dart';

class HomeWidgetService {
  const HomeWidgetService._();

  static const String _androidWidgetName = 'FlowfiWidgetProvider';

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
          : 'Clean ✨';

      final String formattedSpent =
          '$currencySymbol${todaySpent.toStringAsFixed(todaySpent.truncateToDouble() == todaySpent ? 0 : 2)}';

      await HomeWidget.saveWidgetData<String>('today_spent', formattedSpent);
      await HomeWidget.saveWidgetData<String>('top_category', topCategoryStr);
      await HomeWidget.saveWidgetData<String>('draft_status', draftStatusStr);

      await HomeWidget.updateWidget(
        androidName: _androidWidgetName,
      );
    } catch (_) {}
  }
}
