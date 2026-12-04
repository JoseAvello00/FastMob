import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../shared/driver/ev_models.dart';
import '../../shared/driver/vehicle.dart';
import '../../shared/format.dart';
import 'vehicle_form_view_model.dart';

class VehicleFormView extends StatefulWidget {
  const VehicleFormView({required this.viewModel, super.key});

  final VehicleFormViewModel viewModel;

  @override
  State<VehicleFormView> createState() => _VehicleFormViewState();
}

class _VehicleFormViewState extends State<VehicleFormView> {
  late final _plate = TextEditingController(text: widget.viewModel.plate);
  late final _color = TextEditingController(text: widget.viewModel.color);
  late final _year = TextEditingController(text: widget.viewModel.year);

  @override
  void dispose() {
    _plate.dispose();
    _color.dispose();
    _year.dispose();
    widget.viewModel.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final viewModel = widget.viewModel;
    final saved = await viewModel.submit();
    if (saved && mounted) viewModel.close(context);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final theme = Theme.of(context);
    final muted = context.semanticColors.muted;

    return AppScaffold(
      title: viewModel.isEditing ? 'Editar carro' : 'Cadastrar carro',
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final model = viewModel.model;
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            children: [
              Text(
                'Só veículos 100% elétricos rodam no FastMob.',
                style: theme.textTheme.bodyMedium?.copyWith(color: muted),
              ),
              const Gap.lg(),
              DropdownButtonFormField<EvModel>(
                key: const Key('vehicle_model'),
                initialValue: model,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Modelo elétrico',
                  prefixIcon: const Icon(Icons.electric_car_outlined),
                  errorText: viewModel.errorFor(VehicleField.model),
                ),
                items: [
                  for (final option in viewModel.models)
                    DropdownMenuItem(value: option, child: Text(option.name)),
                ],
                onChanged: viewModel.isSaving ? null : viewModel.onModelChanged,
              ),
              if (model != null) ...[const Gap.sm(), _ModelFacts(model: model)],
              const Gap.md(),
              AppTextField(
                key: const Key('vehicle_plate'),
                controller: _plate,
                label: 'Placa',
                hint: 'RKT-2E31',
                prefixIcon: Icons.pin_outlined,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.next,
                inputFormatters: [
                  const UpperCaseFormatter(),
                  LengthLimitingTextInputFormatter(8),
                ],
                errorText: viewModel.errorFor(VehicleField.plate),
                onChanged: viewModel.onPlateChanged,
              ),
              const Gap.md(),
              AppTextField(
                key: const Key('vehicle_color'),
                controller: _color,
                label: 'Cor',
                hint: 'Branco',
                prefixIcon: Icons.palette_outlined,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                errorText: viewModel.errorFor(VehicleField.color),
                onChanged: viewModel.onColorChanged,
              ),
              const Gap.md(),
              AppTextField(
                key: const Key('vehicle_year'),
                controller: _year,
                label: 'Ano',
                hint: '${viewModel.currentYear}',
                prefixIcon: Icons.event_outlined,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(4),
                ],
                errorText: viewModel.errorFor(VehicleField.year),
                onChanged: viewModel.onYearChanged,
                onSubmitted: (_) => _save(),
              ),
              if (viewModel.errorMessage case final message?) ...[
                const Gap.md(),
                Text(
                  message,
                  key: const Key('vehicle_error'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
            ],
          );
        },
      ),
      bottom: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ListenableBuilder(
            listenable: viewModel,
            builder: (context, _) => AppButton(
              key: const Key('vehicle_save'),
              label: 'Salvar carro',
              icon: Icons.check_rounded,
              isLoading: viewModel.isSaving,
              onPressed: _save,
            ),
          ),
        ),
      ),
    );
  }
}

class _ModelFacts extends StatelessWidget {
  const _ModelFacts({required this.model});

  final EvModel model;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        StatusChip(
          label: 'Bateria ${model.batteryKwh} kWh',
          tone: StatusTone.success,
          icon: Icons.battery_charging_full_rounded,
        ),
        StatusChip(
          label: 'Autonomia ${model.rangeKm} km',
          tone: StatusTone.info,
          icon: Icons.route_outlined,
        ),
        if (model.isMotorcycle)
          const StatusChip(label: 'Moto', icon: Icons.electric_moped_outlined),
      ],
    );
  }
}
