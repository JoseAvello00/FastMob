import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import '../../../shared/driver/battery_bar.dart';
import '../../../shared/driver/vehicle.dart';
import '../../../shared/format.dart';
import '../driver_home_view_model.dart';

/// "Veículo": the driver's account, electric vehicle and totals.
class VehicleTab extends StatelessWidget {
  const VehicleTab({required this.viewModel, super.key});

  final DriverHomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final profile = viewModel.profile!;
    final theme = Theme.of(context);
    final muted = context.semanticColors.muted;
    final vehicle = profile.vehicle;

    return SafeArea(
      bottom: false,
      child: ListView(
        key: const Key('vehicle_tab'),
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Row(
            children: [
              AppAvatar(name: viewModel.session.name, size: 56),
              const Gap.md(),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      viewModel.session.name,
                      style: theme.textTheme.titleLarge,
                    ),
                    const Gap.xxs(),
                    const StatusChip(
                      label: 'Conta de motorista',
                      tone: StatusTone.info,
                      icon: Icons.badge_outlined,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SectionHeader(title: 'Meu carro elétrico'),
          if (vehicle == null)
            _EmptyVehicle(viewModel: viewModel)
          else
            _VehicleCard(
              vehicle: vehicle,
              onEdit: () => viewModel.openVehicleForm(context),
            ),
          const Gap.md(),
          BatteryBar(percent: profile.batteryPercent),
          const SectionHeader(title: 'Meus números'),
          Row(
            children: [
              _Total(label: 'Corridas', value: '${profile.totalRides}'),
              _Total(
                label: 'CO₂ evitado',
                value: formatCo2(profile.co2AvoidedGrams),
              ),
              _Total(label: 'Recargas', value: '${profile.recharges}'),
            ],
          ),
          const Gap.xl(),
          AppButton.secondary(
            key: const Key('driver_logout'),
            label: 'Sair da conta',
            icon: Icons.logout_rounded,
            onPressed: () => viewModel.logout(context),
          ),
          const Gap.sm(),
          Text(
            'Ganhos, pontos e recargas são simulados nesta versão.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
        ],
      ),
    );
  }
}

class _EmptyVehicle extends StatelessWidget {
  const _EmptyVehicle({required this.viewModel});

  final DriverHomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.electric_car_outlined,
              size: 48,
              color: theme.colorScheme.primary,
            ),
            const Gap.sm(),
            Text(
              'Nenhum carro cadastrado',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const Gap.xs(),
            Text(
              'Cadastre seu veículo 100% elétrico para começar a dirigir.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            const Gap.md(),
            AppButton(
              key: const Key('vehicle_tab_register'),
              label: 'Cadastrar carro',
              icon: Icons.add_rounded,
              onPressed: () => viewModel.openVehicleForm(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({required this.vehicle, required this.onEdit});

  final Vehicle vehicle;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = context.semanticColors.muted;
    return Card(
      key: const Key('vehicle_card'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(
                    vehicle.model.isMotorcycle
                        ? Icons.electric_moped_outlined
                        : Icons.electric_car_outlined,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const Gap.md(),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vehicle.model.name,
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        '${vehicle.color} · ${vehicle.year}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: theme.colorScheme.onSurface),
                    borderRadius: AppRadius.smAll,
                  ),
                  child: Text(
                    vehicle.displayPlate,
                    key: const Key('vehicle_plate_text'),
                    style: theme.textTheme.titleSmall?.copyWith(
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ],
            ),
            const Gap.md(),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                StatusChip(
                  label: 'Bateria ${vehicle.model.batteryKwh} kWh',
                  tone: StatusTone.success,
                  icon: Icons.battery_charging_full_rounded,
                ),
                StatusChip(
                  label: 'Autonomia ${vehicle.model.rangeKm} km',
                  tone: StatusTone.info,
                  icon: Icons.route_outlined,
                ),
              ],
            ),
            const Gap.md(),
            AppButton.secondary(
              key: const Key('vehicle_edit'),
              label: 'Editar carro',
              icon: Icons.edit_outlined,
              onPressed: onEdit,
            ),
          ],
        ),
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(value, style: theme.textTheme.titleLarge),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: context.semanticColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
