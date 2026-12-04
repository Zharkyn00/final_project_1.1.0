import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:finwise/core/api/api_exception.dart';
import 'package:finwise/core/ui/confirm.dart';
import 'package:finwise/core/ui/error_text.dart';
import 'package:finwise/core/ui/state_views.dart';
import 'package:finwise/core/util/format.dart';
import 'package:finwise/features/goals/domain/goal_in_base.dart';
import 'package:finwise/features/goals/domain/savings_goal.dart';
import 'package:finwise/features/goals/presentation/goal_form_screen.dart';
import 'package:finwise/features/goals/presentation/goals_notifier.dart';
import 'package:finwise/features/rates/presentation/rates_notifier.dart';
import 'package:finwise/features/settings/presentation/settings_notifier.dart';

class GoalDetailScreen extends StatelessWidget {
  const GoalDetailScreen({super.key, required this.goalId});

  final String goalId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Goal')),
      body: GoalDetailView(
        goalId: goalId,
        onClosed: () => Navigator.of(context).maybePop(),
      ),
    );
  }
}

/// The detail body, used full-screen on phones and as the right pane on
/// tablets. It re-reads the goal from the server when opened.
class GoalDetailView extends StatefulWidget {
  const GoalDetailView({super.key, required this.goalId, required this.onClosed});

  final String goalId;

  /// Called after delete, or "Go back" on a 404.
  final VoidCallback onClosed;

  @override
  State<GoalDetailView> createState() => _GoalDetailViewState();
}

class _GoalDetailViewState extends State<GoalDetailView> {
  ApiException? _error;
  bool _refreshing = true;

  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
  }

  Future<void> _refresh() async {
    final error = await context.read<GoalsNotifier>().refreshOne(widget.goalId);
    if (!mounted) return;
    setState(() {
      _error = error;
      _refreshing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final goal = context.select((GoalsNotifier n) => n.byId(widget.goalId));
    final error = _error;
    if (goal == null) {
      if (_refreshing) return const LoadingView();
      return ErrorView(
        error: error ?? const NotFoundException(),
        onRetry: () {
          setState(() => _refreshing = true);
          unawaited(_refresh());
        },
        onBack: widget.onClosed,
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (error != null && error is! NotFoundException)
          StaleBanner(message: 'Could not refresh: ${describeApiError(error)}'),
        _GoalHeader(goal: goal),
        const SizedBox(height: 16),
        _GoalFacts(goal: goal),
        const SizedBox(height: 24),
        _GoalActions(goal: goal, onDeleted: widget.onClosed),
      ],
    );
  }
}

class _GoalHeader extends StatelessWidget {
  const _GoalHeader({required this.goal});

  final SavingsGoal goal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(goal.title, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 12),
        LinearProgressIndicator(value: goal.progress, minHeight: 10),
        const SizedBox(height: 8),
        Text(
          '${formatMoney(goal.savedAmount, goal.currency)} of '
          '${formatMoney(goal.targetAmount, goal.currency)} '
          '· ${(goal.progress * 100).round()}%',
          style: theme.textTheme.titleMedium,
        ),
        if (goal.isCompleted)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Chip(avatar: Icon(Icons.celebration), label: Text('Reached!')),
          ),
      ],
    );
  }
}

class _GoalFacts extends StatelessWidget {
  const _GoalFacts({required this.goal});

  final SavingsGoal goal;

