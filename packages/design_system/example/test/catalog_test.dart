import 'dart:io';

import 'package:design_system_gallery/catalog/registry.dart';
import 'package:design_system_gallery/catalog/theme_mode.dart';
import 'package:design_system_gallery/main.dart';
import 'package:design_system_gallery/pages/foundations/colors_page.dart';
import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tall surfaces so the lazy lists build (and lay out) the whole page.
const _phone = Size(360, 6000);
const _desktop = Size(1280, 6000);

void _useSize(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  setUp(() => themeMode.value = ThemeMode.light);

  group('every page opens without errors', () {
    for (final entry in catalogEntries) {
      for (final (label, size) in [
        ('celular', _phone),
        ('computador', _desktop),
      ]) {
        testWidgets('${entry.title} ($label)', (tester) async {
          _useSize(tester, size);
          await tester.pumpWidget(CatalogApp(initialId: entry.id));
          await tester.pump();
          expect(tester.takeException(), isNull);
          // The opened page is the one asked for.
          expect(find.byType(KeyedSubtree), findsWidgets);
          expect(find.byKey(ValueKey(entry.id)), findsOneWidget);
          if (size == _desktop) {
            // The side menu is open and shows the entry.
            expect(find.byKey(Key('menu_${entry.id}')), findsOneWidget);
          }
        });
      }
    }

    testWidgets('dark theme too', (tester) async {
      _useSize(tester, _desktop);
      themeMode.value = ThemeMode.dark;
      for (final entry in catalogEntries) {
        await tester.pumpWidget(
          CatalogApp(key: ValueKey(entry.id), initialId: entry.id),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: entry.id);
      }
    });
  });

  test('every exported component has a catalog page', () {
    final library = File('../lib/fastmob_design_system.dart')
        .readAsStringSync();
    final exported = RegExp(r"export 'src/components/(\w+\.dart)';")
        .allMatches(library)
        .map((m) => m.group(1)!)
        .toSet();
    final documented = componentDocs.map((d) => d.source).toSet();

    expect(exported, isNotEmpty);
    expect(
      exported.difference(documented),
      isEmpty,
      reason: 'sem página no catálogo',
    );
    expect(
      documented.difference(exported),
      isEmpty,
      reason: 'página de arquivo inexistente',
    );
    expect(
      componentDocs.map((d) => d.id).toSet(),
      hasLength(componentDocs.length),
    );
  });

  test('documented facts match the code', () {
    expect(hexOf(AppColors.light.primary), '#E85D04');
    expect(hexOf(AppColors.dark.background), '#15110E');
    expect(PasswordField.strengthOf('abc123'), PasswordStrength.weak);
    expect(PasswordField.strengthOf('abc12345'), PasswordStrength.fair);
    expect(PasswordField.strengthOf('Abc123!xyz'), PasswordStrength.strong);
    expect(PriceText.format(860), r'R$ 8,60');
  });

  testWidgets('"Copiar" puts the code on the clipboard', (tester) async {
    _useSize(tester, _desktop);
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await tester.pumpWidget(const CatalogApp(initialId: 'app-button'));
    await tester.tap(find.byKey(const Key('code_copy')).first);
    await tester.pump();

    expect(copied, contains('AppButton('));
    expect(find.text('Código copiado'), findsOneWidget);
  });

  testWidgets('search filters the menu', (tester) async {
    _useSize(tester, const Size(1280, 900));
    await tester.pumpWidget(const CatalogApp());

    await tester.enterText(find.byKey(const Key('menu_search')), 'star');
    await tester.pump();
    expect(find.byKey(const Key('menu_star-rating')), findsOneWidget);
    expect(find.byKey(const Key('menu_app-button')), findsNothing);

    await tester.enterText(find.byKey(const Key('menu_search')), 'xyzxyz');
    await tester.pump();
    expect(find.byKey(const Key('menu_empty')), findsOneWidget);
  });

  testWidgets('wide screens keep the menu open; tapping opens the page', (
    tester,
  ) async {
    _useSize(tester, const Size(1280, 900));
    await tester.pumpWidget(const CatalogApp());
    await tester.tap(find.byKey(const Key('menu_colors')));
    await tester.pump();
    expect(find.byKey(const Key('token_primary')), findsOneWidget);
  });

  testWidgets('phones use a drawer', (tester) async {
    _useSize(tester, const Size(360, 780));
    await tester.pumpWidget(const CatalogApp());
    expect(find.byKey(const Key('menu_colors')), findsNothing);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('menu_typography')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('type_titleLarge')), findsOneWidget);
    expect(find.byKey(const Key('menu_typography')), findsNothing); // closed
  });

  testWidgets('the theme button cycles light → dark → system', (tester) async {
    _useSize(tester, const Size(1280, 900));
    await tester.pumpWidget(const CatalogApp());

    await tester.tap(find.byKey(const Key('theme_toggle')));
    await tester.pump();
    expect(themeMode.value, ThemeMode.dark);

    await tester.tap(find.byKey(const Key('theme_toggle')));
    await tester.pump();
    expect(themeMode.value, ThemeMode.system);
  });
}
