import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../shared/format.dart';
import '../../shared/rides/ride_category_ui.dart';
import 'rate_ride_view_model.dart';

class RateRideView extends StatefulWidget {
  const RateRideView({required this.viewModel, super.key});

  final RateRideViewModel viewModel;

  @override
  State<RateRideView> createState() => _RateRideViewState();
}

class _RateRideViewState extends State<RateRideView> {
  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final viewModel = widget.viewModel;
    final sent = await viewModel.submit();
    if (sent && mounted) viewModel.leave(context);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final ride = viewModel.ride;
    final driver = ride.driver;
    final theme = Theme.of(context);
    final muted = context.semanticColors.muted;

    // Leaving only through "Enviar avaliação" or "Pular".
    return PopScope(
      canPop: false,
      child: AppScaffold(
        title: 'Avaliar corrida',
        body: ListenableBuilder(
          listenable: viewModel,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: StatusChip(
                  label: 'Corrida concluída',
                  tone: StatusTone.success,
                  icon: Icons.check_circle_outline,
                ),
              ),
              const Gap.lg(),
              if (driver != null) ...[
                Center(child: AppAvatar(name: driver.name, size: 72)),
                const Gap.md(),
                Text(
                  'Como foi a corrida com ${driver.name}?',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
                const Gap.xs(),
                Text(
                  driver.vehicle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                ),
              ] else
                Text(
                  'Como foi a sua corrida?',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
              const Gap.lg(),
              Center(
                child: StarRating(
                  key: const Key('rate_stars'),
                  value: viewModel.stars,
                  onChanged: viewModel.isSending ? null : viewModel.setStars,
                ),
              ),
              const Gap.lg(),
              AppTextField(
                key: const Key('rate_comment'),
                label: 'Comentário (opcional)',
                hint: 'Conte o que achou da viagem',
                maxLines: 3,
                enabled: !viewModel.isSending,
                textCapitalization: TextCapitalization.sentences,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    RateRideViewModel.maxCommentLength,
                  ),
                ],
                helperText:
                    '${viewModel.commentLength}/'
                    '${RateRideViewModel.maxCommentLength}',
                onChanged: viewModel.setComment,
              ),
              const Gap.lg(),
              Row(
                key: const Key('rate_summary'),
                children: [
                  Icon(ride.paymentMethod.icon, color: muted),
                  const Gap.sm(),
                  Expanded(
                    child: Text(
                      'Pago com ${ride.paymentMethod.label}',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  PriceText(
                    cents: ride.priceCents,
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
              const Gap.md(),
              ImpactCard(
                key: const Key('rate_impact'),
                value: '${formatCo2(ride.co2AvoidedGrams)} de CO₂ evitados',
                description: 'Obrigado por escolher a mobilidade elétrica.',
              ),
              if (viewModel.errorMessage case final message?) ...[
                const Gap.md(),
                Text(
                  message,
                  key: const Key('rate_error'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
        ),
        bottom: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ListenableBuilder(
              listenable: viewModel,
              builder: (context, _) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppButton(
                    key: const Key('rate_submit'),
                    label: 'Enviar avaliação',
                    icon: Icons.star_rounded,
                    isLoading: viewModel.isSending,
                    onPressed: viewModel.canSubmit ? _submit : null,
                  ),
                  const Gap.sm(),
                  AppButton.text(
                    key: const Key('rate_skip'),
                    label: 'Pular',
                    onPressed: viewModel.isSending
                        ? null
                        : () => viewModel.leave(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
