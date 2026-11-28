import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import 'login_view_model.dart';

/// "Entrar" tab of the auth screen: e-mail, password and a primary button.
///
/// Only the form; the orange header and the tabs come from `AuthView`.
class LoginView extends StatefulWidget {
  const LoginView({required this.viewModel, super.key});

  final LoginViewModel viewModel;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final viewModel = widget.viewModel;
    final loggedIn = await viewModel.submit();
    if (loggedIn && mounted) viewModel.openHome(context);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final theme = Theme.of(context);
    final muted = context.semanticColors.muted;

    return AutofillGroup(
      child: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Bem-vindo de volta', style: theme.textTheme.titleLarge),
            const Gap.xs(),
            Text(
              'Entre para pedir sua corrida elétrica.',
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
            const Gap.xl(),
            AppTextField(
              key: const Key('login_email'),
              label: 'E-mail',
              hint: 'voce@exemplo.com',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              prefixIcon: Icons.mail_outline,
              autofillHints: const [AutofillHints.email],
              onChanged: viewModel.onEmailChanged,
            ),
            const Gap.md(),
            PasswordField(
              key: const Key('login_password'),
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onChanged: viewModel.onPasswordChanged,
              onSubmitted: (_) => _submit(),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: AppButton.text(
                key: const Key('login_forgot'),
                label: 'Esqueci minha senha',
                onPressed: () => viewModel.openForgotPassword(context),
              ),
            ),
            if (viewModel.errorMessage case final message?) ...[
              Text(
                message,
                key: const Key('login_error'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
                textAlign: TextAlign.center,
              ),
              const Gap.md(),
            ],
            const Gap.sm(),
            AppButton(
              key: const Key('login_submit'),
              label: 'Entrar',
              isLoading: viewModel.isLoading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
