import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import '../../catalog/doc_widgets.dart';

final _styles = <(String, TextStyle, String)>[
  ('displayLarge', AppTypography.displayLarge, 'Números de destaque (raro).'),
  ('headlineMedium', AppTypography.headlineMedium, 'Título de página.'),
  (
    'titleLarge',
    AppTypography.titleLarge,
    'Título de seção, pergunta principal.',
  ),
  ('titleMedium', AppTypography.titleMedium, 'Título de cartão, preço.'),
  (
    'titleSmall',
    AppTypography.titleSmall,
    'Rótulo forte, cabeçalho de tabela.',
  ),
  ('bodyLarge', AppTypography.bodyLarge, 'Texto de apoio grande.'),
  ('bodyMedium', AppTypography.bodyMedium, 'Texto padrão.'),
  ('bodySmall', AppTypography.bodySmall, 'Legendas e detalhes.'),
  ('labelLarge', AppTypography.labelLarge, 'Botões e chips.'),
  ('labelSmall', AppTypography.labelSmall, 'Sobretítulos em maiúsculas.'),
];

String _weight(FontWeight? weight) => switch (weight) {
  FontWeight.w700 => 'Bold 700',
  FontWeight.w600 => 'SemiBold 600',
  FontWeight.w400 => 'Regular 400',
  _ => '${weight?.value}',
};

class TypographyPage extends StatelessWidget {
  const TypographyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = context.semanticColors.muted;
    return DocPage(
      eyebrow: 'Fundamentos',
      title: 'Tipografia',
      summary:
          'Escala própria sobre a fonte da plataforma (sem fonte externa). '
          'Use sempre pelo tema: Theme.of(context).textTheme.<estilo>, que já '
          'vem com a cor certa para o modo claro ou escuro.',
      children: [
        for (final (name, style, usage) in _styles)
          Padding(
            key: Key('type_$name'),
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$name · ${style.fontSize?.round()} px · '
                  '${_weight(style.fontWeight)} · altura ${style.height}',
                  style: theme.textTheme.labelSmall?.copyWith(color: muted),
                ),
                Text(
                  'Corrida elétrica em Palmas',
                  style: theme.textTheme.getStyle(name),
                ),
                Text(
                  usage,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ],
            ),
          ),
        const DocHeading('Números'),
        const DocText(
          'Valores em dinheiro usam dígitos tabulares '
          '(AppTypography.tabularFigures) para alinhar em colunas. O PriceText '
          'já aplica.',
        ),
        const CodeBlock(r'''
Text('Para onde vamos?', style: Theme.of(context).textTheme.titleLarge)

Text(
  'R$ 12,40',
  style: theme.textTheme.titleMedium?.copyWith(
    fontFeatures: AppTypography.tabularFigures,
  ),
)
'''),
      ],
    );
  }
}

extension on TextTheme {
  TextStyle? getStyle(String name) => switch (name) {
    'displayLarge' => displayLarge,
    'headlineMedium' => headlineMedium,
    'titleLarge' => titleLarge,
    'titleMedium' => titleMedium,
    'titleSmall' => titleSmall,
    'bodyLarge' => bodyLarge,
    'bodyMedium' => bodyMedium,
    'bodySmall' => bodySmall,
    'labelLarge' => labelLarge,
    'labelSmall' => labelSmall,
    _ => bodyMedium,
  };
}
