import 'package:finwise/core/fake/fake_network.dart';
import 'package:finwise/features/rates/domain/rates_repository.dart';
import 'package:finwise/features/rates/domain/rates_snapshot.dart';

/// Fixed, deterministic rates (units per 1 USD), re-based on request.
class FakeRatesRepository implements RatesRepository {
  FakeRatesRepository(this._network);

  final FakeNetwork _network;

  static final updatedAt = DateTime.utc(2026, 12, 1, 9);

  static const perUsd = {
    'USD': 1.0,
    'EUR': 0.86,
    'KZT': 512.0,
    'RUB': 80.5,
    'CNY': 7.12,
    'GBP': 0.75,
    'TRY': 42.3,
    'KGS': 87.4,
    'UZS': 12050.0,
    'AED': 3.6725,
    'KRW': 1390.0,
    'JPY': 151.0,
    'CHF': 0.80,
    'GEL': 2.70,
  };

  @override
  Future<RatesSnapshot> fetchLatest(String base) async {
    await _network.roundTrip();
    final basePerUsd = perUsd[base] ?? 1.0;
    return RatesSnapshot(
      base: perUsd.containsKey(base) ? base : 'USD',
      updatedAt: updatedAt,
      rates: {
        for (final entry in perUsd.entries)
          entry.key: entry.value / basePerUsd,
      },
    );
  }
}
