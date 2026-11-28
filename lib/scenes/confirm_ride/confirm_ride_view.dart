import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import '../../shared/format.dart';
import '../../shared/map/city_map.dart';
import '../../shared/rides/ride.dart';
import '../../shared/rides/ride_category_ui.dart';
import 'confirm_ride_view_model.dart';

class ConfirmRideView extends StatefulWidget {
  const ConfirmRideView({required this.viewModel, super.key});

  final ConfirmRideViewModel viewModel;

  @override
  State<ConfirmRideView> createState() => _ConfirmRideViewState();
}

class _ConfirmRideViewState extends State<ConfirmRideView> {
  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final viewModel = widget.viewModel;
    final requested = await viewModel.submit();
    if (requested && mounted) viewModel.openSearching(context);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final draft = viewModel.draft;
    final quote = draft.quote;
    final category = quote.category;
    final theme = Theme.of(context);
    final muted = context.semanticColors.muted;
    final scheme = theme.colorScheme;

    return AppScaffold(
      title: 'Confirmar corrida',
      padded: false,
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) => ListView(
          children: [
            SizedBox(
              height: 220,
              child: CityMap(
                origin: draft.origin.location,
                destination: draft.destination.location,
                interactive: false,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LocationTile(
                    kind: LocationKind.origin,
                    title: draft.origin.name,
                    subtitle: draft.origin.address,
                  ),
                  LocationTile(
                    title: draft.destination.name,
                    subtitle: draft.destination.address,
                  ),
                  const Divider(height: AppSpacing.xl),
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: scheme.primaryContainer,
                        child: Icon(category.icon, color: scheme.primary),
                      ),
                      const Gap.md(),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              category.label,
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              '${category.sampleVehicle} ou similar · '
                              'chega em ${formatEta(quote.etaSeconds)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      PriceText(
                        key: const Key('confirm_price'),
                        cents: quote.priceCents,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const Gap.sm(),
                  Text(
                    '${formatDistance(draft.estimate.distanceMeters)} · '
                    'cerca de ${formatEta(draft.estimate.durationSeconds)} '
                    'de viagem',
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                  const Gap.lg(),
                  ImpactCard(
                    key: const Key('confirm_impact'),
                    value:
                        '${formatCo2(quote.co2AvoidedGrams)} de CO₂ evitados',
                    description:
                        'Comparado a um veículo a combustão no mesmo trajeto.',
                  ),
                  const Gap.xl(),
                  Text('Pagamento', style: theme.textTheme.titleMedium),
                  const Gap.sm(),
                  SegmentedButton<PaymentMethod>(
                    key: const Key('confirm_payment'),
                    showSelectedIcon: false,
                    segments: [
                      for (final method in PaymentMethod.values)
                        ButtonSegment(
                          value: method,
                          label: Text(method.label),
                          icon: Icon(method.icon),
                        ),
                    ],
                    selected: {viewModel.paymentMethod},
                    onSelectionChanged: (selection) =>
                        viewModel.selectPaymentMethod(selection.first),
                  ),
                  if (viewModel.errorMessage case final message?) ...[
                    const Gap.md(),
                    Text(
                      message,
                      key: const Key('confirm_error'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      bottom: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ListenableBuilder(
            listenable: viewModel,
            builder: (context, _) => AppButton(
              key: const Key('confirm_submit'),
              label:
                  'Confirmar ${category.label} · '
                  '${PriceText.format(quote.priceCents)}',
              icon: Icons.bolt_rounded,
              isLoading: viewModel.isRequesting,
              onPressed: _submit,
            ),
          ),
        ),
      ),
    );
  }
}
