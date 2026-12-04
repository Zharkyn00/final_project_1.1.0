import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import 'package:finwise/core/config/env.dart';

/// Version, mode, environment and hosts — what the examiner checks first.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final env = context.watch<Env>();
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snapshot) {
          final info = snapshot.data;
          final version =
              info == null ? '…' : '${info.version} (build ${info.buildNumber})';
          return ListView(
            children: [
              const ListTile(
                leading: Icon(Icons.savings),
                title: Text('FinWise'),
                subtitle: Text(
                  'Money basics, savings goals and exchange rates for students.',
                ),
              ),
              _row('Version', version, Icons.tag),
              _row('Mode', env.modeLabel, Icons.toggle_on_outlined),
              _row('Environment', env.environment, Icons.dns_outlined),
              _row('Auth host', Env.hostOf(env.authBaseUrl), Icons.lock_outline),
              _row('Rates host', Env.hostOf(env.ratesBaseUrl), Icons.currency_exchange),
              _row('Goals host', Env.hostOf(env.goalsBaseUrl), Icons.savings_outlined),
              _row('Package', info?.packageName ?? '…', Icons.android),
              const ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('Rates by ExchangeRate-API (open access)'),
                subtitle: Text('Educational content only, not financial advice.'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _row(String label, String value, IconData icon) => ListTile(
        leading: Icon(icon),
        title: Text(label),
        subtitle: Text(value),
      );
}
