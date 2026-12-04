import 'package:finwise/core/api/api_client.dart';
import 'package:finwise/core/api/api_exception.dart';
import 'package:finwise/core/api/json.dart';
import 'package:finwise/features/rates/domain/rates_repository.dart';
import 'package:finwise/features/rates/domain/rates_snapshot.dart';

/// ExchangeRate-API open access: GET /latest/{BASE}, no key.
class HttpRatesRepository implements RatesRepository {
  HttpRatesRepository(this._api);

  final ApiClient _api;

  @override
  Future<RatesSnapshot> fetchLatest(String base) async {
    final json = asJsonMap(await _api.get('/latest/$base'));
    if (json['result'] != 'success') {
      throw const BadResponseException('result');
    }
    final raw = asJsonMap(json['rates'], 'rates');
    final unix = readInt(json, 'time_last_update_unix');
    return RatesSnapshot(
      base: readString(json, 'base_code'),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(unix * 1000, isUtc: true),
      rates: {
        for (final entry in raw.entries) entry.key: readDouble(raw, entry.key),
      },
    );
  }
}
