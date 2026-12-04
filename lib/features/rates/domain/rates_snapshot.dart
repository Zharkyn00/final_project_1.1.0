import 'package:finwise/core/api/api_exception.dart';
import 'package:finwise/core/api/json.dart';

/// The catalogue: how many units of each currency one [base] buys.
class RatesSnapshot {
  const RatesSnapshot({
    required this.base,
    required this.updatedAt,
    required this.rates,
  });

  factory RatesSnapshot.fromJson(Map<String, Object?> json) {
    final raw = asJsonMap(json['rates'], 'rates');
    return RatesSnapshot(
      base: readString(json, 'base'),
      updatedAt: readOptionalDate(json, 'updatedAt') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      rates: {
        for (final entry in raw.entries) entry.key: readDouble(raw, entry.key),
      },
    );
  }

  final String base;
  final DateTime updatedAt;
  final Map<String, double> rates;

  double? _unitsPerBase(String code) => code == base ? 1.0 : rates[code];

  /// Null when one of the two currencies is not in the snapshot.
  double? convert(double amount, {required String from, required String to}) {
    final fromRate = _unitsPerBase(from);
    final toRate = _unitsPerBase(to);
    if (fromRate == null || toRate == null || fromRate == 0) return null;
    return amount / fromRate * toRate;
  }

  /// Every currency except the base, popular ones first, then A–Z.
  List<CurrencyRate> get currencies {
    final list = [
      for (final entry in rates.entries)
        if (entry.key != base && entry.value > 0)
          CurrencyRate(code: entry.key, perBase: entry.value),
    ];
    list.sort(CurrencyRate.compare);
    return list;
  }

  Map<String, Object?> toJson() => {
        'base': base,
        'updatedAt': updatedAt.toIso8601String(),
        'rates': rates,
      };
}

class CurrencyRate {
  const CurrencyRate({required this.code, required this.perBase});

  final String code;

  /// Units of [code] for one unit of the base currency.
  final double perBase;

  String get name => currencyName(code);

  /// How much of the base currency one unit of [code] costs.
  double get inBase => 1 / perBase;

  static int compare(CurrencyRate a, CurrencyRate b) {
    final ia = popularCurrencies.indexOf(a.code);
    final ib = popularCurrencies.indexOf(b.code);
    if (ia != -1 || ib != -1) {
      if (ia == -1) return 1;
      if (ib == -1) return -1;
      return ia.compareTo(ib);
    }
    return a.code.compareTo(b.code);
  }
}

/// What the rates screen shows: the data, and whether it came from the cache.
class RatesView {
  const RatesView({
    required this.snapshot,
    this.isStale = false,
    this.cachedAt,
    this.lastError,
  });

  final RatesSnapshot snapshot;
  final bool isStale;
  final DateTime? cachedAt;
  final ApiException? lastError;

  /// Matches the code or the name; never mutates the snapshot.
  List<CurrencyRate> filter(String query) {
    final q = query.trim().toLowerCase();
    final all = snapshot.currencies;
    if (q.isEmpty) return all;
    return all
        .where(
          (r) =>
              r.code.toLowerCase().contains(q) ||
              r.name.toLowerCase().contains(q),
        )
        .toList();
  }
}

const popularCurrencies = [
  'USD', 'EUR', 'RUB', 'CNY', 'GBP', 'TRY', 'KGS', 'UZS', 'AED', 'KRW', //
  'JPY', 'KZT',
];

const baseCurrencyChoices = ['KZT', 'USD', 'EUR', 'RUB'];

const _names = {
  'AED': 'UAE Dirham',
  'AUD': 'Australian Dollar',
  'BYN': 'Belarusian Ruble',
  'CAD': 'Canadian Dollar',
  'CHF': 'Swiss Franc',
  'CNY': 'Chinese Yuan',
  'CZK': 'Czech Koruna',
  'EUR': 'Euro',
  'GBP': 'British Pound',
  'GEL': 'Georgian Lari',
  'HKD': 'Hong Kong Dollar',
  'INR': 'Indian Rupee',
  'JPY': 'Japanese Yen',
  'KGS': 'Kyrgyzstani Som',
  'KRW': 'South Korean Won',
  'KZT': 'Kazakhstani Tenge',
  'PLN': 'Polish Zloty',
  'RUB': 'Russian Ruble',
  'SGD': 'Singapore Dollar',
  'THB': 'Thai Baht',
  'TJS': 'Tajikistani Somoni',
  'TRY': 'Turkish Lira',
  'UAH': 'Ukrainian Hryvnia',
  'USD': 'US Dollar',
  'UZS': 'Uzbekistani Som',
};

String currencyName(String code) => _names[code] ?? code;
