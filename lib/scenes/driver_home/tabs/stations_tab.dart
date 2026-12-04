import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import '../../../shared/driver/battery_bar.dart';
import '../../../shared/format.dart';
import '../../../shared/map/city_map.dart';
import '../driver_home_view_model.dart';

/// "Eletropostos": the fictitious charging stations of Palmas on a map and in
/// a list (nearest first), with the driver's discount.
class StationsTab extends StatelessWidget {
  const StationsTab({required this.viewModel, super.key});

  final DriverHomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final profile = viewModel.profile!;
    final theme = Theme.of(context);
    final level = viewModel.level;
    final stations = viewModel.stationsByDistance;

    return SafeArea(
      bottom: false,
      child: ListView(
        key: const Key('stations_tab'),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Eletropostos', style: theme.textTheme.headlineMedium),
                const Gap.xs(),
                Text(
                  'Nível ${level.label}: ${level.discountPercent}% de desconto '
                  'em todos os postos. Parceiros dão desconto extra. Suba de '
                  'nível para pagar menos.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: context.semanticColors.muted,
                  ),
                ),
                const Gap.md(),
                BatteryBar(percent: profile.batteryPercent),
              ],
            ),
          ),
          SizedBox(
            height: 220,
            child: CityMap(
              key: ValueKey(('stations', profile.location)),
              origin: profile.location,
              fitPins: true,
              pins: [
                for (final item in stations)
                  CityMapPin(
                    id: item.station.id,
                    point: item.station.location,
                    label: item.station.name,
                    highlighted: profile.checkedInStationId == item.station.id,
                    onTap: () => viewModel.openStation(context, item.station),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                for (final item in stations) ...[
                  ChargingStationTile(
                    key: Key('station_${item.station.id}'),
                    name: item.station.name,
                    address: item.station.address,
                    distance: formatDistance(item.meters),
                    pricePerKwhCents: item.station.pricePerKwhCents,
                    discountPercent: viewModel.discountFor(item.station),
                    connector: item.station.connector,
                    isPartner: item.station.isPartner,
                    isHere: profile.checkedInStationId == item.station.id,
                    onTap: () => viewModel.openStation(context, item.station),
                  ),
                  const Gap.sm(),
                ],
                Text(
                  'Eletropostos fictícios, criados para a demonstração.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: context.semanticColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
