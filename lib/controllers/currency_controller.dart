import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../data/datasources/hive_service.dart';

class CurrencyModel {
  final String code;
  final String symbol;
  final String name;
  final double defaultCategoryCap;

  const CurrencyModel({
    required this.code,
    required this.symbol,
    required this.name,
    required this.defaultCategoryCap,
  });
}

const List<CurrencyModel> supportedCurrencies = [
  CurrencyModel(code: 'USD', symbol: '\$', name: 'US Dollar', defaultCategoryCap: 500),
  CurrencyModel(code: 'INR', symbol: '₹', name: 'Indian Rupee', defaultCategoryCap: 25000),
  CurrencyModel(code: 'EUR', symbol: '€', name: 'Euro', defaultCategoryCap: 500),
  CurrencyModel(code: 'GBP', symbol: '£', name: 'British Pound', defaultCategoryCap: 450),
  CurrencyModel(code: 'JPY', symbol: '¥', name: 'Japanese Yen', defaultCategoryCap: 75000),
  CurrencyModel(code: 'AUD', symbol: 'A\$', name: 'Australian Dollar', defaultCategoryCap: 750),
  CurrencyModel(code: 'CAD', symbol: 'C\$', name: 'Canadian Dollar', defaultCategoryCap: 700),
  CurrencyModel(code: 'CHF', symbol: 'CHF', name: 'Swiss Franc', defaultCategoryCap: 500),
  CurrencyModel(code: 'BRL', symbol: 'R\$', name: 'Brazilian Real', defaultCategoryCap: 2500),
  CurrencyModel(code: 'SEK', symbol: 'kr', name: 'Swedish Krona', defaultCategoryCap: 5000),
  CurrencyModel(code: 'AED', symbol: 'AED', name: 'UAE Dirham', defaultCategoryCap: 2000),
  CurrencyModel(code: 'SAR', symbol: 'SAR', name: 'Saudi Riyal', defaultCategoryCap: 2000),
];

class CurrencyController extends StateNotifier<CurrencyModel> {
  static const String _keySymbol = 'currency_symbol';
  static const String _keyCode = 'currency_code';

  CurrencyController()
      : super(const CurrencyModel(code: 'USD', symbol: '\$', name: 'US Dollar', defaultCategoryCap: 500)) {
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

final defaultCategoryCapProvider = Provider<double>((ref) {
  final currency = ref.watch(currencyControllerProvider);
  return currency.defaultCategoryCap;
});
