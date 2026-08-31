import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../data/datasources/hive_service.dart';

class DailyCapController extends StateNotifier<double> {
  DailyCapController() : super(0.0) {
    _loadDailyCap();
  }

  void _loadDailyCap() {
    if (Hive.isBoxOpen(HiveService.settingsBoxName)) {
      final val = HiveService.settingsBox.get('daily_spending_cap', defaultValue: 0.0);
      if (val is double) {
        state = val;
      } else if (val is int) {
        state = val.toDouble();
      }
    }
  }

  Future<void> setDailyCap(double cap) async {
    final sanitizedCap = cap < 0 ? 0.0 : cap;
    state = sanitizedCap;
    await HiveService.settingsBox.put('daily_spending_cap', sanitizedCap);
  }

  Future<void> clearDailyCap() async {
    state = 0.0;
    await HiveService.settingsBox.put('daily_spending_cap', 0.0);
  }
}

final dailyCapProvider =
    StateNotifierProvider<DailyCapController, double>((ref) {
  return DailyCapController();
});
