import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import 'catalog/shell.dart';
import 'catalog/theme_mode.dart';

/// Developer catalog of the FastMob design system: foundations, every
/// component with live example, props and code, and screen patterns.
void main() => runApp(const CatalogApp());

class CatalogApp extends StatelessWidget {
  const CatalogApp({super.key, this.initialId = 'start'});

  /// Page opened first (tests open each page directly).
  final String initialId;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeMode,
      builder: (context, mode, _) => MaterialApp(
        title: 'FastMob DS · Catálogo',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: mode,
        home: CatalogShell(initialId: initialId),
      ),
    );
  }
}
