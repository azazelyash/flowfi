import 'package:flutter_sms_inbox/flutter_sms_inbox.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';
import '../data/datasources/hive_service.dart';
import '../data/datasources/local_data_source.dart';
import '../data/models/category_model.dart';
import '../data/models/enums.dart';
import '../data/models/transaction_model.dart';
import 'notification_service.dart';

/// Top-level background entry point invoked when an incoming SMS arrives
/// while the Flutter app is closed or killed in the background.
@pragma('vm:entry-point')
Future<void> handleBackgroundIncomingSms(String smsBody, DateTime timestamp) async {
  try {
    await Hive.initFlutter();
    if (!Hive.isBoxOpen('transactions')) {
      await Hive.openBox<TransactionModel>('transactions');
    }
    if (!Hive.isBoxOpen('categories')) {
      await Hive.openBox<CategoryModel>('categories');
    }

    final isAutoSmsEnabled =
        HiveService.settingsBox.get('auto_sms_enabled', defaultValue: true) as bool;
    if (!isAutoSmsEnabled) return;

    final categoriesBox = Hive.box<CategoryModel>('categories');
    final categories = categoriesBox.values.toList();
    final symbol =
        HiveService.settingsBox.get('currency_symbol', defaultValue: '₹') as String;

    final txBox = Hive.box<TransactionModel>('transactions');
    final existingTxs = txBox.values.toList();

    await SmsService.processIncomingSmsText(
      text: smsBody,
      timestamp: timestamp,
      availableCategories: categories,
      currencySymbol: symbol,
      existingTransactions: existingTxs,
    );
  } catch (_) {
    // Swallowed silently in background isolate
  }
}

class SmsService {
  const SmsService._();

  static final SmsQuery _query = SmsQuery();

  /// Processes a single raw SMS or Notification text payload in real-time.
  /// If recognized as a bank debit/credit, saves draft to Hive and fires push notification.
  static Future<TransactionModel?> processIncomingSmsText({
    required String text,
    required DateTime timestamp,
    required List<CategoryModel> availableCategories,
    required String currencySymbol,
    required List<TransactionModel> existingTransactions,
  }) async {
    final bankBal = parseAvailableBalance(text);
    if (bankBal != null && HiveService.isBankBalanceSyncEnabled) {
      final existingTime = HiveService.latestBankBalanceTime;
      if (existingTime == null || timestamp.isAfter(existingTime)) {
        await HiveService.saveLatestBankBalance(bankBal, timestamp, text);
      }
    }

    final parsedTx = parseSmsText(
      body: text,
      date: timestamp,
      availableCategories: availableCategories,
    );

    if (parsedTx == null) return null;

    // Check if user dismissed this transaction previously
    final signature =
        '${parsedTx.amount.toStringAsFixed(2)}_${parsedTx.date.year}_${parsedTx.date.month}_${parsedTx.date.day}_${parsedTx.note}';
    if (HiveService.dismissedDraftSignatures.contains(signature)) {
      return null;
    }

    final isDuplicate = existingTransactions.any(
      (tx) =>
          tx.amount == parsedTx.amount &&
          tx.date.year == parsedTx.date.year &&
          tx.date.month == parsedTx.date.month &&
          tx.date.day == parsedTx.date.day &&
          tx.note.toLowerCase() == parsedTx.note.toLowerCase(),
    );

    if (isDuplicate) return null;

    await const LocalDataSource().saveTransaction(parsedTx);
    await NotificationService.showDraftNotification(
      merchant: parsedTx.note.isNotEmpty ? parsedTx.note : 'Bank Transaction',
      amount: parsedTx.amount,
      currencySymbol: currencySymbol,
    );

    return parsedTx;
  }