  @override
  Widget build(BuildContext context) {
    final rates = context.select((RatesNotifier n) => n.snapshot);
    final base =
        context.select((SettingsNotifier n) => n.settings.baseCurrency);
    final joined = GoalInBase.compose(goal, rates, base);
    final today = DateTime.now();
    final days = goal.daysLeft(today);
    final monthly = goal.monthlyNeeded(today);
    final remainingInBase = joined.remainingInBase;
    final deadline = goal.deadline;
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.trending_up),
            title: Text('${formatMoney(goal.remaining, goal.currency)} left'),
            subtitle: Text(
              goal.currency == base
                  ? 'In your base currency'
                  : remainingInBase == null
                      ? 'No $base rate loaded yet'
                      : '≈ ${formatMoney(remainingInBase, base)} at today\'s rate',
              key: const Key('goal-in-base'),
            ),
          ),
          if (deadline != null)
            ListTile(
              leading: const Icon(Icons.event),
              title: Text('Deadline ${formatDate(deadline)}'),
              subtitle: Text(
                (days ?? 0) < 0
                    ? 'Overdue by ${-(days ?? 0)} days'
                    : '$days days left'
                        '${monthly == null ? '' : ' · save ${formatMoney(monthly, goal.currency)} a month'}',
              ),
            ),
          if (goal.note case final note?)
            ListTile(leading: const Icon(Icons.notes), title: Text(note)),
        ],
      ),
    );
  }
}

class _GoalActions extends StatelessWidget {
  const _GoalActions({required this.goal, required this.onDeleted});

  final SavingsGoal goal;
  final VoidCallback onDeleted;

  Future<void> _addMoney(BuildContext context) async {
    final amount = await showDialog<double>(
      context: context,
      builder: (_) => _AddMoneyDialog(currency: goal.currency),
    );
    if (amount == null || !context.mounted) return;
    final (_, error) =
        await context.read<GoalsNotifier>().addMoney(goal.id, amount);
    if (!context.mounted) return;
    showMessage(
      context,
      error == null
          ? 'Added ${formatMoney(amount, goal.currency)}'
          : describeApiError(error),
    );
  }

  Future<void> _edit(BuildContext context) => Navigator.of(context).push(
        MaterialPageRoute<SavingsGoal>(
          builder: (_) => GoalFormScreen(initial: goal),
        ),
      );

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: goal.shareText(formatMoney)));
    if (context.mounted) showMessage(context, 'Copied to the clipboard');
  }

  Future<void> _delete(BuildContext context) async {
    final sure = await confirmAction(
      context,
      title: 'Delete "${goal.title}"?',
      message: 'The goal and its progress will be removed. This cannot be undone.',
    );
    if (!sure || !context.mounted) return;
    final error = await context.read<GoalsNotifier>().delete(goal.id);
    if (!context.mounted) return;
    if (error == null) {
      showMessage(context, 'Goal deleted');
      onDeleted();
    } else {
      showMessage(context, describeApiError(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select((GoalsNotifier n) => n.isBusy);
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        FilledButton.icon(
          key: const Key('goal-add-money'),
          onPressed: busy || goal.isCompleted ? null : () => _addMoney(context),
          icon: const Icon(Icons.add),
          label: const Text('Add money'),
        ),
        OutlinedButton.icon(
          onPressed: busy ? null : () => _edit(context),
          icon: const Icon(Icons.edit),
          label: const Text('Edit'),
        ),
        OutlinedButton.icon(
          onPressed: () => _copy(context),
          icon: const Icon(Icons.copy),
          label: const Text('Copy as text'),
        ),
        OutlinedButton.icon(
          key: const Key('goal-delete'),
          onPressed: busy ? null : () => _delete(context),
          icon: const Icon(Icons.delete_outline),
          label: const Text('Delete'),
        ),
      ],
    );
  }
}

class _AddMoneyDialog extends StatefulWidget {
  const _AddMoneyDialog({required this.currency});

  final String currency;

  @override
  State<_AddMoneyDialog> createState() => _AddMoneyDialogState();
}

class _AddMoneyDialogState extends State<_AddMoneyDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(parseAmount(_amount.text));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add money'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _amount,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Amount',
            suffixText: widget.currency,
          ),
          validator: (value) {
            final amount = parseAmount(value ?? '');
            if (amount == null) return 'Enter a number';
            if (amount <= 0) return 'Must be more than zero';
            return null;
          },
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }
}
