import 'package:flutter/material.dart';

import 'package:finwise/features/goals/presentation/goals_screen.dart';
import 'package:finwise/features/lessons/presentation/lessons_screen.dart';
import 'package:finwise/features/rates/presentation/rates_screen.dart';
import 'package:finwise/features/settings/presentation/settings_screen.dart';

/// Bottom navigation on phones, a navigation rail from 600 px.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _tabs = [
    (Icons.school_outlined, Icons.school, 'Learn'),
    (Icons.currency_exchange_outlined, Icons.currency_exchange, 'Rates'),
    (Icons.savings_outlined, Icons.savings, 'Goals'),
    (Icons.settings_outlined, Icons.settings, 'Settings'),
  ];

  void _select(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final body = IndexedStack(
      index: _index,
      children: const [
        LessonsScreen(),
        RatesScreen(),
        GoalsScreen(),
        SettingsScreen(),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth >= 600
          ? Scaffold(
              body: Row(
                children: [
                  SafeArea(child: _rail()),
                  const VerticalDivider(width: 1),
                  Expanded(child: body),
                ],
              ),
            )
          : Scaffold(body: body, bottomNavigationBar: _bar()),
    );
  }

  Widget _rail() => NavigationRail(
        selectedIndex: _index,
        onDestinationSelected: _select,
        labelType: NavigationRailLabelType.all,
        destinations: [
          for (final (icon, selected, label) in _tabs)
            NavigationRailDestination(
              icon: Icon(icon),
              selectedIcon: Icon(selected),
              label: Text(label),
            ),
        ],
      );

  Widget _bar() => NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: [
          for (final (icon, selected, label) in _tabs)
            NavigationDestination(
              icon: Icon(icon),
              selectedIcon: Icon(selected),
              label: label,
            ),
        ],
      );
}
