import 'package:flutter/material.dart';

/// Theme mode chosen in the catalog. One value, one listener: a
/// [ValueNotifier] is enough.
final themeMode = ValueNotifier<ThemeMode>(ThemeMode.system);

/// Cycles system → light → dark.
class ThemeModeButton extends StatelessWidget {
  const ThemeModeButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeMode,
      builder: (context, mode, _) {
        final (icon, label) = switch (mode) {
          ThemeMode.system => (Icons.brightness_auto, 'Tema do sistema'),
          ThemeMode.light => (Icons.light_mode, 'Tema claro'),
          ThemeMode.dark => (Icons.dark_mode, 'Tema escuro'),
        };
        return IconButton(
          key: const Key('theme_toggle'),
          tooltip: label,
          icon: Icon(icon),
          onPressed: () => themeMode.value = switch (mode) {
            ThemeMode.system => ThemeMode.light,
            ThemeMode.light => ThemeMode.dark,
            ThemeMode.dark => ThemeMode.system,
          },
        );
      },
    );
  }
}
