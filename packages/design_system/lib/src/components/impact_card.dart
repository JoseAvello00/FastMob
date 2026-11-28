import 'package:flutter/material.dart';

import '../theme/app_semantic_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';

/// Green card that tells the passenger the environmental gain of a ride.
///
/// Takes ready strings: the design system does not know how CO₂ is computed.
///
/// ```dart
/// ImpactCard(
///   value: '1,2 kg de CO₂ evitados',
///   description: 'Comparado a um carro a combustão no mesmo trajeto.',
/// )
/// ```
class ImpactCard extends StatelessWidget {
  const ImpactCard({
    required this.value,
    super.key,
    this.title = 'Corrida 100% elétrica',
    this.description,
    this.icon = Icons.eco_outlined,
  });

  final String title;

  /// The highlighted number, already formatted.
  final String value;
  final String? description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final success = context.semanticColors.success;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: success.withValues(alpha: 0.10),
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: success.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: success.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: success, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.labelLarge?.copyWith(color: success),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  value,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (description != null) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    description!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: context.semanticColors.muted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
