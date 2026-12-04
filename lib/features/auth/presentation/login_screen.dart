import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:finwise/core/config/env.dart';
import 'package:finwise/core/ui/error_text.dart';
import 'package:finwise/features/auth/domain/user.dart';
import 'package:finwise/features/auth/presentation/auth_notifier.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    await context.read<AuthNotifier>().signIn(_username.text, _password.text);
  }

  void _fillDemo() {
    final fakes = context.read<Env>().useFakes;
    _username.text =
        fakes ? DemoCredentials.fakeUsername : DemoCredentials.realUsername;
    _password.text =
        fakes ? DemoCredentials.fakePassword : DemoCredentials.realPassword;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _LoginHeader(),
                    if (auth.sessionExpired) const _ExpiredNote(),
                    const SizedBox(height: 24),
                    _fields(auth.isSubmitting),
                    if (auth.error case final error?) ...[
                      const SizedBox(height: 12),
                      Text(
                        describeApiError(error),
                        key: const Key('login-error'),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      key: const Key('login-submit'),
                      onPressed: auth.isSubmitting ? null : _submit,
                      child: auth.isSubmitting
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Sign in'),
                    ),
                    TextButton(
                      onPressed: auth.isSubmitting ? null : _fillDemo,
                      child: const Text('Use the demo account'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fields(bool busy) {
    return Column(
      children: [
        TextFormField(
          key: const Key('login-username'),
          controller: _username,
          enabled: !busy,
          autofillHints: const [AutofillHints.username],
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'Username'),
          validator: LoginValidators.username,
        ),
        const SizedBox(height: 16),
        TextFormField(
          key: const Key('login-password'),
          controller: _password,
          enabled: !busy,
          obscureText: _obscure,
          autofillHints: const [AutofillHints.password],
          onFieldSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: 'Password',
            suffixIcon: IconButton(
              tooltip: _obscure ? 'Show password' : 'Hide password',
              icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
          ),
          validator: LoginValidators.password,
        ),
      ],
    );
  }
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(Icons.savings, size: 64, color: theme.colorScheme.primary),
        const SizedBox(height: 12),
        Text('FinWise', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 4),
        const Text(
          'Learn money basics. Save for what matters.',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _ExpiredNote extends StatelessWidget {
  const _ExpiredNote();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Card(
        color: scheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            'Your session expired. Please sign in again.',
            style: TextStyle(color: scheme.onErrorContainer),
          ),
        ),
      ),
    );
  }
}
