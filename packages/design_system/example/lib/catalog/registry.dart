import 'package:flutter/material.dart';

import '../pages/components/actions_docs.dart';
import '../pages/components/brand_docs.dart';
import '../pages/components/inputs_docs.dart';
import '../pages/components/ride_docs.dart';
import '../pages/components/structure_docs.dart';
import '../pages/foundations/colors_page.dart';
import '../pages/foundations/motion_page.dart';
import '../pages/foundations/spacing_page.dart';
import '../pages/foundations/typography_page.dart';
import '../pages/getting_started_page.dart';
import '../pages/patterns_page.dart';
import 'component_doc.dart';
import 'component_page.dart';

enum CatalogSection {
  start('Começar'),
  foundations('Fundamentos'),
  components('Componentes'),
  patterns('Padrões');

  const CatalogSection(this.label);

  final String label;
}

/// One item of the catalog menu.
class CatalogEntry {
  const CatalogEntry({
    required this.id,
    required this.title,
    required this.section,
    required this.icon,
    required this.builder,
    this.group,
  });

  final String id;
  final String title;
  final CatalogSection section;
  final IconData icon;
  final WidgetBuilder builder;

  /// Sub-group inside "Componentes" (Ações, Campos...).
  final String? group;
}

/// Every component documented in the catalog, in menu order.
final List<ComponentDoc> componentDocs = [
  ...actionDocs,
  ...inputDocs,
  ...rideDocs,
  ...brandDocs,
  ...structureDocs,
];

const _groupIcons = {
  'Ações': Icons.smart_button_outlined,
  'Campos': Icons.edit_outlined,
  'Corrida': Icons.electric_car_outlined,
  'Marca': Icons.bolt_rounded,
  'Estrutura': Icons.dashboard_outlined,
};

final List<CatalogEntry> catalogEntries = [
  CatalogEntry(
    id: 'start',
    title: 'Introdução',
    section: CatalogSection.start,
    icon: Icons.rocket_launch_outlined,
    builder: (_) => const GettingStartedPage(),
  ),
  CatalogEntry(
    id: 'colors',
    title: 'Cores',
    section: CatalogSection.foundations,
    icon: Icons.palette_outlined,
    builder: (_) => const ColorsPage(),
  ),
  CatalogEntry(
    id: 'typography',
    title: 'Tipografia',
    section: CatalogSection.foundations,
    icon: Icons.text_fields,
    builder: (_) => const TypographyPage(),
  ),
  CatalogEntry(
    id: 'spacing',
    title: 'Espaçamento e raios',
    section: CatalogSection.foundations,
    icon: Icons.space_bar,
    builder: (_) => const SpacingPage(),
  ),
  CatalogEntry(
    id: 'motion',
    title: 'Movimento',
    section: CatalogSection.foundations,
    icon: Icons.animation,
    builder: (_) => const MotionPage(),
  ),
  for (final doc in componentDocs)
    CatalogEntry(
      id: doc.id,
      title: doc.name,
      section: CatalogSection.components,
      group: doc.group,
      icon: _groupIcons[doc.group] ?? Icons.widgets_outlined,
      builder: (_) => ComponentPage(doc: doc),
    ),
  CatalogEntry(
    id: 'patterns',
    title: 'Composições de tela',
    section: CatalogSection.patterns,
    icon: Icons.phone_iphone,
    builder: (_) => const PatternsPage(),
  ),
];
