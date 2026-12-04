import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import '../../../shared/driver/gamification.dart';
import '../../../shared/format.dart';
import '../driver_home_view_model.dart';

/// "Conquistas": level, missions, badges and the rules of the green points.
class AchievementsTab extends StatelessWidget {
  const AchievementsTab({required this.viewModel, super.key});

  final DriverHomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final profile = viewModel.profile!;
    final level = viewModel.level;
    final next = level.next;
    final theme = Theme.of(context);

    return SafeArea(
      bottom: false,
      child: ListView(
        key: const Key('achievements_tab'),
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text('Conquistas', style: theme.textTheme.headlineMedium),
          const Gap.md(),
          LevelProgressCard(
            levelName: level.label,
            points: profile.points,
            levelMinPoints: level.minPoints,
            nextLevelName: next?.label,
            nextLevelPoints: next?.minPoints,
            benefit: '${level.discountPercent}% de desconto nos eletropostos',
          ),
          const SectionHeader(title: 'Missões'),
          for (final status in viewModel.missions) _MissionTile(status: status),
          const SectionHeader(title: 'Selos'),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final (achievement, unlocked) in viewModel.achievements)
                _Badge(achievement: achievement, unlocked: unlocked),
            ],
          ),
          const SectionHeader(title: 'Como ganhar pontos verdes'),
          const _RuleRow(
            icon: Icons.electric_car_outlined,
            text: 'Corrida concluída',
            points: '40 + 1 a cada 50 g de CO₂',
          ),
          const _RuleRow(
            icon: Icons.ev_station_outlined,
            text: 'Recarga em eletroposto',
            points: '30 + 1 a cada 2 kWh',
          ),
          const _RuleRow(
            icon: Icons.flag_outlined,
            text: 'Missão concluída',
            points: 'bônus da missão',
          ),
          const SectionHeader(title: 'Níveis e descontos'),
          for (final item in DriverLevel.values)
            _LevelRow(level: item, current: item == level),
          const Gap.lg(),
        ],
      ),
    );
  }
}

class _MissionTile extends StatelessWidget {
  const _MissionTile({required this.status});

  final MissionStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final mission = status.mission;
    final unit = mission.unit;
    final current = unit == 'g'
        ? '${formatCo2(status.current.clamp(0, mission.target))} / '
              '${formatCo2(mission.target)}'
        : '${status.current.clamp(0, mission.target)} / ${mission.target}';
    return Card(
      key: Key('mission_${mission.id}'),
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  status.claimed
                      ? Icons.check_circle_rounded
                      : Icons.flag_outlined,
                  color: status.claimed ? semantic.success : semantic.muted,
                ),
                const Gap.sm(),
                Expanded(
                  child: Text(mission.title, style: theme.textTheme.titleSmall),
                ),
                Text(
                  '+${mission.bonusPoints} pts',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const Gap.sm(),
            ClipRRect(
              borderRadius: AppRadius.pillAll,
              child: LinearProgressIndicator(
                value: status.progress,
                minHeight: 6,
                color: status.claimed ? semantic.success : null,
              ),
            ),
            const Gap.xs(),
            Text(
              status.claimed ? 'Concluída · bônus recebido' : current,
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.achievement, required this.unlocked});

  final Achievement achievement;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final color = unlocked ? semantic.star : semantic.muted;
    return Semantics(
      label:
          '${achievement.title}: ${unlocked ? 'desbloqueado' : 'bloqueado'}. '
          '${achievement.description}',
      excludeSemantics: true,
      child: Container(
        key: Key('badge_${achievement.id}'),
        width: 150,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: AppRadius.lgAll,
          border: Border.all(
            color: unlocked ? color : theme.colorScheme.outline,
          ),
        ),
        child: Column(
          children: [
            Icon(
              unlocked ? Icons.workspace_premium_rounded : Icons.lock_outline,
              color: color,
              size: 32,
            ),
            const Gap.xs(),
            Text(
              achievement.title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall,
            ),
            Text(
              achievement.description,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({
    required this.icon,
    required this.text,
    required this.points,
  });

  final IconData icon;
  final String text;
  final String points;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Icon(icon, color: context.semanticColors.success),
          const Gap.sm(),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
          Text(points, style: theme.textTheme.labelLarge),
        ],
      ),
    );
  }
}

class _LevelRow extends StatelessWidget {
  const _LevelRow({required this.level, required this.current});

  final DriverLevel level;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = current
        ? theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)
        : theme.textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Icon(
            current
                ? Icons.military_tech_rounded
                : Icons.military_tech_outlined,
            color: current ? theme.colorScheme.primary : null,
          ),
          const Gap.sm(),
          Expanded(
            child: Text(
              '${level.label}${current ? ' (você)' : ''}',
              style: style,
            ),
          ),
          Text('${level.minPoints}+ pts', style: style),
          const Gap.md(),
          Text('${level.discountPercent}% off', style: style),
        ],
      ),
    );
  }
}
