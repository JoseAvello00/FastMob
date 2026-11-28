import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import 'registry.dart';
import 'theme_mode.dart';

/// Catalog layout: fixed side menu on wide screens, drawer on phones.
class CatalogShell extends StatefulWidget {
  const CatalogShell({super.key, this.initialId = 'start'});

  final String initialId;

  /// From this width on the menu stays open beside the page.
  static const wideBreakpoint = 900.0;

  @override
  State<CatalogShell> createState() => _CatalogShellState();
}

class _CatalogShellState extends State<CatalogShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  late String _selectedId = widget.initialId;
  String _query = '';

  CatalogEntry get _selected => catalogEntries.firstWhere(
    (e) => e.id == _selectedId,
    orElse: () => catalogEntries.first,
  );

  void _select(String id, {required bool closeDrawer}) {
    setState(() => _selectedId = id);
    if (closeDrawer) _scaffoldKey.currentState?.closeDrawer();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= CatalogShell.wideBreakpoint;
        final menu = _CatalogMenu(
          selectedId: _selectedId,
          query: _query,
          onQueryChanged: (q) => setState(() => _query = q),
          onSelect: (id) => _select(id, closeDrawer: !wide),
        );
        final page = KeyedSubtree(
          key: ValueKey(_selectedId),
          child: Builder(builder: _selected.builder),
        );

        return Scaffold(
          key: _scaffoldKey,
          appBar: AppBar(
            automaticallyImplyLeading: !wide,
            titleSpacing: wide ? AppSpacing.lg : 0,
            title: const Row(
              children: [
                FastMobLogo(size: 28, showWordmark: false),
                Gap.sm(),
                Flexible(
                  child: Text(
                    'FastMob DS · Catálogo',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            actions: const [ThemeModeButton(), Gap.xs()],
          ),
          drawer: wide ? null : Drawer(child: SafeArea(child: menu)),
          body: wide
              ? Row(
                  children: [
                    SizedBox(width: 300, child: menu),
                    const VerticalDivider(width: 1),
                    Expanded(child: page),
                  ],
                )
              : page,
        );
      },
    );
  }
}

class _CatalogMenu extends StatelessWidget {
  const _CatalogMenu({
    required this.selectedId,
    required this.query,
    required this.onQueryChanged,
    required this.onSelect,
  });

  final String selectedId;
  final String query;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = context.semanticColors.muted;
    final needle = query.trim().toLowerCase();
    final visible = catalogEntries.where((e) {
      if (needle.isEmpty) return true;
      return e.title.toLowerCase().contains(needle) ||
          (e.group?.toLowerCase().contains(needle) ?? false) ||
          e.section.label.toLowerCase().contains(needle);
    }).toList();

    final items = <Widget>[];
    CatalogSection? section;
    String? group;
    for (final entry in visible) {
      if (entry.section != section) {
        section = entry.section;
        group = null;
        items.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.xs,
            ),
            child: Text(
              section.label.toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(color: muted),
            ),
          ),
        );
      }
      if (entry.group != null && entry.group != group) {
        group = entry.group;
        items.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xxs,
            ),
            child: Text(
              group!,
              style: theme.textTheme.titleSmall?.copyWith(color: muted),
            ),
          ),
        );
      }
      items.add(
        ListTile(
          key: Key('menu_${entry.id}'),
          dense: true,
          leading: Icon(entry.icon, size: 20),
          title: Text(entry.title),
          selected: entry.id == selectedId,
          selectedTileColor: theme.colorScheme.primaryContainer,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          onTap: () => onSelect(entry.id),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            0,
          ),
          child: AppTextField(
            key: const Key('menu_search'),
            label: 'Buscar',
            hint: 'Botão, cores, estrelas…',
            prefixIcon: Icons.search,
            onChanged: onQueryChanged,
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? Center(
                  child: Text(
                    'Nenhum item encontrado',
                    key: const Key('menu_empty'),
                    style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.sm,
                    0,
                    AppSpacing.sm,
                    AppSpacing.lg,
                  ),
                  children: items,
                ),
        ),
      ],
    );
  }
}
