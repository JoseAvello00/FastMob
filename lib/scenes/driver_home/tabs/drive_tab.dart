import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import '../../../shared/driver/battery_bar.dart';
import '../../../shared/driver/charging_station.dart';
import '../../../shared/driver/driver_profile.dart';
import '../../../shared/format.dart';
import '../../../shared/map/city_map.dart';
import '../driver_home_view_model.dart';

/// "Dirigir": map with the charging stations, online switch, battery, today's
/// numbers and the ride offers.
class DriveTab extends StatelessWidget {
  const DriveTab({required this.viewModel, super.key});

  final DriverHomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final profile = viewModel.profile!;
    final height = MediaQuery.sizeOf(context).height;
    return Stack(
      children: [
        Positioned.fill(
          child: CityMap(
            key: ValueKey(profile.location),
            origin: profile.location,
            pulseOrigin: profile.isOnline && viewModel.offer == null,
            fitPins: true,
            padding: EdgeInsets.only(
              top: MediaQuery.paddingOf(context).top + 64,
              bottom: height * 0.4,
            ),
            pins: [
              for (final station in ChargingStations.all)
                CityMapPin(
                  id: station.id,
                  point: station.location,
                  label: station.name,
                  highlighted: profile.checkedInStationId == station.id,
                  onTap: () => viewModel.openStation(context, station),
                ),
            ],
          ),
        ),
        _TopBar(viewModel: viewModel),
        Align(
          alignment: Alignment.bottomCenter,
          child: BottomPanel(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: height * 0.62),
              child: SingleChildScrollView(
                child: _Panel(viewModel: viewModel, profile: profile),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.viewModel});

  final DriverHomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const shadow = [
      BoxShadow(color: Color(0x26000000), blurRadius: 8, offset: Offset(0, 2)),
    ];
    final level = viewModel.level;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: AppRadius.pillAll,
                boxShadow: shadow,
              ),
              child: const FastMobLogo(size: 24),
            ),
            const Gap.sm(),
            Flexible(
              child: GestureDetector(
                onTap: () => viewModel.selectTab(DriverTab.achievements),
                child: Container(
                  key: const Key('driver_level_chip'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: AppRadius.pillAll,
                    boxShadow: shadow,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.military_tech_rounded,
                        size: 18,
                        color: scheme.primary,
                      ),
                      const Gap.xs(),
                      Flexible(
                        child: Text(
                          '${level.label} · ${viewModel.profile!.points} pts',
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Spacer(),
            Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: shadow,
              ),
              child: PopupMenuButton<void>(
                key: const Key('driver_profile'),
                tooltip: 'Perfil',
                position: PopupMenuPosition.under,
                itemBuilder: (_) => [
                  PopupMenuItem<void>(
                    enabled: false,
                    child: Text(
                      'Olá, ${viewModel.session.firstName} (motorista)',
                    ),
                  ),
                  PopupMenuItem<void>(
                    key: const Key('driver_menu_logout'),
                    onTap: () => viewModel.logout(context),
                    child: const Text('Sair'),
                  ),
                ],
                child: AppAvatar(name: viewModel.session.firstName, size: 44),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.viewModel, required this.profile});

  final DriverHomeViewModel viewModel;
  final DriverProfile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final offer = viewModel.offer;
    return Column(
      key: const Key('drive_panel'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            StatusChip(
              key: const Key('driver_status'),
              label: profile.isOnline ? 'Online' : 'Offline',
              tone: profile.isOnline ? StatusTone.success : StatusTone.neutral,
              icon: profile.isOnline
                  ? Icons.wifi_tethering_rounded
                  : Icons.wifi_tethering_off_rounded,
            ),
            const Spacer(),
            Text(
              'Olá, ${viewModel.session.firstName}',
              style: theme.textTheme.titleSmall,
            ),
          ],
        ),
        const Gap.md(),
        if (!profile.hasVehicle) ...[
          _NoVehicle(viewModel: viewModel),
          const Gap.md(),
        ],
        BatteryBar(percent: profile.batteryPercent),
        const Gap.md(),
        _TodayStats(profile: profile),
        const Gap.md(),
        if (offer != null)
          _OfferCard(viewModel: viewModel, offer: offer)
        else ...[
          if (profile.isOnline) ...[
            Text(
              'Procurando corridas perto de você…',
              key: const Key('driver_searching'),
              style: theme.textTheme.bodyMedium,
            ),
            const Gap.sm(),
            const ClipRRect(
              borderRadius: AppRadius.pillAll,
              child: LinearProgressIndicator(minHeight: 4),
            ),
            const Gap.md(),
          ],
          profile.isOnline
              ? AppButton.secondary(
                  key: const Key('driver_toggle_online'),
                  label: 'Ficar offline',
                  icon: Icons.power_settings_new_rounded,
                  isLoading: viewModel.isToggling,
                  onPressed: viewModel.toggleOnline,
                )
              : AppButton(
                  key: const Key('driver_toggle_online'),
                  label: 'Ficar online',
                  icon: Icons.bolt_rounded,
                  isLoading: viewModel.isToggling,
                  onPressed: viewModel.toggleOnline,
                ),
        ],
        if (viewModel.errorMessage case final message?) ...[
          const Gap.md(),
          Text(
            message,
            key: const Key('driver_error'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
          if (profile.batteryLow) ...[
            const Gap.sm(),
            AppButton.text(
              key: const Key('driver_go_recharge'),
              label: 'Ver eletropostos',
              icon: Icons.ev_station_rounded,
              onPressed: () => viewModel.selectTab(DriverTab.stations),
            ),
          ],
        ],
      ],
    );
  }
}

class _NoVehicle extends StatelessWidget {
  const _NoVehicle({required this.viewModel});

  final DriverHomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: AppRadius.lgAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Cadastre seu carro elétrico',
            style: theme.textTheme.titleMedium,
          ),
          const Gap.xxs(),
          Text(
            'Você precisa de um veículo cadastrado para ficar online.',
            style: theme.textTheme.bodySmall,
          ),
          const Gap.sm(),
          AppButton(
            key: const Key('driver_register_vehicle'),
            label: 'Cadastrar carro',
            icon: Icons.add_rounded,
            onPressed: () => viewModel.openVehicleForm(context),
          ),
        ],
      ),
    );
  }
}

