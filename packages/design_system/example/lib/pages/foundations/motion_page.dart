import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import '../../catalog/doc_widgets.dart';

const _durations = <(String, Duration, String)>[
  ('fast', AppDurations.fast, 'Retorno de toque, troca de ícone.'),
  ('normal', AppDurations.normal, 'Abas, seleção de cartão, aparecer de erro.'),
  ('slow', AppDurations.slow, 'Painéis e mudanças grandes de layout.'),
];

class MotionPage extends StatefulWidget {
  const MotionPage({super.key});

  @override
  State<MotionPage> createState() => _MotionPageState();
}

class _MotionPageState extends State<MotionPage> {
  bool _moved = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = context.semanticColors.muted;
    return DocPage(
      eyebrow: 'Fundamentos',
      title: 'Movimento',
      summary:
          'Três durações para todo o app. Animação explica uma mudança; nunca '
          'atrasa o passageiro. Use Curves.easeOutCubic para entrar e '
          'Curves.easeInCubic para sair.',
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: AppButton.secondary(
            key: const Key('motion_play'),
            label: _moved ? 'Voltar' : 'Animar',
            icon: Icons.play_arrow_rounded,
            expanded: false,
            onPressed: () => setState(() => _moved = !_moved),
          ),
        ),
        const Gap.md(),
        for (final (name, duration, usage) in _durations)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AppDurations.$name · ${duration.inMilliseconds} ms',
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  usage,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
                const Gap.xs(),
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: AppRadius.pillAll,
                  ),
                  child: AnimatedAlign(
                    duration: duration,
                    curve: Curves.easeOutCubic,
                    alignment: _moved
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.bolt_rounded, color: scheme.onPrimary),
                    ),
                  ),
                ),
              ],
            ),
          ),
        const CodeBlock(r'''
AnimatedContainer(
  duration: AppDurations.normal,
  curve: Curves.easeOutCubic,
  color: selected ? scheme.primaryContainer : scheme.surface,
)
'''),
      ],
    );
  }
}
