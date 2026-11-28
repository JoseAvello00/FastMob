import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'component_doc.dart';

/// Scrollable documentation page with a readable max width.
class DocPage extends StatelessWidget {
  const DocPage({
    required this.title,
    required this.children,
    super.key,
    this.eyebrow,
    this.summary,
  });

  final String title;
  final String? eyebrow;
  final String? summary;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xxxl,
      ),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (eyebrow case final eyebrow?)
                  Text(
                    eyebrow.toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                const Gap.xs(),
                Text(title, style: theme.textTheme.headlineMedium),
                if (summary case final summary?) ...[
                  const Gap.sm(),
                  Text(
                    summary,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: context.semanticColors.muted,
                    ),
                  ),
                ],
                const Gap.lg(),
                ...children,
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Section title inside a [DocPage].
class DocHeading extends StatelessWidget {
  const DocHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl, bottom: AppSpacing.sm),
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}

/// Plain paragraph inside a [DocPage].
class DocText extends StatelessWidget {
  const DocText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
    );
  }
}

/// Bullet list inside a [DocPage].
class DocBullets extends StatelessWidget {
  const DocBullets(this.items, {super.key});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('•  ', style: style),
                Expanded(child: Text(item, style: style)),
              ],
            ),
          ),
      ],
    );
  }
}

/// Framed area where a live example is rendered.
class DemoBox extends StatelessWidget {
  const DemoBox({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.alignment = Alignment.center,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: scheme.outline),
      ),
      child: ClipRRect(
        borderRadius: AppRadius.lgAll,
        child: Padding(
          padding: padding,
          child: Align(alignment: alignment, child: child),
        ),
      ),
    );
  }
}

/// Code snippet with a "Copiar" button.
class CodeBlock extends StatelessWidget {
  const CodeBlock(this.code, {super.key, this.language = 'dart'});

  final String code;
  final String language;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Código copiado'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: AppRadius.mdAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.xs,
              0,
            ),
            child: Row(
              children: [
                Text(
                  language,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: context.semanticColors.muted,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  key: const Key('code_copy'),
                  onPressed: () => _copy(context),
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  label: const Text('Copiar'),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: SelectableText(
              code.trim(),
              style: const TextStyle(
                fontFamily: 'monospace',
                fontFamilyFallback: ['Consolas', 'Menlo', 'Courier New'],
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Constructor parameters. A table on wide screens, cards on phones.
class PropsTable extends StatelessWidget {
  const PropsTable(this.props, {super.key});

  final List<PropDoc> props;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = context.semanticColors.muted;
    final mono = theme.textTheme.bodySmall?.copyWith(
      fontFamily: 'monospace',
      fontFamilyFallback: const ['Consolas', 'Menlo', 'Courier New'],
    );

    Widget name(PropDoc prop) => Text.rich(
      TextSpan(
        text: prop.name,
        style: mono?.copyWith(fontWeight: FontWeight.w700),
        children: [
          if (prop.isRequired)
            TextSpan(
              text: ' *',
              style: TextStyle(color: theme.colorScheme.primary),
            ),
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return Column(
            children: [
              for (final prop in props)
                Card(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        name(prop),
                        const Gap.xxs(),
                        Text(
                          prop.defaultValue == null
                              ? prop.type
                              : '${prop.type} = ${prop.defaultValue}',
                          style: mono?.copyWith(color: muted),
                        ),
                        const Gap.xs(),
                        Text(
                          prop.description,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        }
        return Table(
          columnWidths: const {
            0: FlexColumnWidth(2),
            1: FlexColumnWidth(2),
            2: FlexColumnWidth(1.4),
            3: FlexColumnWidth(4),
          },
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          border: TableBorder(
            horizontalInside: BorderSide(color: theme.colorScheme.outline),
          ),
          children: [
            TableRow(
              children: [
                for (final header in ['Nome', 'Tipo', 'Padrão', 'Descrição'])
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Text(header, style: theme.textTheme.titleSmall),
                  ),
              ],
            ),
            for (final prop in props)
              TableRow(
                children: [
                  _cell(name(prop)),
                  _cell(Text(prop.type, style: mono?.copyWith(color: muted))),
                  _cell(Text(prop.defaultValue ?? '—', style: mono)),
                  _cell(
                    Text(prop.description, style: theme.textTheme.bodySmall),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }

  static Widget _cell(Widget child) =>
      Padding(padding: const EdgeInsets.all(AppSpacing.sm), child: child);
}

/// "Quando usar" / "Evite" cards.
class Guidelines extends StatelessWidget {
  const Guidelines({required this.dos, required this.donts, super.key});

  final List<String> dos;
  final List<String> donts;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final cards = [
      if (dos.isNotEmpty)
        _GuidelineCard(
          title: 'Quando usar',
          icon: Icons.check_circle_rounded,
          color: semantic.success,
          items: dos,
        ),
      if (donts.isNotEmpty)
        _GuidelineCard(
          title: 'Evite',
          icon: Icons.cancel_rounded,
          color: semantic.danger,
          items: donts,
        ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth < 600
          ? Column(
              children: [
                for (final card in cards) ...[card, const Gap.sm()],
              ],
            )
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, card) in cards.indexed) ...[
                    if (i > 0) const Gap.md(),
                    Expanded(child: card),
                  ],
                ],
              ),
            ),
    );
  }
}

class _GuidelineCard extends StatelessWidget {
  const _GuidelineCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.items,
  });

  final String title;
  final IconData icon;
  final Color color;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.mdAll,
        border: Border(top: BorderSide(color: color, width: 3)),
        color: theme.colorScheme.surface,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const Gap.sm(),
                Text(title, style: theme.textTheme.titleSmall),
              ],
            ),
            const Gap.sm(),
            DocBullets(items),
          ],
        ),
      ),
    );
  }
}

/// Row of playground controls above a demo.
class Controls extends StatelessWidget {
  const Controls({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: children,
      ),
    );
  }
}

/// Labeled switch for a playground.
class SwitchControl extends StatelessWidget {
  const SwitchControl({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: value,
      onSelected: onChanged,
    );
  }
}

/// One-of-many choice for a playground.
class ChoiceControl<T> extends StatelessWidget {
  const ChoiceControl({
    required this.values,
    required this.selected,
    required this.onChanged,
    required this.labelOf,
    super.key,
  });

  final List<T> values;
  final T selected;
  final ValueChanged<T> onChanged;
  final String Function(T) labelOf;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final value in values)
          ChoiceChip(
            label: Text(labelOf(value)),
            selected: value == selected,
            onSelected: (_) => onChanged(value),
          ),
      ],
    );
  }
}
