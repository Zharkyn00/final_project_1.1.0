import 'dart:convert';
import 'dart:developer' as developer;

import 'package:finwise/core/api/api_exception.dart';
import 'package:finwise/core/api/json.dart';
import 'package:finwise/core/storage/file_cache.dart';
import 'package:finwise/features/rates/domain/rates_repository.dart';
import 'package:finwise/features/rates/domain/rates_snapshot.dart';

/// One JSON file per base currency: {"savedAt": ISO-8601, "snapshot": {...}}.
class FileRatesCache implements RatesCache {
  FileRatesCache(this._store);

  final CacheStore _store;

  String _name(String base) => 'rates_$base.json';

  @override
  Future<void> save(RatesSnapshot snapshot, DateTime savedAt) =>
      _store.write(
        _name(snapshot.base),
        jsonEncode({
          'savedAt': savedAt.toUtc().toIso8601String(),
          'snapshot': snapshot.toJson(),
        }),
      );

  @override
  Future<CachedRates?> read(String base) async {
    final text = await _store.read(_name(base));
    if (text == null) return null;
    try {
      final json = asJsonMap(jsonDecode(text));
      final savedAt = readOptionalDate(json, 'savedAt');
      if (savedAt == null) return null;
      return CachedRates(
        snapshot: RatesSnapshot.fromJson(asJsonMap(json['snapshot'])),
        savedAt: savedAt,
      );
    } on FormatException catch (error) {
      developer.log('Corrupt rates cache: $error', name: 'finwise.cache');
      return null;
    } on BadResponseException catch (error) {
      developer.log('Corrupt rates cache: $error', name: 'finwise.cache');
      return null;
    }
  }
}
