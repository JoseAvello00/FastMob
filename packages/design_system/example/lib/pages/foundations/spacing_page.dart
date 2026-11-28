import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import '../../catalog/doc_widgets.dart';

const _spacing = <(String, double)>[
  ('xxs', AppSpacing.xxs),
  ('xs', AppSpacing.xs),
  ('sm', AppSpacing.sm),
  ('md', AppSpacing.md),
  ('lg', AppSpacing.lg),
  ('xl', AppSpacing.xl),
  ('xxl', AppSpacing.xxl),
  ('xxxl', AppSpacing.xxxl),
];

const _radii = <(String, double, String)>[
  ('sm', AppRadius.sm, 'Chips pequenos, barras.'),
  ('md', AppRadius.md, 'Campos, botões, cartões pequenos.'),
  ('lg', AppRadius.lg, 'Cartões, painéis de exemplo.'),
  ('xl', AppRadius.xl, 'BottomPanel, folhas.'),
  ('pill', AppRadius.pill, 'Pílulas: StatusChip, abas.'),
];

class SpacingPage extends StatelessWidget {
  const SpacingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = context.semanticColors.muted;
    return DocPage(
      eyebrow: 'Fundamentos',
      title: 'Espaçamento e raios',
      summary:
          'Grade de 4 pt. Espaços entre elementos com Gap.<token>; margens com '
          'EdgeInsets e AppSpacing. Margem lateral das telas: '
          'AppSpacing.screen (16).',
      children: [
        const DocHeading('Espaçamento (AppSpacing)'),
        for (final (name, value) in _spacing)
          Padding(
            key: Key('space_$name'),
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              children: [
                SizedBox(
                  width: 96,
                  child: Text(
                    '$name · ${value.round()}',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                Container(
                  width: value * 4,
                  height: 16,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: AppRadius.smAll,
                  ),
                ),
              ],
            ),
          ),
        const CodeBlock(r'''
Padding(
  padding: const EdgeInsets.all(AppSpacing.lg),
  child: Column(
    children: [Text('Título'), const Gap.sm(), Text('Descrição')],
  ),
)
'''),
        const DocHeading('Raios (AppRadius)'),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            for (final (name, value, usage) in _radii)
              SizedBox(
                key: Key('radius_$name'),
                width: 150,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 72,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(value),
                        border: Border.all(color: scheme.primary),
                      ),
                    ),
                    const Gap.xs(),
                    Text(
                      '$name · ${value == AppRadius.pill ? '999' : value.round()}',
                      style: theme.textTheme.titleSmall,
                    ),
                    Text(
                      usage,
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const Gap.md(),
        const CodeBlock(r'''
DecoratedBox(
  decoration: BoxDecoration(borderRadius: AppRadius.lgAll),
)
ClipRRect(borderRadius: AppRadius.pillAll, child: ...)
'''),
      ],
    );
  }
}
