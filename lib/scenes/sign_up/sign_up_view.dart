import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import '../../shared/format.dart';
import '../../shared/session/user_session.dart';
import 'sign_up_result.dart';
import 'sign_up_view_model.dart';

/// "Criar conta" tab of the auth screen.
class SignUpView extends StatefulWidget {
  const SignUpView({required this.viewModel, super.key});

  final SignUpViewModel viewModel;

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final viewModel = widget.viewModel;
    final created = await viewModel.submit();
    if (created && mounted) viewModel.openHome(context);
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
            Text('Crie sua conta', style: theme.textTheme.titleLarge),
            const Gap.xs(),
            Text(
              'Leva menos de um minuto. Toda corrida é 100% elétrica.',
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
            const Gap.lg(),
            Text(
              'Como você vai usar o FastMob?',
              style: theme.textTheme.titleSmall,
            ),
            const Gap.sm(),
            SegmentedButton<UserRole>(
              key: const Key('signup_role'),
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: UserRole.passenger,
                  label: Text('Quero viajar'),
                  icon: Icon(Icons.hail_rounded),
                ),
                ButtonSegment(
                  value: UserRole.driver,
                  label: Text('Quero dirigir'),
                  icon: Icon(Icons.electric_car_outlined),
                ),
              ],
              selected: {viewModel.role},
              onSelectionChanged: (selection) =>
                  viewModel.onRoleChanged(selection.first),
            ),
            if (viewModel.role == UserRole.driver) ...[
              const Gap.xs(),
              Text(
                'Conta de motorista: cadastre seu carro elétrico, receba '
                'corridas e ganhe desconto nos eletropostos.',
                key: const Key('signup_driver_hint'),
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ],
            const Gap.lg(),
            AppTextField(
              key: const Key('signup_name'),
              label: 'Nome completo',
              prefixIcon: Icons.person_outline,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              errorText: viewModel.errorFor(SignUpField.name),
              onChanged: viewModel.onNameChanged,
            ),
            const Gap.md(),
            AppTextField(
              key: const Key('signup_email'),
              label: 'E-mail',
              hint: 'voce@exemplo.com',
              prefixIcon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              errorText: viewModel.errorFor(SignUpField.email),
              onChanged: viewModel.onEmailChanged,
            ),
            const Gap.md(),
            AppTextField(
              key: const Key('signup_phone'),
              label: 'Celular',
              hint: '(63) 99999-9999',
              prefixIcon: Icons.phone_iphone_outlined,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.telephoneNumberNational],
              inputFormatters: const [BrazilianPhoneFormatter()],
              errorText: viewModel.errorFor(SignUpField.phone),
              onChanged: viewModel.onPhoneChanged,
            ),
            const Gap.md(),
            PasswordField(
              key: const Key('signup_password'),
              label: 'Crie uma senha',
              showStrength: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              errorText: viewModel.errorFor(SignUpField.password),
              onChanged: viewModel.onPasswordChanged,
            ),
            const Gap.md(),
            _TermsCheckbox(
              accepted: viewModel.acceptedTerms,
              errorText: viewModel.errorFor(SignUpField.terms),
              onChanged: viewModel.onTermsChanged,
              onOpenTerms: () => viewModel.openTerms(context),
            ),
            if (viewModel.errorMessage case final message?) ...[
              const Gap.md(),
              Text(
                message,
                key: const Key('signup_error'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            const Gap.xl(),
            AppButton(
              key: const Key('signup_submit'),
              label: 'Criar conta',
              icon: Icons.bolt_rounded,
              isLoading: viewModel.isLoading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class _TermsCheckbox extends StatelessWidget {
  const _TermsCheckbox({
    required this.accepted,
    required this.errorText,
    required this.onChanged,
    required this.onOpenTerms,
  });

  final bool accepted;
  final String? errorText;
  final ValueChanged<bool> onChanged;
  final VoidCallback onOpenTerms;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Checkbox(
              key: const Key('signup_terms'),
              value: accepted,
              onChanged: (value) => onChanged(value ?? false),
            ),
            Expanded(
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Li e aceito os ', style: theme.textTheme.bodyMedium),
                  GestureDetector(
                    onTap: onOpenTerms,
                    child: Text(
                      'Termos de uso',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                        decorationColor: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.md),
            child: Text(
              errorText!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
      ],
    );
  }
}
