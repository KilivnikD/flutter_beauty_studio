import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/app_strings.dart';
import '../shared/widgets.dart';
import 'auth_controller.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.strings;
    final state = ref.watch(authControllerProvider);
    final notifier = ref.read(authControllerProvider.notifier);
    return _AuthFrame(
      title: strings.loginTitle,
      subtitle: strings.loginSubtitle,
      child: AutofillGroup(
        child: Column(
          children: [
            MessageBanner(error: state.errorMessage),
            const SizedBox(height: 8),
            TextField(
              decoration: InputDecoration(
                labelText: strings.emailLabel,
                hintText: 'you@example.com',
              ),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [
                AutofillHints.username,
                AutofillHints.email
              ],
              autocorrect: false,
              enableSuggestions: false,
              onChanged: notifier.updateEmail,
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                labelText: strings.passwordLabel,
                hintText: strings.enterPasswordHint,
              ),
              obscureText: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              autocorrect: false,
              enableSuggestions: false,
              onChanged: notifier.updatePassword,
              onSubmitted: (_) => notifier.login(),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: state.isLoading ? null : notifier.login,
              child: Text(state.isLoading ? strings.loggingIn : strings.login),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => context.go('/register'),
              child: Text(strings.createAccount),
            ),
          ],
        ),
      ),
    );
  }
}

class RegisterScreen extends ConsumerWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.strings;
    final state = ref.watch(authControllerProvider);
    final notifier = ref.read(authControllerProvider.notifier);
    return _AuthFrame(
      title: strings.registerTitle,
      subtitle: strings.registerSubtitle,
      child: AutofillGroup(
        child: Column(
          children: [
            MessageBanner(error: state.errorMessage),
            const SizedBox(height: 8),
            TextField(
              decoration: InputDecoration(
                labelText: strings.fullNameLabel,
                hintText: strings.fullNameHint,
              ),
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              onChanged: notifier.updateFullName,
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                labelText: strings.phoneLabel,
                hintText: '+7 999 123-45-67',
              ),
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.telephoneNumber],
              onChanged: notifier.updatePhone,
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                labelText: strings.emailLabel,
                hintText: 'you@example.com',
              ),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [
                AutofillHints.username,
                AutofillHints.email
              ],
              autocorrect: false,
              enableSuggestions: false,
              onChanged: notifier.updateEmail,
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                labelText: strings.passwordLabel,
                hintText: strings.newPasswordHint,
              ),
              obscureText: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              autocorrect: false,
              enableSuggestions: false,
              onChanged: notifier.updatePassword,
              onSubmitted: (_) => notifier.register(),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: state.isLoading ? null : notifier.register,
              child: Text(state.isLoading ? strings.registering : strings.register),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => context.go('/login'),
              child: Text(strings.alreadyHaveAccount),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthFrame extends StatelessWidget {
  const _AuthFrame({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF8F1E8), Color(0xFFF0DCCB)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -50,
              right: -30,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.28),
                ),
              ),
            ),
            Positioned(
              bottom: -30,
              left: -20,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.12),
                ),
              ),
            ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: SectionCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text('Beauty Studio'),
                        ),
                        const SizedBox(height: 18),
                        Text(title, style: theme.textTheme.headlineMedium),
                        const SizedBox(height: 8),
                        Text(subtitle),
                        const SizedBox(height: 20),
                        child,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
