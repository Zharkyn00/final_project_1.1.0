import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:finwise/core/ui/confirm.dart';
import 'package:finwise/core/ui/state_views.dart';
import 'package:finwise/core/util/format.dart';
import 'package:finwise/features/rates/domain/rates_snapshot.dart';
import 'package:finwise/features/rates/presentation/rates_notifier.dart';

/// Detail of one currency: the rate both ways and a converter.
class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key, required this.code});

  final String code;

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final _amount = TextEditingController(text: '100');
  bool _toBase = true;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final amount = parseAmount(value ?? '');
    if (amount == null) return 'Enter a number';
    if (amount <= 0) return 'Must be more than zero';
    if (amount > 1e12) return 'That is too much money';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = context.select((RatesNotifier n) => n.snapshot);
    final base = context.select((RatesNotifier n) => n.base);
    return Scaffold(
      appBar: AppBar(title: Text('${widget.code} · ${currencyName(widget.code)}')),
      body: snapshot == null
          ? const EmptyView(
              icon: Icons.currency_exchange,
              title: 'No rates yet',
              message: 'Go back and load the rates first.',
            )
          : _body(context, snapshot, base),
    );
  }

  Widget _body(BuildContext context, RatesSnapshot snapshot, String base) {
    final from = _toBase ? widget.code : base;
    final to = _toBase ? base : widget.code;
    final amount = parseAmount(_amount.text);
    final result = (amount == null || _validate(_amount.text) != null)
        ? null
        : snapshot.convert(amount, from: from, to: to);
    final resultText = result == null ? '—' : formatMoney(result, to);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _RateCard(snapshot: snapshot, code: widget.code, base: base),
        const SizedBox(height: 16),
        TextFormField(
          key: const Key('converter-amount'),
          controller: _amount,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: 'Amount', suffixText: from),
          validator: _validate,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => setState(() => _toBase = !_toBase),
            icon: const Icon(Icons.swap_vert),
            label: Text('$from → $to'),
          ),
        ),
        Text(
          resultText,
          key: const Key('converter-result'),
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: result == null
              ? null
              : () => _copy('${_amount.text} $from = $resultText'),
          icon: const Icon(Icons.copy),
          label: const Text('Copy result'),
        ),
      ],
    );
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    showMessage(context, 'Copied: $text');
  }
}

class _RateCard extends StatelessWidget {
  const _RateCard({
    required this.snapshot,
    required this.code,
    required this.base,
  });

  final RatesSnapshot snapshot;
  final String code;
  final String base;

  @override
  Widget build(BuildContext context) {
    final oneInBase = snapshot.convert(1, from: code, to: base);
    final oneBaseIn = snapshot.convert(1, from: base, to: code);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              oneInBase == null ? '—' : '1 $code = ${formatRate(oneInBase)} $base',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(oneBaseIn == null ? '' : '1 $base = ${formatRate(oneBaseIn)} $code'),
            const SizedBox(height: 8),
            Text('Updated ${formatDateTime(snapshot.updatedAt)}'),
          ],
        ),
      ),
    );
  }
}
