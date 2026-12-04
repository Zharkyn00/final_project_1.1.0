import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:finwise/core/state/view_state.dart';
import 'package:finwise/core/ui/error_text.dart';
import 'package:finwise/core/ui/state_views.dart';
import 'package:finwise/core/util/format.dart';
import 'package:finwise/features/goals/domain/goal_in_base.dart';
import 'package:finwise/features/goals/domain/savings_goal.dart';
import 'package:finwise/features/goals/presentation/goal_detail_screen.dart';
import 'package:finwise/features/goals/presentation/goal_form_screen.dart';
import 'package:finwise/features/goals/presentation/goals_notifier.dart';
import 'package:finwise/features/rates/presentation/rates_notifier.dart';
import 'package:finwise/features/settings/presentation/settings_notifier.dart';

/// Phone: a list that pushes the detail. From 600 px: list and detail side
/// by side.
class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    context.read<GoalsNotifier>().ensureLoaded();
  }

  Future<void> _openForm() async {
    final created = await Navigator.of(context).push<SavingsGoal>(
      MaterialPageRoute(builder: (_) => const GoalFormScreen()),
    );
    if (created != null && mounted) setState(() => _selectedId = created.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Savings goals')),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('goals-add'),
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('New goal'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 600) {
            return GoalsList(
              onOpen: (goal) => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => GoalDetailScreen(goalId: goal.id),
                ),
              ),
              onCreate: _openForm,
            );
          }
          final selected = _selectedId;
          return Row(
            children: [
              SizedBox(
                width: 360,
                child: GoalsList(
                  selectedId: selected,
                  onOpen: (goal) => setState(() => _selectedId = goal.id),
                  onCreate: _openForm,
                ),
              ),
              const VerticalDivider(width: 1),
              Expanded(
                child: selected == null
                    ? const EmptyView(
                        icon: Icons.touch_app_outlined,
                        title: 'Pick a goal',
                        message: 'Its details appear here.',
                      )
                    : GoalDetailView(
                        key: ValueKey(selected),
                        goalId: selected,
                        onClosed: () => setState(() => _selectedId = null),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class GoalsList extends StatelessWidget {
  const GoalsList({
    super.key,
    required this.onOpen,
    required this.onCreate,
    this.selectedId,
  });

  final ValueChanged<SavingsGoal> onOpen;
  final VoidCallback onCreate;
  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    final state = context.select((GoalsNotifier n) => n.state);
    Future<void> reload() => context.read<GoalsNotifier>().load();
    return switch (state) {
      Loading() => const LoadingView(label: 'Loading goals…'),
      Empty() => EmptyView(
          icon: Icons.savings_outlined,
          title: 'No goals yet',
          message: 'A goal with a number and a date is easier to reach.',
          actionLabel: 'Create your first goal',
          onAction: onCreate,
        ),
      Failure(:final error) => ErrorView(error: error, onRetry: reload),
      Ready(:final data) => RefreshIndicator(
          onRefresh: reload,
          child: _PagedList(
            goals: data,
            selectedId: selectedId,
            onOpen: onOpen,
          ),
        ),
    };
  }
}

class _PagedList extends StatelessWidget {
  const _PagedList({
    required this.goals,
    required this.onOpen,
    this.selectedId,
  });

  final List<SavingsGoal> goals;
  final ValueChanged<SavingsGoal> onOpen;
  final String? selectedId;

  bool _onScroll(BuildContext context, ScrollNotification n) {
    if (n.metrics.extentAfter < 300) {
      context.read<GoalsNotifier>().loadMore();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (n) => _onScroll(context, n),
      child: ListView.builder(
        key: const Key('goals-list'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 88),
        itemCount: goals.length + 2,
        itemBuilder: (context, i) {
          if (i == 0) return const _SummaryCard();
          if (i == goals.length + 1) return const _ListFooter();
          final goal = goals[i - 1];
          return GoalTile(
            goal: goal,
            selected: goal.id == selectedId,
            onTap: () => onOpen(goal),
          );
        },
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard();

  @override
  Widget build(BuildContext context) {
    final goals = context.select((GoalsNotifier n) => n.items);
    final rates = context.select((RatesNotifier n) => n.snapshot);
    final base =
        context.select((SettingsNotifier n) => n.settings.baseCurrency);
    final summary = GoalsSummary.of(goals, rates, base);
    return Card(
      margin: const EdgeInsets.all(12),
      child: ListTile(
        key: const Key('goals-summary'),
        leading: const Icon(Icons.flag_outlined),
        title: Text('${summary.completed} of ${summary.total} goals reached'),
        subtitle: Text(
          '≈ ${formatMoney(summary.remainingInBase, base)} still to save'
          '${summary.unconverted > 0 ? ' (+${summary.unconverted} without a rate)' : ''}',
        ),
      ),
    );
  }
}

class _ListFooter extends StatelessWidget {
  const _ListFooter();

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<GoalsNotifier>();
    final error = notifier.loadMoreError;
    if (notifier.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (error != null) {
      return ListTile(
        leading: const Icon(Icons.error_outline),
        title: Text(describeApiError(error)),
        trailing: TextButton(
          onPressed: notifier.loadMore,
          child: const Text('Retry'),
        ),
      );
    }
    if (!notifier.hasMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: Text('That is all your goals.')),
      );
    }
    return const SizedBox(height: 48);
  }
}

class GoalTile extends StatelessWidget {
  const GoalTile({
    super.key,
    required this.goal,
    required this.onTap,
    this.selected = false,
  });

  final SavingsGoal goal;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      selected: selected,
      onTap: onTap,
      leading: CircleAvatar(
        child: Icon(goal.isCompleted ? Icons.check : Icons.savings_outlined),
      ),
      title: Text(goal.title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          LinearProgressIndicator(value: goal.progress),
          const SizedBox(height: 4),
          Text(
            '${formatMoney(goal.savedAmount, goal.currency)} of '
            '${formatMoney(goal.targetAmount, goal.currency)}',
          ),
        ],
      ),
    );
  }
}
