import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/datasources/hive_service.dart';
import '../data/models/budget_model.dart';
import '../data/models/category_model.dart';
import '../data/models/enums.dart';
import '../data/models/transaction_model.dart';
import '../data/models/user_profile_model.dart';

class BackupService {
  const BackupService._();

  /// Export all Hive boxes into a JSON snapshot string using a background isolate
  static Future<String?> exportBackupJson() async {
    final txBox = Hive.box<TransactionModel>(HiveService.transactionsBoxName);
    final catBox = Hive.box<CategoryModel>(HiveService.categoriesBoxName);
    final budgetBox = Hive.box<BudgetModel>(HiveService.budgetsBoxName);
    final profileBox = Hive.box<UserProfileModel>(HiveService.userProfileBoxName);

    final dataMap = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'transactions': txBox.values.map((t) => t.toJson()).toList(),
      'categories': catBox.values.map((c) => c.toJson()).toList(),
      'budgets': budgetBox.values.map((b) => b.toJson()).toList(),
      'profile': profileBox.isNotEmpty ? profileBox.values.first.toJson() : null,
    };

    // Offload JSON encoding to background isolate
    final jsonString = await compute(jsonEncode, dataMap);

    final tempDir = await getTemporaryDirectory();
    final fileName = 'flowfi_backup_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.json';
    final filePath = '${tempDir.path}/$fileName';

    final file = File(filePath);
    await file.writeAsString(jsonString);

    final xFile = XFile(filePath);
    await Share.shareXFiles([xFile], text: 'Flowfi Backup Snapshot (.json)');
    return filePath;
  }

  /// Import and restore Hive boxes from a user-selected JSON file
  static Future<bool> importBackupJson() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result.isEmpty || result.first.path == null) return false;

    final file = File(result.first.path!);
    final jsonString = await file.readAsString();

    // Offload JSON decoding to background isolate
    final Map<String, dynamic> dataMap = await compute(jsonDecode, jsonString) as Map<String, dynamic>;

    if (!dataMap.containsKey('transactions')) return false;

    final txList = (dataMap['transactions'] as List)
        .map((e) => TransactionModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    final catList = (dataMap['categories'] as List)
        .map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    final budgetList = (dataMap['budgets'] as List)
        .map((e) => BudgetModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    final txBox = Hive.box<TransactionModel>(HiveService.transactionsBoxName);
    final catBox = Hive.box<CategoryModel>(HiveService.categoriesBoxName);
    final budgetBox = Hive.box<BudgetModel>(HiveService.budgetsBoxName);

    await txBox.clear();
    await catBox.clear();
    await budgetBox.clear();

    for (final t in txList) {
      await txBox.put(t.id, t);
    }
    for (final c in catList) {
      await catBox.put(c.id, c);
    }
    for (final b in budgetList) {
      await budgetBox.put(b.id, b);
    }

    if (dataMap['profile'] != null) {
      final profile = UserProfileModel.fromJson(Map<String, dynamic>.from(dataMap['profile']));
      final profileBox = Hive.box<UserProfileModel>(HiveService.userProfileBoxName);
      await profileBox.clear();
      await profileBox.put('current', profile);
    }

    return true;
  }

  /// Export confirmed transactions to CSV format and prompt share dialog
  static Future<String?> exportCsvReport() async {
    final txBox = Hive.box<TransactionModel>(HiveService.transactionsBoxName);
    final catBox = Hive.box<CategoryModel>(HiveService.categoriesBoxName);
    final categories = catBox.values.toList();

    final StringBuffer csvBuffer = StringBuffer();
    csvBuffer.writeln('ID,Date,Time,Type,Category,Amount,Note,Status');

    for (final tx in txBox.values) {
      final cat = categories.firstWhere(
        (c) => c.id == tx.categoryId,
        orElse: () => const CategoryModel(
          id: '',
          name: 'Uncategorized',
          colorHex: 0xFF94A3B8,
          iconName: 'category',
          type: TransactionType.expense,
        ),
      );

      final dateStr = DateFormat('yyyy-MM-dd').format(tx.date);
      final timeStr = DateFormat('HH:mm:ss').format(tx.date);
      final noteClean = tx.note.replaceAll(',', ' ');

      csvBuffer.writeln(
        '${tx.id},$dateStr,$timeStr,${tx.type.name},${cat.name},${tx.amount},$noteClean,${tx.status.name}',
      );
    }

    final tempDir = await getTemporaryDirectory();
    final fileName = 'flowfi_report_${DateFormat('yyyyMMdd').format(DateTime.now())}.csv';
    final filePath = '${tempDir.path}/$fileName';

    final file = File(filePath);
    await file.writeAsString(csvBuffer.toString());

    final xFile = XFile(filePath);
    await Share.shareXFiles([xFile], text: 'Flowfi Transaction Report (.csv)');
    return filePath;
  }
}