  /// Requests SMS permission and scans recent inbox messages for bank debits/credits.
  /// Only scans messages up to 1 week (7 days) old.
  static Future<List<TransactionModel>?> scanBankSms({
    required List<CategoryModel> availableCategories,
    required String currencySymbol,
    required List<TransactionModel> existingTransactions,
  }) async {
    final status = await Permission.sms.status;
    if (!status.isGranted) {
      final requested = await Permission.sms.request();
      if (!requested.isGranted) return null;
    }

    try {
      final messages = await _query.querySms(
        kinds: [SmsQueryKind.inbox],
        count: 50,
      );

      final newDrafts = <TransactionModel>[];
      final oneWeekAgo = DateTime.now().subtract(const Duration(days: 7));

      for (final msg in messages) {
        final body = msg.body;
        final date = msg.date ?? DateTime.now();

        if (body == null || body.trim().isEmpty) continue;

        // Skip messages older than 7 days from today
        if (date.isBefore(oneWeekAgo)) continue;

        final draft = await processIncomingSmsText(
          text: body,
          timestamp: date,
          availableCategories: availableCategories,
          currencySymbol: currencySymbol,
          existingTransactions: existingTransactions,
        );

        if (draft != null) {
          newDrafts.add(draft);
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
        lower.contains('dr.') ||
        lower.contains('cr.') ||
        lower.contains('spent') ||
        lower.contains('paid') ||
        lower.contains('sent') ||
        lower.contains('received') ||
        lower.contains('txn') ||
        lower.contains('vpa') ||
        lower.contains('upi');

    if (!isFinancial) return null;

    // Determine Transaction Type (Expense vs Income)
    // Handle messages like "Rs.249.00 Dr. from A/C XXXXXX4848 and Cr. to paytm-urbancompany@ptybl"
    // "Dr. from A/C" / "debited from" indicates EXPENSE from user's account.
    // "credited with" / "cr. to your" indicates INCOME to user's account.
    final isExplicitDebit = lower.contains('dr. from') ||
        lower.contains('debited from') ||
        lower.contains('dr. from a/c') ||
        lower.contains('debited for');

    final isExplicitCredit = lower.contains('credited with') ||
        lower.contains('account is credited') ||
        lower.contains('credited to your') ||
        lower.contains('cr. to your a/c');

    TransactionType type;
    if (isExplicitDebit) {
      type = TransactionType.expense;
    } else if (isExplicitCredit) {
      type = TransactionType.income;
    } else {
      final isIncome = lower.contains('credited') ||
          lower.contains('received') ||
          lower.contains('salary') ||
          lower.contains('added');
      type = isIncome ? TransactionType.income : TransactionType.expense;
    }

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

    // Extract Vendor / Merchant name (e.g. "and Cr. to paytm-urbancompany@ptybl")
    String merchant = 'Bank Transaction';

    final crToReg = RegExp(
      r'(?:cr\.?\s*to|to|paid\s+to|vpa)\s+([A-Za-z0-9_.-]+?)(?=[@\s\.]|$)',
      caseSensitive: false,
    );
    final vendorReg = RegExp(
      r'(?:at|info|by)\s+([A-Za-z0-9\s&.-]+?)(?=\s+(?:on|via|ref|bal|using|dt|\.|$))',
      caseSensitive: false,
    );

    final crMatch = crToReg.firstMatch(body);
    if (crMatch != null && crMatch.group(1) != null) {
      final candidate = crMatch.group(1)!.trim();
      final cleanCand = candidate.replaceAll(RegExp(r'\.[a-zA-Z0-9]+$'), '');
      if (cleanCand.length >= 2 && cleanCand.length < 30) {
        merchant = cleanCand;
      }
    } else {
      final vendorMatch = vendorReg.firstMatch(body);
      if (vendorMatch != null && vendorMatch.group(1) != null) {
        final candidate = vendorMatch.group(1)!.trim();
        if (candidate.length >= 2 && candidate.length < 30) {
          merchant = candidate;
        }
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

  /// Extracts available account balance from bank SMS if present.
  static double? parseAvailableBalance(String text) {
    final lower = text.toLowerCase();

    final hasBalKeyword = lower.contains('bal') ||
        lower.contains('balance') ||
        lower.contains('avl bal') ||
        lower.contains('available balance');
    if (!hasBalKeyword) return null;

    final reg1 = RegExp(
      r'(?:avl(?:[\s.]*bal(?:ance)?)?|available\s+bal(?:ance)?|total\s+bal(?:ance)?|clear\s+bal(?:ance)?|a\/c\s+bal(?:ance)?|updated\s+bal(?:ance)?|bal(?:ance)?)\s*(?:is|:|\s|-)\s*(?:inr|rs\.?|₹|\$|€|£)?\s*([\d,]+(?:\.\d{1,2})?)',
      caseSensitive: false,
    );
    final match1 = reg1.firstMatch(lower);
    if (match1 != null && match1.group(1) != null) {
      final clean = match1.group(1)!.replaceAll(',', '');
      final val = double.tryParse(clean);
      if (val != null && val >= 0) return val;
    }

    final reg2 = RegExp(
      r'(?:inr|rs\.?|₹|\$|€|£)\s*([\d,]+(?:\.\d{1,2})?)\s*(?:is\s*)?(?:\w+\s*)?(?:avl|available|total|clear)?\s*bal',
      caseSensitive: false,
    );
    final match2 = reg2.firstMatch(lower);
    if (match2 != null && match2.group(1) != null) {
      final clean = match2.group(1)!.replaceAll(',', '');
      final val = double.tryParse(clean);
      if (val != null && val >= 0) return val;
    }

    return null;
  }
}
