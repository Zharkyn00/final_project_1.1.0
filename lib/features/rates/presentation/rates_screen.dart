import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:finwise/core/state/view_state.dart';
import 'package:finwise/core/ui/state_views.dart';
import 'package:finwise/core/util/format.dart';
import 'package:finwise/features/rates/domain/rates_snapshot.dart';
import 'package:finwise/features/rates/presentation/converter_screen.dart';
import 'package:finwise/features/rates/presentation/rates_notifier.dart';
import 'package:finwise/features/settings/presentation/settings_notifier.dart';

class RatesScreen extends StatefulWidget {
  const RatesScreen({super.key});

  @override
  State<RatesScreen> createState() => _RatesScreenState();
}

class _RatesScreenState extends State<RatesScreen> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    final base = context.read<SettingsNotifier>().settings.baseCurrency;
    context.read<RatesNotifier>().ensureLoaded(base);
    _search.text = context.read<RatesNotifier>().query;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _search.clear();
    context.read<RatesNotifier>().setQuery('');
  }

  @override
  Widget build(BuildContext context) {
    final base = context.select((RatesNotifier n) => n.base);
    final refreshing = context.select((RatesNotifier n) => n.isRefreshing);
    return Scaffold(
      appBar: AppBar(
        title: Text('Exchange rates · $base'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed:
                refreshing ? null : () => context.read<RatesNotifier>().load(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          const _StaleBannerSlot(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              key: const Key('rates-search'),
              controller: _search,
              onChanged: (value) =>
                  context.read<RatesNotifier>().setQuery(value),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search a currency (USD, euro…)',
              ),
            ),
          ),
          Expanded(child: _RatesBody(onClearSearch: _clearSearch)),
        ],
      ),
    );
  }
}

class _StaleBannerSlot extends StatelessWidget {
  const _StaleBannerSlot();

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<RatesNotifier>();
    if (notifier.state case Ready(:final data) when data.isStale) {
      final cachedAt = data.cachedAt;
      final age = cachedAt == null
          ? 'earlier'
          : formatAge(notifier.now().difference(cachedAt));
      return StaleBanner(
        key: const Key('rates-stale'),
        message: 'Offline — showing rates saved $age.',
        onRetry: notifier.load,
      );
    }
    return const SizedBox.shrink();
  }
}

class _RatesBody extends StatelessWidget {
  const _RatesBody({required this.onClearSearch});

  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<RatesNotifier>();
    return switch (notifier.state) {
      Loading() => const LoadingView(label: 'Loading rates…'),
      Empty() => EmptyView(
          title: 'No rates',
          message: 'The server returned an empty list.',
          actionLabel: 'Reload',
          onAction: notifier.load,
        ),
      Failure(:final error) => ErrorView(error: error, onRetry: notifier.load),
      Ready() => notifier.visible.isEmpty
          ? EmptyView(
              icon: Icons.search_off,
              title: 'Nothing matches "${notifier.query}"',
              actionLabel: 'Clear search',
              onAction: onClearSearch,
            )
          : RefreshIndicator(
              onRefresh: notifier.load,
              child: _AdaptiveRates(rates: notifier.visible, base: notifier.base),
            ),
    };
  }
}

/// A list on phones, a grid of cards from 600 px.
class _AdaptiveRates extends StatelessWidget {
  const _AdaptiveRates({required this.rates, required this.base});

  final List<CurrencyRate> rates;
  final String base;

  void _open(BuildContext context, CurrencyRate rate) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ConverterScreen(code: rate.code),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 280,
              mainAxisExtent: 120,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: rates.length,
            itemBuilder: (context, i) => Card(
              child: InkWell(
                onTap: () => _open(context, rates[i]),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: _RateText(rate: rates[i], base: base),
                ),
              ),
            ),
          );
        }
        return ListView.separated(
          itemCount: rates.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, i) => ListTile(
            leading: CircleAvatar(
              child: Text(rates[i].code.substring(0, 1)),
            ),
            title: Text('${rates[i].code} · ${rates[i].name}'),
            subtitle: Text(
              '1 ${rates[i].code} = ${formatRate(rates[i].inBase)} $base',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(context, rates[i]),
          ),
        );
      },
    );
  }
}

class _RateText extends StatelessWidget {
  const _RateText({required this.rate, required this.base});

  final CurrencyRate rate;
  final String base;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(rate.code, style: theme.textTheme.titleLarge),
        Text(rate.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        Text(
          '1 ${rate.code} = ${formatRate(rate.inBase)} $base',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
