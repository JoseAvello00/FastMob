import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import 'driver_profile.dart';

/// Battery of the driver's electric vehicle: icon, percent and a bar that
/// turns warning/danger when low.
class BatteryBar extends StatelessWidget {
  const BatteryBar({required this.percent, super.key, this.label = 'Bateria'});

  final int percent;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final color = percent < DriverProfile.minBatteryToDrive
        ? semantic.danger
        : percent < 35
        ? semantic.warning
        : semantic.success;
    final icon = percent >= 95
        ? Icons.battery_full_rounded
        : percent < DriverProfile.minBatteryToDrive
        ? Icons.battery_alert_rounded
        : Icons.battery_5_bar_rounded;

    return Semantics(
      label: '$label: $percent%',
      excludeSemantics: true,
      child: Row(
        children: [
          Icon(icon, color: color),
          const Gap.xs(),
          Text(label, style: theme.textTheme.labelLarge),
          const Gap.sm(),
          Expanded(
            child: ClipRRect(
              borderRadius: AppRadius.pillAll,
              child: LinearProgressIndicator(
                key: const Key('battery_bar'),
                value: percent / 100,
                minHeight: 8,
                color: color,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
          ),
          const Gap.sm(),
          Text(
            '$percent%',
            key: const Key('battery_percent'),
            style: theme.textTheme.titleSmall?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
