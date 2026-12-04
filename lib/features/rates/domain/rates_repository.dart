import 'package:finwise/features/rates/domain/rates_snapshot.dart';

abstract interface class RatesRepository {
  Future<RatesSnapshot> fetchLatest(String base);
}

class CachedRates {
  const CachedRates({required this.snapshot, required this.savedAt});

  final RatesSnapshot snapshot;
  final DateTime savedAt;
}

/// The last good answer, kept in a file for offline use.
abstract interface class RatesCache {
  Future<void> save(RatesSnapshot snapshot, DateTime savedAt);
  Future<CachedRates?> read(String base);
}
