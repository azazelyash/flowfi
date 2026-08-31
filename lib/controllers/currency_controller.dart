import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../data/datasources/hive_service.dart';

class CurrencyModel {
  final String code;
  final String symbol;
  final String name;

  const CurrencyModel({
    required this.code,
    required this.symbol,
    required this.name,
  });
}

const List<CurrencyModel> supportedCurrencies = [
  CurrencyModel(code: 'USD', symbol: '\$', name: 'US Dollar'),
  CurrencyModel(code: 'INR', symbol: '₹', name: 'Indian Rupee'),
  CurrencyModel(code: 'EUR', symbol: '€', name: 'Euro'),
  CurrencyModel(code: 'GBP', symbol: '£', name: 'British Pound'),
  CurrencyModel(code: 'JPY', symbol: '¥', name: 'Japanese Yen'),
  CurrencyModel(code: 'AUD', symbol: 'A\$', name: 'Australian Dollar'),
  CurrencyModel(code: 'CAD', symbol: 'C\$', name: 'Canadian Dollar'),
  CurrencyModel(code: 'CHF', symbol: 'CHF', name: 'Swiss Franc'),
  CurrencyModel(code: 'BRL', symbol: 'R\$', name: 'Brazilian Real'),
  CurrencyModel(code: 'SEK', symbol: 'kr', name: 'Swedish Krona'),
  CurrencyModel(code: 'AED', symbol: 'AED', name: 'UAE Dirham'),
  CurrencyModel(code: 'SAR', symbol: 'SAR', name: 'Saudi Riyal'),
];

class CurrencyController extends StateNotifier<CurrencyModel> {
  static const String _keySymbol = 'currency_symbol';
  static const String _keyCode = 'currency_code';

  CurrencyController()
      : super(const CurrencyModel(code: 'USD', symbol: '\$', name: 'US Dollar')) {
    _initCurrency();
  }

  void _initCurrency() {
    final box = Hive.box(HiveService.settingsBoxName);
    final savedCode = box.get(_keyCode, defaultValue: 'USD') as String;

    final found = supportedCurrencies.firstWhere(
      (c) => c.code == savedCode,
      orElse: () => supportedCurrencies.first,
    );
    state = found;
  }

  Future<void> setCurrency(CurrencyModel currency) async {
    final box = Hive.box(HiveService.settingsBoxName);
    await box.put(_keyCode, currency.code);
    await box.put(_keySymbol, currency.symbol);
    state = currency;
  }
}

final currencyControllerProvider =
    StateNotifierProvider<CurrencyController, CurrencyModel>((ref) {
  return CurrencyController();
});

final currencySymbolProvider = Provider<String>((ref) {
  final currency = ref.watch(currencyControllerProvider);
  return currency.symbol;
});
