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

  CurrencyController() : super(_getDefaultCurrencyFromTimezone()) {
    _initCurrency();
  }

  static CurrencyModel _getDefaultCurrencyFromTimezone() {
    try {
      final now = DateTime.now();
      final tzName = now.timeZoneName.toUpperCase();
      final offsetInMinutes = now.timeZoneOffset.inMinutes;

      // 1. India / IST (UTC+5:30)
      if (tzName.contains('IST') ||
          tzName.contains('KOLKATA') ||
          tzName.contains('INDIA') ||
          offsetInMinutes == 330) {
        return supportedCurrencies.firstWhere((c) => c.code == 'INR');
      }

      // 2. Japan / JST (UTC+9)
      if (tzName.contains('JST') ||
          tzName.contains('TOKYO') ||
          offsetInMinutes == 540) {
        return supportedCurrencies.firstWhere((c) => c.code == 'JPY');
      }

      // 3. United Kingdom / GBP (UTC+0 / UTC+1)
      if (tzName.contains('BST') ||
          tzName.contains('GMT') ||
          tzName.contains('LONDON')) {
        return supportedCurrencies.firstWhere((c) => c.code == 'GBP');
      }

      // 4. Eurozone / EUR (UTC+1 / UTC+2)
      if (tzName.contains('CET') ||
          tzName.contains('CEST') ||
          tzName.contains('PARIS') ||
          tzName.contains('BERLIN') ||
          tzName.contains('ROME') ||
          tzName.contains('MADRID')) {
        return supportedCurrencies.firstWhere((c) => c.code == 'EUR');
      }

      // 5. Australia / AUD (UTC+8 to UTC+11)
      if (tzName.contains('AEST') ||
          tzName.contains('AEDT') ||
          tzName.contains('AWST') ||
          tzName.contains('SYDNEY') ||
          tzName.contains('MELBOURNE')) {
        return supportedCurrencies.firstWhere((c) => c.code == 'AUD');
      }

      // 6. Canada / CAD
      if (tzName.contains('TORONTO') || tzName.contains('VANCOUVER')) {
        return supportedCurrencies.firstWhere((c) => c.code == 'CAD');
      }

      // 7. UAE / AED (UTC+4)
      if (tzName.contains('GST') ||
          tzName.contains('DUBAI') ||
          tzName.contains('UAE') ||
          offsetInMinutes == 240) {
        return supportedCurrencies.firstWhere((c) => c.code == 'AED');
      }

      // 8. Saudi Arabia / SAR (UTC+3)
      if (tzName.contains('RIYADH') ||
          tzName.contains('SAUDI') ||
          (offsetInMinutes == 180 && !tzName.contains('MSK'))) {
        return supportedCurrencies.firstWhere((c) => c.code == 'SAR');
      }

      // 9. Brazil / BRL (UTC-3)
      if (tzName.contains('SAO_PAULO') || tzName.contains('BRASILIA')) {
        return supportedCurrencies.firstWhere((c) => c.code == 'BRL');
      }

      // 10. Sweden / SEK
      if (tzName.contains('STOCKHOLM') || tzName.contains('SWEDEN')) {
        return supportedCurrencies.firstWhere((c) => c.code == 'SEK');
      }

      // 11. Switzerland / CHF
      if (tzName.contains('ZURICH') || tzName.contains('SWISS')) {
        return supportedCurrencies.firstWhere((c) => c.code == 'CHF');
      }

      // 12. US Timezones (PST, EST, CST, MST, AKST, HST)
      if (tzName.contains('PST') ||
          tzName.contains('PDT') ||
          tzName.contains('EST') ||
          tzName.contains('EDT') ||
          tzName.contains('CST') ||
          tzName.contains('CDT') ||
          tzName.contains('MST') ||
          tzName.contains('MDT') ||
          tzName.contains('AMERICA') ||
          tzName.contains('US')) {
        return supportedCurrencies.firstWhere((c) => c.code == 'USD');
      }
    } catch (_) {}

    // Fallback: If timezone is not present in supported list, select US Dollar (USD $)
    return supportedCurrencies.firstWhere((c) => c.code == 'USD');
  }

  void _initCurrency() {
    final box = Hive.box(HiveService.settingsBoxName);
    final savedCode = box.get(_keyCode) as String?;

    if (savedCode != null) {
      final found = supportedCurrencies.firstWhere(
        (c) => c.code == savedCode,
        orElse: () => _getDefaultCurrencyFromTimezone(),
      );
      state = found;
    } else {
      // First time launch: auto-detect currency based on user's timezone!
      final defaultTzCurrency = _getDefaultCurrencyFromTimezone();
      box.put(_keyCode, defaultTzCurrency.code);
      box.put(_keySymbol, defaultTzCurrency.symbol);
      state = defaultTzCurrency;
    }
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
  return ref.watch(currencyControllerProvider).symbol;
});

final defaultCategoryCapProvider = Provider<double>((ref) {
  return ref.watch(currencyControllerProvider).defaultCategoryCap;
});
