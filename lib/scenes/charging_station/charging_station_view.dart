import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import '../../shared/driver/battery_bar.dart';
import '../../shared/driver/driver_profile.dart';
import '../../shared/map/city_map.dart';
import 'charging_station_view_model.dart';

class ChargingStationView extends StatefulWidget {
  const ChargingStationView({required this.viewModel, super.key});

  final ChargingStationViewModel viewModel;

  @override
  State<ChargingStationView> createState() => _ChargingStationViewState();
}

class _ChargingStationViewState extends State<ChargingStationView> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.load();
  }

  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final station = viewModel.station;

    return AppScaffold(
      title: 'Eletroposto',
      padded: false,
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final profile = viewModel.profile;
          if (profile == null) {
            return viewModel.errorMessage == null
                ? const StateView.loading(message: 'Carregando eletroposto')
                : StateView.error(
                    message: viewModel.errorMessage!,
                    onRetry: viewModel.load,
                  );
          }
          return ListView(
            children: [
              SizedBox(
                height: 200,
                child: CityMap(
                  key: ValueKey(profile.location),
                  origin: profile.location,
                  interactive: false,
                  fitPins: true,
                  pins: [
                    CityMapPin(
                      id: station.id,
                      point: station.location,
                      label: station.name,
                      highlighted: true,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Header(viewModel: viewModel),
                    const Gap.lg(),
                    _DiscountCard(viewModel: viewModel),
                    const Gap.lg(),
                    if (viewModel.receipt != null)
                      _Receipt(viewModel: viewModel)
                    else if (!viewModel.isCheckedIn)
                      _CheckIn(viewModel: viewModel)
                    else
                      _Recharge(viewModel: viewModel, profile: profile),
                    if (viewModel.errorMessage case final message?) ...[
                      const Gap.md(),
                      Text(
                        message,
                        key: const Key('station_error'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.viewModel});

  final ChargingStationViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final station = viewModel.station;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(station.name, style: theme.textTheme.headlineMedium),
        const Gap.xs(),
        Text(
          station.address,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: context.semanticColors.muted,
          ),
        ),
        const Gap.sm(),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            StatusChip(label: station.connector, icon: Icons.power_outlined),
            if (station.isPartner)
              StatusChip(
                label: 'Parceiro +${station.partnerBonusPercent}%',
                tone: StatusTone.success,
                icon: Icons.handshake_outlined,
              ),
            if (viewModel.isCheckedIn)
              const StatusChip(
                key: Key('station_here'),
                label: 'Você está aqui',
                tone: StatusTone.info,
                icon: Icons.where_to_vote_outlined,
              ),
          ],
        ),
      ],
    );
  }
}

class _DiscountCard extends StatelessWidget {
  const _DiscountCard({required this.viewModel});

  final ChargingStationViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final station = viewModel.station;
    final level = viewModel.level;
    final parts = [
      'nível ${level.label} ${level.discountPercent}%',
      if (station.isPartner) 'parceiro ${station.partnerBonusPercent}%',
    ];
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text('Preço cheio', style: theme.textTheme.bodyMedium),
                const Spacer(),
                Text(
                  '${PriceText.format(station.pricePerKwhCents)}/kWh',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    decoration: TextDecoration.lineThrough,
                    color: context.semanticColors.muted,
                  ),
                ),
              ],
            ),
            const Gap.xs(),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Seu desconto (${parts.join(' + ')})',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                Text(
                  '-${viewModel.discountPercent}%',
                  key: const Key('station_discount_total'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const Divider(height: AppSpacing.lg),
            Row(
              children: [
                Text('Você paga', style: theme.textTheme.titleSmall),
                const Spacer(),
                Text(
                  '${PriceText.format(viewModel.discountedPricePerKwhCents)}'
                  '/kWh',
                  key: const Key('station_price'),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: context.semanticColors.success,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckIn extends StatelessWidget {
  const _CheckIn({required this.viewModel});

  final ChargingStationViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final muted = context.semanticColors.muted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'O desconto vale quando você está no eletroposto. Toque abaixo ao '
          'chegar (no protótipo, simula sua chegada).',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: muted),
        ),
        const Gap.md(),
        AppButton(
          key: const Key('station_checkin'),
          label: 'Cheguei ao eletroposto',
          icon: Icons.where_to_vote_rounded,
          isLoading: viewModel.isCheckingIn,
          onPressed: viewModel.checkIn,
        ),
      ],
    );
  }
}