class _TodayStats extends StatelessWidget {
  const _TodayStats({required this.profile});

  final DriverProfile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = context.semanticColors.muted;
    Widget stat(String label, Widget value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          value,
          Text(label, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
        ],
      ),
    );
    final valueStyle = theme.textTheme.titleMedium;
    return Row(
      children: [
        stat(
          'Ganhos hoje',
          PriceText(
            key: const Key('driver_earnings'),
            cents: profile.earningsTodayCents,
            style: valueStyle,
          ),
        ),
        stat(
          'Corridas hoje',
          Text(
            '${profile.ridesToday}',
            key: const Key('driver_rides'),
            style: valueStyle,
          ),
        ),
        stat(
          'CO₂ evitado',
          Text(formatCo2(profile.co2AvoidedGrams), style: valueStyle),
        ),
      ],
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.viewModel, required this.offer});

  final DriverHomeViewModel viewModel;
  final RideOffer offer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      key: const Key('driver_offer'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const StatusChip(
              label: 'Nova corrida',
              tone: StatusTone.info,
              icon: Icons.notifications_active_outlined,
            ),
            const Spacer(),
            PriceText(
              cents: offer.driverEarningsCents,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const Gap.sm(),
        Text(
          '${offer.passengerName} · ${formatDistance(offer.distanceMeters)}',
          style: theme.textTheme.titleMedium,
        ),
        LocationTile(
          kind: LocationKind.origin,
          title: offer.pickup.name,
          subtitle: offer.pickup.address,
        ),
        LocationTile(
          title: offer.destination.name,
          subtitle: offer.destination.address,
        ),
        Text(
          '${formatCo2(offer.co2AvoidedGrams)} de CO₂ evitados · '
          'usa cerca de ${offer.batteryCostPercent}% da bateria',
          style: theme.textTheme.bodySmall?.copyWith(
            color: context.semanticColors.muted,
          ),
        ),
        const Gap.md(),
        Row(
          children: [
            Expanded(
              child: AppButton.secondary(
                key: const Key('driver_decline'),
                label: 'Recusar',
                onPressed: viewModel.isAnswering ? null : viewModel.decline,
              ),
            ),
            const Gap.sm(),
            Expanded(
              child: AppButton(
                key: const Key('driver_accept'),
                label: 'Aceitar',
                icon: Icons.check_rounded,
                isLoading: viewModel.isAnswering,
                onPressed: viewModel.accept,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
