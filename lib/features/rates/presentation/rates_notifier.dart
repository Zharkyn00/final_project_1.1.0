import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:finwise/core/api/api_exception.dart';
import 'package:finwise/core/state/view_state.dart';
import 'package:finwise/features/rates/domain/rates_repository.dart';
import 'package:finwise/features/rates/domain/rates_snapshot.dart';

class RatesNotifier extends ChangeNotifier {
  RatesNotifier(this._repository, this._cache, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final RatesRepository _repository;
  final RatesCache _cache;
  final DateTime Function() _clock;

  ViewState<RatesView> _state = const Loading();
  String _base = 'KZT';
  String _query = '';
  bool _refreshing = false;
  bool _started = false;
  int _generation = 0;
  bool _disposed = false;

  ViewState<RatesView> get state => _state;
  String get base => _base;
  String get query => _query;
  bool get isRefreshing => _refreshing;
  DateTime now() => _clock();

  RatesSnapshot? get snapshot => switch (_state) {
        Ready(:final data) => data.snapshot,
        _ => null,
      };

  List<CurrencyRate> get visible => switch (_state) {
        Ready(:final data) => data.filter(_query),
        _ => const [],
      };

  /// Starts the first request once, after the current widget build.
  void ensureLoaded(String base) {
    if (_started && base == _base) return;
    _started = true;
    scheduleMicrotask(() => load(base: base));
  }

  /// Loads live rates. If the API fails, the last saved snapshot is shown.
  /// All error paths finish the loading state, so the screen cannot spin forever.
  Future<void> load({String? base}) async {
    if (_disposed) return;

    _started = true;
    if (base != null && base != _base) {
      _base = base;
      _state = const Loading();
    }

    final generation = ++_generation;
    if (_state is! Ready<RatesView>) _state = const Loading();
    _refreshing = true;
    _notify();

    ViewState<RatesView> next;
    ApiException? failure;

    try {
      final fresh = await _repository.fetchLatest(_base);
      if (fresh.rates.isEmpty) {
        next = const Empty();
      } else {
        next = Ready(RatesView(snapshot: fresh));
        // Cache writes are useful, but a storage failure must not hide fresh
        // network data or leave the page in a loading state.
        try {
          await _cache.save(fresh, _clock());
        } catch (_) {
          // The fresh response is still valid; continue without caching it.
        }
      }
    } catch (error) {
      final apiError = error is ApiException
          ? error
          : const BadResponseException('rates');

      CachedRates? cached;
      try {
        cached = await _cache.read(_base);
      } catch (_) {
        // A damaged/unavailable cache should lead to an error state, not a
        // permanently active progress indicator.
      }

      next = cached == null
          ? Failure(apiError)
          : Ready(
              RatesView(
                snapshot: cached.snapshot,
                isStale: true,
                cachedAt: cached.savedAt,
                lastError: apiError,
              ),
            );
    }

    // Ignore an older response if the user changed base currency or refreshed.
    if (generation != _generation || _disposed) return;
    _state = next;
    _refreshing = false;
    _notify();
  }

  void setQuery(String value) {
    if (value == _query) return;
    _query = value;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
