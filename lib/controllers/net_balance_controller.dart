import 'dart:isolate';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../services/net_balance_calculator.dart';
import 'category_controller.dart';
import 'transaction_controller.dart';

final netBalanceProvider = FutureProvider.autoDispose<NetBalanceResult>((ref) async {
  final txs = ref.watch(transactionControllerProvider.select((s) => s.allTransactionsList));
  final categories = ref.watch(categoryControllerProvider);

  // Offload heavy historical calculation to background Dart isolate
  return Isolate.run(() => computeNetBalanceStats(txs, categories));
});
