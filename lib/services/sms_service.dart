import 'package:flutter_sms_inbox/flutter_sms_inbox.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';

import '../data/models/category_model.dart';
import '../data/models/enums.dart';
import '../data/models/transaction_model.dart';
import 'notification_service.dart';

class SmsService {
  const SmsService._();

  static final SmsQuery _query = SmsQuery();

  /// Requests SMS permission and scans recent inbox messages for bank debits/credits.
  /// Returns a list of newly discovered [TransactionModel] drafts.
  static Future<List<TransactionModel>> scanBankSms({
    required List<CategoryModel> availableCategories,
    required String currencySymbol,
    required List<TransactionModel> existingTransactions,
  }) async {
    final status = await Permission.sms.status;
    if (!status.isGranted) {
      final requested = await Permission.sms.request();
      if (!requested.isGranted) return [];
    }

    try {
      final messages = await _query.querySms(
        kinds: [SmsQueryKind.inbox],
        count: 50,
      );

      final newDrafts = <TransactionModel>[];

      for (final msg in messages) {
        final body = msg.body;
        final date = msg.date ?? DateTime.now();

        if (body == null || body.trim().isEmpty) continue;

        final parsedTx = parseSmsText(
          body: body,
          date: date,
          availableCategories: availableCategories,
        );

        if (parsedTx != null) {
          // Deduplication check against existing transactions
          final isDuplicate = existingTransactions.any(
            (tx) =>
                tx.amount == parsedTx.amount &&
                tx.date.year == parsedTx.date.year &&
                tx.date.month == parsedTx.date.month &&
                tx.date.day == parsedTx.date.day &&
                (tx.note ?? '').toLowerCase() ==
                    (parsedTx.note ?? '').toLowerCase(),
          );

          if (!isDuplicate &&
              !newDrafts.any((d) =>
                  d.amount == parsedTx.amount && d.note == parsedTx.note)) {
            newDrafts.add(parsedTx);
          }
        }
      }

      return newDrafts;
    } catch (e) {
      return [];
    }
  }

  /// Parses a raw SMS text string and returns a draft [TransactionModel] if recognized.
  static TransactionModel? parseSmsText({
    required String body,
    required DateTime date,
    required List<CategoryModel> availableCategories,
  }) {
    final lower = body.toLowerCase();

    // Check if SMS looks like a bank / financial notification
    final isFinancial = lower.contains('debited') ||
        lower.contains('credited') ||
        lower.contains('spent') ||
        lower.contains('paid') ||
        lower.contains('sent') ||
        lower.contains('received') ||
        lower.contains('txn') ||
        lower.contains('vpa') ||
        lower.contains('upi');

    if (!isFinancial) return null;

    // Determine Transaction Type (Expense vs Income)
    final isIncome = lower.contains('credited') ||
        lower.contains('received') ||
        lower.contains('salary') ||
        lower.contains('added');

    final type = isIncome ? TransactionType.income : TransactionType.expense;

    // Extract Amount using regex
    final amountReg = RegExp(
      r'(?:rs\.?|inr|inr\.?|\$|£|€)\s*([\d,]+(?:\.\d{1,2})?)',
      caseSensitive: false,
    );
    final amountMatch = amountReg.firstMatch(lower);

    if (amountMatch == null) return null;

    final rawAmountStr = amountMatch.group(1)?.replaceAll(',', '') ?? '';
    final double? parsedAmount = double.tryParse(rawAmountStr);
    if (parsedAmount == null || parsedAmount <= 0) return null;

    // Extract Vendor / Merchant name
    String merchant = 'Bank Transaction';
    final vendorReg = RegExp(
      r'(?:at|to|vpa|info)\s+([A-Za-z0-9\s&.-]+?)(?=\s+(?:on|via|ref|bal|using|dt|\.|$))',
      caseSensitive: false,
    );
    final vendorMatch = vendorReg.firstMatch(body);
    if (vendorMatch != null && vendorMatch.group(1) != null) {
      final candidate = vendorMatch.group(1)!.trim();
      if (candidate.length > 2 && candidate.length < 30) {
        merchant = candidate;
      }
    }

    // Auto-assign category matching vendor
    final categoryId = _matchCategory(
      merchant: merchant,
      bodyText: lower,
      categories: availableCategories,
    );

    return TransactionModel(
      id: const Uuid().v4(),
      amount: parsedAmount,
      type: type,
      categoryId: categoryId,
      date: date,
      note: 'Auto SMS: $merchant',
      status: TransactionStatus.draft,
    );
  }

  static String _matchCategory({
    required String merchant,
    required String bodyText,
    required List<CategoryModel> categories,
  }) {
    if (categories.isEmpty) return 'cat_food';

    final text = '$merchant $bodyText'.toLowerCase();

    String targetKeyword = 'food';
    if (text.contains('swiggy') ||
        text.contains('zomato') ||
        text.contains('starbucks') ||
        text.contains('mcdonald') ||
        text.contains('kfc') ||
        text.contains('restaurant') ||
        text.contains('dining') ||
        text.contains('cafe')) {
      targetKeyword = 'food';
    } else if (text.contains('uber') ||
        text.contains('ola') ||
        text.contains('rapido') ||
        text.contains('fuel') ||
        text.contains('petrol') ||
        text.contains('metro') ||
        text.contains('bus') ||
        text.contains('irctc')) {
      targetKeyword = 'transport';
    } else if (text.contains('amazon') ||
        text.contains('flipkart') ||
        text.contains('myntra') ||
        text.contains('blinkit') ||
        text.contains('zepto') ||
        text.contains('zara') ||
        text.contains('store')) {
      targetKeyword = 'shopping';
    } else if (text.contains('netflix') ||
        text.contains('spotify') ||
        text.contains('pvr') ||
        text.contains('inox') ||
        text.contains('movie') ||
        text.contains('bookmyshow')) {
      targetKeyword = 'entertainment';
    } else if (text.contains('rent') ||
        text.contains('electricity') ||
        text.contains('water') ||
        text.contains('bill') ||
        text.contains('jio') ||
        text.contains('airtel')) {
      targetKeyword = 'housing';
    }

    final matched = categories.firstWhere(
      (c) =>
          c.name.toLowerCase().contains(targetKeyword) ||
          c.iconName.toLowerCase().contains(targetKeyword),
      orElse: () => categories.first,
    );

    return matched.id;
  }
}
