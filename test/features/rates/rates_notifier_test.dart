import 'package:finwise/core/api/api_exception.dart';
import 'package:finwise/core/state/view_state.dart';
import 'package:finwise/core/storage/file_cache.dart';
import 'package:finwise/features/rates/data/file_rates_cache.dart';
import 'package:finwise/features/rates/domain/rates_snapshot.dart';
import 'package:finwise/features/rates/presentation/rates_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/stubs.dart';

void main() {
  final now = DateTime.utc(2026, 12, 2, 12);

  test('online: fresh data, saved to the cache', () async {
    final store = MemoryCacheStore();
    final notifier = RatesNotifier(FailingRatesRepository(null), FileRatesCache(store), clock: () => now);
    await notifier.load(base: 'KZT');
    final state = notifier.state as Ready<RatesView>;
    expect(state.data.isStale, isFalse);
    expect(store.files.containsKey('rates_KZT.json'), isTrue);
  });

  test('offline with a cache: stale data with the cache age', () async {
    final store = MemoryCacheStore();
    final repo = FailingRatesRepository(null);
    final first = RatesNotifier(repo, FileRatesCache(store), clock: () => now);
    await first.load(base: 'KZT');

    repo.error = const NoConnectionException();
    final later = now.add(const Duration(hours: 3));
    final second = RatesNotifier(repo, FileRatesCache(store), clock: () => later);
    await second.load(base: 'KZT');

    final state = second.state as Ready<RatesView>;
    expect(state.data.isStale, isTrue);
    expect(state.data.cachedAt, now);
    expect(state.data.lastError, isA<NoConnectionException>());
  });

  test('offline without a cache: Failure', () async {
    final notifier = RatesNotifier(
      FailingRatesRepository(const NoConnectionException()),
      FileRatesCache(MemoryCacheStore()),
    );
    await notifier.load(base: 'KZT');
    expect(notifier.state, isA<Failure<RatesView>>());
  });

  test('search filters by code or name without touching the snapshot', () async {
    final notifier = RatesNotifier(FailingRatesRepository(null), FileRatesCache(MemoryCacheStore()));
    await notifier.load(base: 'KZT');
    notifier.setQuery('euro');
    expect(notifier.visible.map((r) => r.code), ['EUR']);
    notifier.setQuery('');
    expect(notifier.visible.map((r) => r.code), ['USD', 'EUR']);
    expect(notifier.snapshot?.rates.length, 3);
  });

  test('convert goes through the base currency', () {
    final s = testSnapshot();
    expect(s.convert(1, from: 'USD', to: 'KZT'), closeTo(500, 1e-9));
    expect(s.convert(1, from: 'USD', to: 'GBP'), isNull);
  });
}
