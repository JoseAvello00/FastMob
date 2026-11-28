import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import '../../catalog/component_doc.dart';
import '../../catalog/doc_widgets.dart';

const _group = 'Marca';

final brandDocs = <ComponentDoc>[
  ComponentDoc(
    id: 'fastmob-logo',
    name: 'FastMobLogo',
    group: _group,
    source: 'fastmob_logo.dart',
    summary:
        'Marca do FastMob: quadrado arredondado com um raio, seguido do nome. '
        'onBrand deixa tudo branco para usar sobre o gradiente laranja.',
    demo: (_) => const _LogoPlayground(),
    code: r'''
const FastMobLogo()                           // laranja, texto segue o tema
const FastMobLogo(onBrand: true)              // branco, sobre o gradiente
const FastMobLogo(size: 32, showWordmark: false) // só o símbolo
''',
    props: const [
      PropDoc('size', 'double', 'Lado do símbolo.', defaultValue: '56'),
      PropDoc(
        'onBrand',
        'bool',
        'Versão branca para fundo laranja.',
        defaultValue: 'false',
      ),
      PropDoc('showWordmark', 'bool', 'Mostra o nome.', defaultValue: 'true'),
    ],
    dos: const ['Topo das telas de entrada e splash.'],
    donts: const ['Recolorir ou trocar o raio por outro ícone.'],
  ),
  ComponentDoc(
    id: 'brand-header',
    name: 'BrandHeader',
    group: _group,
    source: 'brand_header.dart',
    summary:
        'Topo laranja das telas de entrada (login e cadastro), com logo, '
        'título e subtítulo. Pinta sob a barra de status: use num AppScaffold '
        'com safeAreaTop: false.',
    demo: (_) => const SizedBox(
      width: 420,
      child: BrandHeader(
        title: 'Mobilidade 100% elétrica',
        subtitle: 'Corridas em Palmas sem emissão no trajeto.',
      ),
    ),
    code: r'''
AppScaffold(
  showAppBar: false,
  safeAreaTop: false,
  padded: false,
  body: Column(
    children: [
      const BrandHeader(
        title: 'Mobilidade 100% elétrica',
        subtitle: 'Corridas em Palmas sem emissão no trajeto.',
      ),
      Expanded(child: _Form(viewModel: viewModel)),
    ],
  ),
)
''',
    props: const [
      PropDoc('title', 'String', 'Frase principal.', isRequired: true),
      PropDoc('subtitle', 'String?', 'Frase de apoio.'),
    ],
    dos: const ['Só nas telas de entrada.'],
    donts: const ['Dentro de telas com AppBar: os dois disputam o topo.'],
  ),
];

class _LogoPlayground extends StatefulWidget {
  const _LogoPlayground();

  @override
  State<_LogoPlayground> createState() => _LogoPlaygroundState();
}

class _LogoPlaygroundState extends State<_LogoPlayground> {
  bool _onBrand = false;
  bool _wordmark = true;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Controls(
          children: [
            SwitchControl(
              label: 'onBrand',
              value: _onBrand,
              onChanged: (v) => setState(() => _onBrand = v),
            ),
            SwitchControl(
              label: 'nome',
              value: _wordmark,
              onChanged: (v) => setState(() => _wordmark = v),
            ),
          ],
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AppRadius.lgAll,
            gradient: _onBrand
                ? LinearGradient(
                    colors: [semantic.brandStart, semantic.brandEnd],
                  )
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: FastMobLogo(onBrand: _onBrand, showWordmark: _wordmark),
          ),
        ),
      ],
    );
  }
}
