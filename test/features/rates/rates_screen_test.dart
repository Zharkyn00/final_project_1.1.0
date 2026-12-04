import 'package:finwise/app/app.dart';
import 'package:finwise/app/dependencies.dart';
import 'package:finwise/core/api/api_exception.dart';
import 'package:finwise/core/storage/file_cache.dart';
import 'package:finwise/features/rates/data/file_rates_cache.dart';
import 'package:finwise/features/rates/presentation/rates_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/stubs.dart';

void main() {
  testWidgets('offline with a cache shows the stale banner and the list', (tester) async {
    final cache = FileRatesCache(MemoryCacheStore());
    await cache.save(testSnapshot(), DateTime.now().subtract(const Duration(hours: 2)));
    final deps = AppDependencies.inMemory(
      rates: FailingRatesRepository(const NoConnectionException()),
      ratesCache: cache,
    );

    await tester.pumpWidget(
      AppProviders(deps: deps, child: const MaterialApp(home: RatesScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('rates-stale')), findsOneWidget);
    expect(find.textContaining('2 h ago'), findsOneWidget);
    expect(find.textContaining('USD'), findsWidgets);
  });

  testWidgets('a search with no match offers to clear it', (tester) async {
    final deps = AppDependencies.inMemory(rates: FailingRatesRepository(null));
    await tester.pumpWidget(
      AppProviders(deps: deps, child: const MaterialApp(home: RatesScreen())),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('rates-search')), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Clear search'), findsOneWidget);

    await tester.tap(find.text('Clear search'));
    await tester.pumpAndSettle();
    expect(find.textContaining('EUR'), findsWidgets);
  });
}
