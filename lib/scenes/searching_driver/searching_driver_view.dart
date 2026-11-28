import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import '../../shared/format.dart';
import '../../shared/map/city_map.dart';
import 'searching_driver_view_model.dart';

class SearchingDriverView extends StatefulWidget {
  const SearchingDriverView({required this.viewModel, super.key});

  final SearchingDriverViewModel viewModel;

  @override
  State<SearchingDriverView> createState() => _SearchingDriverViewState();
}

class _SearchingDriverViewState extends State<SearchingDriverView> {
  @override
  void initState() {
    super.initState();
    widget.viewModel
      ..addListener(_openRatingWhenCompleted)
      ..start();
  }

  @override
  void dispose() {
    widget.viewModel
      ..removeListener(_openRatingWhenCompleted)
      ..dispose();
    super.dispose();
  }

  void _openRatingWhenCompleted() {
    if (mounted && widget.viewModel.isCompleted) {
      widget.viewModel.openRating(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final height = MediaQuery.sizeOf(context).height;

    // Leaving only through "Cancelar corrida" or the end of the trip, so the
    // ride is never orphaned.
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: ListenableBuilder(
          listenable: viewModel,
          builder: (context, _) {
            final ride = viewModel.ride;
            return Stack(
              children: [
                Positioned.fill(
                  child: CityMap(
                    origin: ride.origin.location,
                    destination: ride.destination.location,
                    pulseOrigin: viewModel.isSearching,
                    padding: EdgeInsets.only(
                      top: MediaQuery.paddingOf(context).top,
                      bottom: height * 0.45,
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: BottomPanel(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: height * 0.7),
                      child: SingleChildScrollView(
                        child: viewModel.isInProgress || viewModel.isCompleted
                            ? _InTrip(viewModel: viewModel)
                            : viewModel.hasDriver
                            ? _DriverFound(viewModel: viewModel)
                            : _Searching(viewModel: viewModel),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Searching extends StatelessWidget {
  const _Searching({required this.viewModel});

  final SearchingDriverViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = context.semanticColors.muted;
    final ride = viewModel.ride;

    return Column(
      key: const Key('searching_panel'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: StatusChip(label: 'Procurando motorista', icon: Icons.search),
        ),
        const Gap.md(),
        Text(
          'Buscando o ${ride.category.label} mais próximo',
          style: theme.textTheme.titleLarge,
        ),
        const Gap.xs(),
        Text(
          'Só motoristas com veículo 100% elétrico recebem seu pedido.',
          style: theme.textTheme.bodyMedium?.copyWith(color: muted),
        ),
        const Gap.lg(),
        const ClipRRect(
          borderRadius: AppRadius.pillAll,
          child: LinearProgressIndicator(minHeight: 6),
        ),
        const Gap.lg(),
        LocationTile(
          kind: LocationKind.destination,
          title: ride.destination.name,
          subtitle: ride.destination.address,
          trailing: PriceText(
            cents: ride.priceCents,
            style: theme.textTheme.titleMedium,
          ),
        ),
        ..._errorAndCancel(context, viewModel),
      ],
    );
  }
}

class _DriverFound extends StatelessWidget {
  const _DriverFound({required this.viewModel});

  final SearchingDriverViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ride = viewModel.ride;
    final driver = ride.driver!;
    final eta = ride.etaSeconds;

    return Column(
      key: const Key('driver_found_panel'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: StatusChip(
            label: eta == null
                ? ride.status.label
                : '${ride.status.label} · ${formatEta(eta)}',
            tone: StatusTone.info,
            icon: Icons.electric_car_outlined,
          ),
        ),
        const Gap.md(),
        Text('Seu motorista está a caminho', style: theme.textTheme.titleLarge),
        const Gap.md(),
        DriverCard(
          name: driver.name,
          rating: driver.rating,
          vehicle: driver.vehicle,
          plate: driver.plate,
          batteryPercent: driver.batteryPercent,
          onMessage: () {},
          onCall: () {},
        ),
        const Gap.md(),
        ImpactCard(
          value: '${formatCo2(ride.co2AvoidedGrams)} de CO₂ evitados',
          description: 'Obrigado por escolher a mobilidade elétrica.',
        ),
        ..._errorAndCancel(context, viewModel),
      ],
    );
  }
}

class _InTrip extends StatelessWidget {
  const _InTrip({required this.viewModel});

  final SearchingDriverViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ride = viewModel.ride;
    final driver = ride.driver;
    final eta = ride.etaSeconds;
    final arrived = viewModel.isCompleted;

    return Column(
      key: const Key('in_trip_panel'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: StatusChip(
            key: const Key('in_trip_status'),
            label: arrived || eta == null
                ? ride.status.label
                : '${ride.status.label} · ${formatEta(eta)}',
            tone: StatusTone.success,
            icon: Icons.bolt_rounded,
          ),
        ),
        const Gap.md(),
        Text(
          arrived ? 'Você chegou ao destino' : 'A caminho do destino',
          style: theme.textTheme.titleLarge,
        ),
        const Gap.md(),
        LocationTile(
          kind: LocationKind.destination,
          title: ride.destination.name,
          subtitle: ride.destination.address,
          trailing: PriceText(
            cents: ride.priceCents,
            style: theme.textTheme.titleMedium,
          ),
        ),
        if (driver != null) ...[
          const Gap.md(),
          DriverCard(
            name: driver.name,
            rating: driver.rating,
            vehicle: driver.vehicle,
            plate: driver.plate,
            batteryPercent: driver.batteryPercent,
          ),
        ],
        const Gap.md(),
        ImpactCard(
          value: '${formatCo2(ride.co2AvoidedGrams)} de CO₂ evitados',
          description: 'Sua viagem é 100% elétrica, sem emissão no trajeto.',
        ),
        ..._errorAndCancel(context, viewModel),
      ],
    );
  }
}

List<Widget> _errorAndCancel(
  BuildContext context,
  SearchingDriverViewModel viewModel,
) {
  final theme = Theme.of(context);
  return [
    if (viewModel.errorMessage case final message?) ...[
      const Gap.md(),
      Text(
        message,
        key: const Key('searching_error'),
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.error,
        ),
      ),
    ],
    if (viewModel.canCancel) ...[
      const Gap.lg(),
      AppButton.secondary(
        key: const Key('searching_cancel'),
        label: 'Cancelar corrida',
        isLoading: viewModel.isCancelling,
        onPressed: () => viewModel.cancel(context),
      ),
    ],
  ];
}
