import 'package:flutter/widgets.dart';

/// One constructor parameter, as shown in the props table.
class PropDoc {
  const PropDoc(
    this.name,
    this.type,
    this.description, {
    this.defaultValue,
    this.isRequired = false,
  });

  final String name;
  final String type;
  final String description;
  final String? defaultValue;
  final bool isRequired;
}

/// Everything the catalog shows about one public component.
///
/// The catalog renders every [ComponentDoc] with the same `ComponentPage`, so
/// all pages share one layout. A test checks that each file exported from
/// `lib/fastmob_design_system.dart` under `src/components/` has a doc whose
/// [source] matches it.
class ComponentDoc {
  const ComponentDoc({
    required this.id,
    required this.name,
    required this.group,
    required this.source,
    required this.summary,
    required this.demo,
    required this.code,
    this.props = const [],
    this.dos = const [],
    this.donts = const [],
    this.accessibility,
  });

  /// Stable id used by the menu and the tests (`app-button`).
  final String id;

  /// Class name(s) as written in code (`AppButton`).
  final String name;

  /// Menu group ("Ações", "Campos", "Corrida", "Marca", "Estrutura").
  final String group;

  /// File under `lib/src/components/` (`app_button.dart`).
  final String source;

  final String summary;

  /// Live example; may be an interactive playground.
  final WidgetBuilder demo;

  /// Ready-to-copy usage snippet.
  final String code;

  final List<PropDoc> props;
  final List<String> dos;
  final List<String> donts;
  final String? accessibility;
}
