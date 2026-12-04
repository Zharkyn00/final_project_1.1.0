import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:finwise/core/config/env.dart';
import 'package:finwise/core/fake/fake_network.dart';
import 'package:finwise/core/ui/confirm.dart';
import 'package:finwise/features/auth/presentation/auth_notifier.dart';
import 'package:finwise/features/lessons/presentation/lessons_notifier.dart';
import 'package:finwise/features/rates/domain/rates_snapshot.dart';
import 'package:finwise/features/rates/presentation/rates_notifier.dart';
import 'package:finwise/features/settings/domain/app_settings.dart';
import 'package:finwise/features/settings/presentation/about_screen.dart';
import 'package:finwise/features/settings/presentation/settings_notifier.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final sure = await confirmAction(
      context,
      title: 'Sign out?',
      message: 'You will need your password to sign in again.',
      confirmLabel: 'Sign out',
    );
    if (sure && context.mounted) await context.read<AuthNotifier>().signOut();
  }

  Future<void> _resetLessons(BuildContext context) async {
    final sure = await confirmAction(
      context,
      title: 'Reset lesson progress?',
      message: 'All lessons will be marked as not done.',
      confirmLabel: 'Reset',
    );
    if (!sure || !context.mounted) return;
    await context.read<LessonsNotifier>().resetProgress();
    if (context.mounted) showMessage(context, 'Progress reset');
  }

  Future<void> _setBase(BuildContext context, String code) async {
    await context.read<SettingsNotifier>().setBaseCurrency(code);
    if (context.mounted) await context.read<RatesNotifier>().load(base: code);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsNotifier>().settings;
    final user = context.select((AuthNotifier a) => a.user);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(user?.displayName ?? 'Signed in'),
            subtitle: Text(user?.email ?? user?.username ?? ''),
          ),
          const Divider(),
          _ThemeTile(
            mode: settings.themeMode,
            onChanged: (m) => context.read<SettingsNotifier>().setThemeMode(m),
          ),
          _BaseCurrencyTile(
            value: settings.baseCurrency,
            onChanged: (c) => _setBase(context, c),
          ),
          const _FakeNetworkTile(),
          ListTile(
            leading: const Icon(Icons.restart_alt),
            title: const Text('Reset lesson progress'),
            onTap: () => _resetLessons(context),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
            ),
          ),
          const Divider(),
          ListTile(
            key: const Key('settings-sign-out'),
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => _signOut(context),
          ),
        ],
      ),
    );
  }
}

class _BaseCurrencyTile extends StatelessWidget {
  const _BaseCurrencyTile({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.currency_exchange),
      title: const Text('Base currency'),
      subtitle: const Text('Rates and goal totals are shown in it'),
      trailing: DropdownButton<String>(
        key: const Key('settings-base'),
        value: value,
        items: [
          for (final c in baseCurrencyChoices)
            DropdownMenuItem(value: c, child: Text(c)),
        ],
        onChanged: (c) {
          if (c != null) onChanged(c);
        },
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({required this.mode, required this.onChanged});

  final AppThemeMode mode;
  final ValueChanged<AppThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Theme'),
          const SizedBox(height: 8),
          SegmentedButton<AppThemeMode>(
            segments: const [
              ButtonSegment(value: AppThemeMode.system, label: Text('System')),
              ButtonSegment(value: AppThemeMode.light, label: Text('Light')),
              ButtonSegment(value: AppThemeMode.dark, label: Text('Dark')),
            ],
            selected: {mode},
            onSelectionChanged: (s) => onChanged(s.first),
          ),
        ],
      ),
    );
  }
}

/// Only in USE_FAKES mode: switch the fake network off to demo the offline
/// paths on the exam machine.
class _FakeNetworkTile extends StatelessWidget {
  const _FakeNetworkTile();

  @override
  Widget build(BuildContext context) {
    final env = context.watch<Env>();
    if (!env.useFakes) return const SizedBox.shrink();
    final network = context.watch<FakeNetwork>();
    return SwitchListTile(
      key: const Key('settings-offline'),
      secondary: const Icon(Icons.airplanemode_active),
      title: const Text('Simulate offline (fakes)'),
      subtitle: const Text('Every fake request fails with "no connection"'),
      value: network.offline,
      onChanged: (v) => network.offline = v,
    );
  }
}
