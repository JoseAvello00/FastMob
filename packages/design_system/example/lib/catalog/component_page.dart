import 'package:flutter/material.dart';

import 'component_doc.dart';
import 'doc_widgets.dart';

/// The page every component gets: example, code, props, guidelines.
class ComponentPage extends StatelessWidget {
  const ComponentPage({required this.doc, super.key});

  final ComponentDoc doc;

  @override
  Widget build(BuildContext context) {
    return DocPage(
      key: Key('page_${doc.id}'),
      eyebrow: 'Componentes · ${doc.group}',
      title: doc.name,
      summary: doc.summary,
      children: [
        const DocHeading('Exemplo'),
        DemoBox(child: Builder(builder: doc.demo)),
        const DocHeading('Código'),
        CodeBlock(doc.code),
        if (doc.props.isNotEmpty) ...[
          const DocHeading('Propriedades'),
          PropsTable(doc.props),
        ],
        if (doc.dos.isNotEmpty || doc.donts.isNotEmpty) ...[
          const DocHeading('Orientações'),
          Guidelines(dos: doc.dos, donts: doc.donts),
        ],
        if (doc.accessibility case final a11y?) ...[
          const DocHeading('Acessibilidade'),
          DocText(a11y),
        ],
        const DocHeading('Arquivo'),
        DocText('lib/src/components/${doc.source}'),
      ],
    );
  }
}
