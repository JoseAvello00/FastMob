import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../catalog/doc_widgets.dart';

/// One palette field: how to read it in code and what it is for.
typedef _Token = ({
  String name,
  Color Function(AppColorPalette) of,
  String access,
  String usage,
});

final List<_Token> _tokens = [
  (
    name: 'primary',
    of: (p) => p.primary,
    access: 'colorScheme.primary',
    usage: 'Marca e ação principal (botões, seleção).',
  ),
  (
    name: 'onPrimary',
    of: (p) => p.onPrimary,
    access: 'colorScheme.onPrimary',
    usage: 'Texto e ícone sobre primary.',
  ),
  (
    name: 'primaryContainer',
    of: (p) => p.primaryContainer,
    access: 'colorScheme.primaryContainer',
    usage: 'Fundo de itens selecionados, avatar.',
  ),
  (
    name: 'onPrimaryContainer',
    of: (p) => p.onPrimaryContainer,
    access: 'colorScheme.onPrimaryContainer',
    usage: 'Texto sobre primaryContainer.',
  ),
  (
    name: 'brandStart',
    of: (p) => p.brandStart,
    access: 'semanticColors.brandStart',
    usage: 'Início do gradiente da marca.',
  ),
  (
    name: 'brandEnd',
    of: (p) => p.brandEnd,
    access: 'semanticColors.brandEnd',
    usage: 'Fim do gradiente da marca.',
  ),
  (
    name: 'background',
    of: (p) => p.background,
    access: 'scaffoldBackgroundColor',
    usage: 'Fundo das telas.',
  ),
  (
    name: 'surface',
    of: (p) => p.surface,
    access: 'colorScheme.surface',
    usage: 'Cartões, painéis, campos.',
  ),
  (
    name: 'surfaceVariant',
    of: (p) => p.surfaceVariant,
    access: 'colorScheme.surfaceContainerHighest',
    usage: 'Áreas secundárias, blocos de código.',
  ),
  (
    name: 'onSurface',
    of: (p) => p.onSurface,
    access: 'colorScheme.onSurface',
    usage: 'Texto principal.',
  ),
  (
    name: 'onSurfaceMuted',
    of: (p) => p.onSurfaceMuted,
    access: 'semanticColors.muted',
    usage: 'Texto secundário, ícones apagados.',
  ),
  (
    name: 'outline',
    of: (p) => p.outline,
    access: 'colorScheme.outline',
    usage: 'Bordas e divisores.',
  ),
  (
    name: 'success',
    of: (p) => p.success,
    access: 'semanticColors.success',
    usage: 'Elétrico, ecológico, concluído.',
  ),
  (
    name: 'info',
    of: (p) => p.info,
    access: 'semanticColors.info',
    usage: 'Em andamento (motorista a caminho).',
  ),
  (
    name: 'warning',
    of: (p) => p.warning,
    access: 'semanticColors.warning',
    usage: 'Atenção (bateria baixa, senha razoável).',
  ),
  (
    name: 'star',
    of: (p) => p.star,
    access: 'semanticColors.star',
    usage: 'Estrelas de avaliação.',
  ),
  (
    name: 'error',
    of: (p) => p.error,
    access: 'colorScheme.error · semanticColors.danger',
    usage: 'Erros e cancelamento.',
  ),
  (
    name: 'onError',
    of: (p) => p.onError,
    access: 'colorScheme.onError',
    usage: 'Texto sobre error.',
  ),
];

String hexOf(Color color) =>
    '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

class ColorsPage extends StatelessWidget {
  const ColorsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    return DocPage(
      eyebrow: 'Fundamentos',
      title: 'Cores',
      summary:
          'Duas paletas (clara e escura) com os mesmos nomes. Os widgets nunca '
          'leem AppColors direto: usam Theme.of(context).colorScheme ou '
          'context.semanticColors, e o tema troca a paleta sozinho. Toque numa '
          'cor para copiar o hexadecimal.',
      children: [
        const DocHeading('Regras de uso'),
        const DocBullets([
          'Laranja (primary) = marca e ação. Verde (success) = elétrico e ecológico.',
          'Texto principal em onSurface; texto de apoio em semanticColors.muted.',
          'Estados (sucesso, em andamento, atenção, erro) sempre pela cor semântica.',
        ]),
        const DocHeading('Gradiente da marca'),
        Container(
          height: 72,
          decoration: BoxDecoration(
            borderRadius: AppRadius.lgAll,
            gradient: LinearGradient(
              colors: [semantic.brandStart, semantic.brandEnd],
            ),
          ),
          alignment: Alignment.center,
          child: const FastMobLogo(onBrand: true, size: 40),
        ),
        const DocHeading('Tokens'),
        for (final token in _tokens) _TokenRow(token: token),
        const DocHeading('Código'),
        const CodeBlock(r'''
final scheme = Theme.of(context).colorScheme;
final semantic = context.semanticColors;

Icon(Icons.bolt_rounded, color: scheme.primary);
Text('Corrida concluída', style: TextStyle(color: semantic.success));

// Só a documentação e o tema leem a paleta crua:
AppColors.light.primary; // #E85D04
'''),
      ],
    );
  }
}

class _TokenRow extends StatelessWidget {
  const _TokenRow({required this.token});

  final _Token token;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = context.semanticColors.muted;
    final light = token.of(AppColors.light);
    final dark = token.of(AppColors.dark);

    final swatches = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Swatch(color: light, label: 'claro'),
        const Gap.sm(),
        _Swatch(color: dark, label: 'escuro'),
      ],
    );
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(token.name, style: theme.textTheme.titleSmall),
        Text(
          token.access,
          style: theme.textTheme.bodySmall?.copyWith(
            fontFamily: 'monospace',
            fontFamilyFallback: const ['Consolas', 'Menlo'],
            color: theme.colorScheme.primary,
          ),
        ),
        Text(
          token.usage,
          style: theme.textTheme.bodySmall?.copyWith(color: muted),
        ),
      ],
    );

    return Padding(
      key: Key('token_${token.name}'),
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: LayoutBuilder(
        builder: (context, constraints) => constraints.maxWidth < 480
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [info, const Gap.xs(), swatches],
              )
            : Row(
                children: [
                  swatches,
                  const Gap.lg(),
                  Expanded(child: info),
                ],
              ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final hex = hexOf(color);
    final onColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : Colors.black;
    return Tooltip(
      message: 'Copiar $hex',
      child: InkWell(
        borderRadius: AppRadius.mdAll,
        onTap: () async {
          await Clipboard.setData(ClipboardData(text: hex));
          if (!context.mounted) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text('$hex copiado')));
        },
        child: Container(
          width: 104,
          height: 56,
          padding: const EdgeInsets.all(AppSpacing.xs),
          decoration: BoxDecoration(
            color: color,
            borderRadius: AppRadius.mdAll,
            border: Border.all(color: Theme.of(context).colorScheme.outline),
          ),
          alignment: Alignment.bottomLeft,
          child: Text(
            '$label\n$hex',
            style: TextStyle(fontSize: 11, height: 1.2, color: onColor),
          ),
        ),
      ),
    );
  }
}