class _Recharge extends StatelessWidget {
  const _Recharge({required this.viewModel, required this.profile});

  final ChargingStationViewModel viewModel;
  final DriverProfile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (!viewModel.hasVehicle) {
      return Text(
        'Cadastre seu carro elétrico na aba Veículo para recarregar.',
        key: const Key('station_no_vehicle'),
        style: theme.textTheme.bodyMedium,
      );
    }
    if (viewModel.batteryFull) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BatteryBar(percent: profile.batteryPercent),
          const Gap.md(),
          Text(
            'A bateria já está cheia.',
            key: const Key('station_full'),
            style: theme.textTheme.bodyMedium,
          ),
        ],
      );
    }
    final quote = viewModel.quote;
    final free = viewModel.freeKwh;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BatteryBar(percent: profile.batteryPercent, label: 'Agora'),
        const Gap.xs(),
        BatteryBar(percent: viewModel.batteryAfter, label: 'Depois'),
        const Gap.lg(),
        Row(
          children: [
            Text('Quanto recarregar', style: theme.textTheme.titleSmall),
            const Spacer(),
            Text(
              '${viewModel.kwh} kWh',
              key: const Key('station_kwh'),
              style: theme.textTheme.titleMedium,
            ),
          ],
        ),
        if (free > 1)
          Slider(
            key: const Key('station_slider'),
            value: viewModel.kwh.toDouble().clamp(1, free.toDouble()),
            min: 1,
            max: free.toDouble(),
            divisions: free - 1,
            label: '${viewModel.kwh} kWh',
            onChanged: viewModel.isRecharging
                ? null
                : (value) => viewModel.setKwh(value.round()),
          ),
        Text(
          'Cabem até $free kWh na bateria do '
          '${profile.vehicle!.model.name}.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: context.semanticColors.muted,
          ),
        ),
        const Gap.md(),
        _Line(label: 'Preço cheio', cents: quote.fullCents),
        _Line(
          label: 'Desconto (${quote.discountPercent}%)',
          cents: -quote.savedCents,
          color: theme.colorScheme.primary,
        ),
        const Divider(),
        _Line(label: 'Total', cents: quote.finalCents, bold: true),
        const Gap.lg(),
        AppButton(
          key: const Key('station_recharge'),
          label: 'Recarregar · ${PriceText.format(quote.finalCents)}',
          icon: Icons.ev_station_rounded,
          isLoading: viewModel.isRecharging,
          onPressed: viewModel.canRecharge ? viewModel.recharge : null,
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.label,
    required this.cents,
    this.color,
    this.bold = false,
  });

  final String label;
  final int cents;
  final Color? color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style =
        (bold ? theme.textTheme.titleMedium : theme.textTheme.bodyMedium)
            ?.copyWith(color: color);
    final text = cents < 0
        ? '- ${PriceText.format(-cents)}'
        : PriceText.format(cents);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        children: [
          Text(label, style: style),
          const Spacer(),
          Text(text, style: style),
        ],
      ),
    );
  }
}

class _Receipt extends StatelessWidget {
  const _Receipt({required this.viewModel});

  final ChargingStationViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final receipt = viewModel.receipt!;
    final quote = receipt.quote;
    final bonus = receipt.bonusPoints > 0
        ? ' + ${receipt.bonusPoints} de bônus de missão'
        : '';
    return Column(
      key: const Key('station_receipt'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ImpactCard(
          title: 'Recarga concluída',
          icon: Icons.check_circle_outline,
          value:
              '${quote.kwh} kWh por ${PriceText.format(quote.finalCents)} · '
              'economizou ${PriceText.format(quote.savedCents)}',
          description: '+${receipt.points} pontos verdes$bonus',
        ),
        const Gap.md(),
        BatteryBar(percent: receipt.batteryAfter),
        const Gap.xs(),
        Text(
          'Bateria: ${receipt.batteryBefore}% → ${receipt.batteryAfter}%',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const Gap.lg(),
        AppButton(
          key: const Key('station_done'),
          label: 'Voltar para a área do motorista',
          onPressed: () => viewModel.close(context),
        ),
      ],
    );
  }
}
