import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:finwise/core/ui/confirm.dart';
import 'package:finwise/core/ui/error_text.dart';
import 'package:finwise/core/util/format.dart';
import 'package:finwise/features/goals/domain/savings_goal.dart';
import 'package:finwise/features/goals/presentation/goals_notifier.dart';

/// Create or edit. Pops with the saved goal.
class GoalFormScreen extends StatefulWidget {
  const GoalFormScreen({super.key, this.initial});

  final SavingsGoal? initial;

  @override
  State<GoalFormScreen> createState() => _GoalFormScreenState();
}

class _GoalFormScreenState extends State<GoalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _savedKey = GlobalKey<FormFieldState<String>>();
  late final TextEditingController _title;
  late final TextEditingController _target;
  late final TextEditingController _saved;
  late final TextEditingController _note;
  late String _currency;
  DateTime? _deadline;
  String? _deadlineError;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final g = widget.initial;
    _title = TextEditingController(text: g?.title ?? '');
    _target = TextEditingController(text: g == null ? '' : _plain(g.targetAmount));
    _saved = TextEditingController(text: g == null ? '0' : _plain(g.savedAmount));
    _note = TextEditingController(text: g?.note ?? '');
    _currency = g?.currency ?? goalCurrencies.first;
    _deadline = g?.deadline;
  }

  static String _plain(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  @override
  void dispose() {
    _title.dispose();
    _target.dispose();
    _saved.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final current = _deadline;
    // An old goal may have a past deadline; the picker needs a date it allows.
    final initial = current != null && current.isAfter(now)
        ? current
        : now.add(const Duration(days: 30));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now,
      lastDate: DateTime(now.year + 10),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _deadline = picked;
      _deadlineError = GoalValidators.deadline(picked, DateTime.now());
    });
  }

  Future<void> _submit() async {
    final deadlineError = GoalValidators.deadline(_deadline, DateTime.now());
    setState(() => _deadlineError = deadlineError);
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid || deadlineError != null) return;
    final note = _note.text.trim();
    final goal = SavingsGoal(
      id: widget.initial?.id ?? '',
      title: _title.text.trim(),
      targetAmount: GoalValidators.parse(_target.text),
      savedAmount: GoalValidators.parse(_saved.text),
      currency: _currency,
      deadline: _deadline,
      note: note.isEmpty ? null : note,
    );
    final (saved, error) = await context.read<GoalsNotifier>().save(goal);
    if (!mounted) return;
    if (error != null) {
      showMessage(context, describeApiError(error));
    } else if (saved != null) {
      Navigator.of(context).pop(saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select((GoalsNotifier n) => n.isBusy);
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit goal' : 'New goal')),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              key: const Key('goal-title'),
              controller: _title,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'What are you saving for?'),
              validator: GoalValidators.title,
            ),
            const SizedBox(height: 16),
            _amountRow(),
            const SizedBox(height: 16),
            _CurrencyPicker(
              value: _currency,
              onChanged: (c) => setState(() => _currency = c),
            ),
            const SizedBox(height: 16),
            _DeadlineField(
              deadline: _deadline,
              error: _deadlineError,
              onPick: _pickDeadline,
              onClear: () => setState(() {
                _deadline = null;
                _deadlineError = null;
              }),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _note,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Note (optional)'),
              validator: GoalValidators.note,
            ),
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('goal-save'),
              onPressed: busy ? null : _submit,
              child: Text(busy ? 'Saving…' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

  /// Target and saved: changing the target re-checks the saved field.
  Widget _amountRow() {
    return Column(
      children: [
        TextFormField(
          key: const Key('goal-target'),
          controller: _target,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: 'Target', suffixText: _currency),
          validator: GoalValidators.target,
          onChanged: (_) => _savedKey.currentState?.validate(),
        ),
        const SizedBox(height: 16),
        TextFormField(
          key: _savedKey,
          controller: _saved,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Already saved',
            suffixText: _currency,
          ),
          validator: (value) => GoalValidators.saved(value, _target.text),
        ),
      ],
    );
  }
}

class _CurrencyPicker extends StatelessWidget {
  const _CurrencyPicker({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: const InputDecoration(labelText: 'Currency'),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          isExpanded: true,
          items: [
            for (final c in goalCurrencies)
              DropdownMenuItem(value: c, child: Text(c)),
          ],
          onChanged: (c) {
            if (c != null) onChanged(c);
          },
        ),
      ),
    );
  }
}

class _DeadlineField extends StatelessWidget {
  const _DeadlineField({
    required this.deadline,
    required this.error,
    required this.onPick,
    required this.onClear,
  });

  final DateTime? deadline;
  final String? error;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final d = deadline;
    return InkWell(
      onTap: onPick,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Deadline (optional)',
          errorText: error,
          suffixIcon: d == null
              ? const Icon(Icons.event)
              : IconButton(
                  tooltip: 'Remove deadline',
                  icon: const Icon(Icons.clear),
                  onPressed: onClear,
                ),
        ),
        child: Text(d == null ? 'No deadline' : formatDate(d)),
      ),
    );
  }
}
