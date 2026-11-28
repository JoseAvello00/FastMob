import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import '../../catalog/component_doc.dart';
import '../../catalog/doc_widgets.dart';

const _group = 'Estrutura';

final structureDocs = <ComponentDoc>[
  ComponentDoc(
    id: 'app-scaffold',
    name: 'AppScaffold',
    group: _group,
    source: 'app_scaffold.dart',
    summary:
        'Scaffold padrão do app: AppBar plana, margem lateral de tela '
        '(AppSpacing.screen) e área inferior para o botão principal.',
    demo: (_) => SizedBox(
      height: 320,
      width: 360,
      child: AppScaffold(
        title: 'Confirmar corrida',
        body: const Center(child: Text('Conteúdo da tela')),
        bottom: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: AppButton(label: 'Confirmar', onPressed: () {}),
        ),
      ),
    ),
    code: r'''
AppScaffold(
  title: 'Confirmar corrida',
  padded: false,                 // listas que vão até a borda
  body: ListView(children: [...]),
  bottom: SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: AppButton(label: 'Confirmar', onPressed: _submit),
    ),
  ),
)
''',
    props: const [
      PropDoc('body', 'Widget', 'Conteúdo.', isRequired: true),
      PropDoc('title', 'String?', 'Título da AppBar.'),
      PropDoc('actions', 'List<Widget>?', 'Ações à direita da AppBar.'),
      PropDoc('leading', 'Widget?', 'Substitui o botão voltar.'),
      PropDoc('bottom', 'Widget?', 'Área fixa embaixo (botão principal).'),
      PropDoc('floatingActionButton', 'Widget?', 'FAB.'),
      PropDoc(
        'padded',
        'bool',
        'Margem lateral no body.',
        defaultValue: 'true',
      ),
      PropDoc('showAppBar', 'bool', 'Mostra a AppBar.', defaultValue: 'true'),
      PropDoc(
        'safeAreaTop',
        'bool',
        'false quando o body pinta sob a barra de status.',
        defaultValue: 'true',
      ),
    ],
    dos: const ['Toda tela sem mapa começa por ele.'],
    donts: const ['Scaffold cru com padding manual: as margens divergem.'],
  ),
  ComponentDoc(
    id: 'app-avatar',
    name: 'AppAvatar',
    group: _group,
    source: 'app_avatar.dart',
    summary:
        'Avatar circular: foto quando imageUrl carrega, senão as iniciais do '
        'nome sobre o laranja claro.',
    demo: (_) => const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppAvatar(name: 'Ana Ribeiro'),
        Gap.md(),
        AppAvatar(name: 'Carlos Souza', size: 56),
        Gap.md(),
        AppAvatar(name: 'Juliana Lima', size: 72),
      ],
    ),
    code: r'''
AppAvatar(name: session.name)
AppAvatar(name: driver.name, imageUrl: driver.photoUrl, size: 72)
''',
    props: const [
      PropDoc('name', 'String', 'Nome (gera as iniciais).', isRequired: true),
      PropDoc('imageUrl', 'String?', 'Foto.'),
      PropDoc('size', 'double', 'Diâmetro.', defaultValue: '40'),
    ],
    dos: const ['Sempre passar o nome, mesmo com foto (fallback).'],
  ),
  ComponentDoc(
    id: 'section-header',
    name: 'SectionHeader',
    group: _group,
    source: 'section_header.dart',
    summary:
        'Rótulo pequeno em maiúsculas que abre um grupo de itens, com ação '
        'opcional à direita ("Ver todos").',
    demo: (_) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SectionHeader(title: 'Lugares salvos'),
        SectionHeader(
          title: 'Últimas corridas',
          actionLabel: 'Ver todas',
          onAction: () {},
        ),
      ],
    ),
    code: r'''
SectionHeader(
  title: 'Últimas corridas',
  actionLabel: 'Ver todas',
  onAction: coordinator.showHistory,
)
''',
    props: const [
      PropDoc('title', 'String', 'Texto do grupo.', isRequired: true),
      PropDoc('actionLabel', 'String?', 'Texto da ação.'),
      PropDoc('onAction', 'VoidCallback?', 'Toque na ação.'),
    ],
  ),
  ComponentDoc(
    id: 'gap',
    name: 'Gap · EmptyDivider',
    group: _group,
    source: 'gap.dart',
    summary:
        'Gap é um espaço fixo da escala de espaçamento que funciona em Row e '
        'Column. EmptyDivider é um divisor com respiro vertical.',
    demo: (context) {
      final primary = Theme.of(context).colorScheme.primaryContainer;
      Widget block() => Container(width: 48, height: 32, color: primary);
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              block(),
              const Gap.xs(),
              block(),
              const Gap.lg(),
              block(),
            ],
          ),
          const EmptyDivider(),
          const Text('Gap.xs (4) · Gap.lg (16)'),
        ],
      );
    },
    code: r'''
Column(
  children: [
    Text('Título'),
    const Gap.sm(),          // 8
    Text('Descrição'),
    const Gap.xl(),          // 24
    AppButton(...),
  ],
)
const Gap(20)                // valor fora da escala: evite
const EmptyDivider(indent: 56)
''',
    props: const [
      PropDoc(
        'size',
        'double',
        'Gap(size); prefira Gap.xxs … Gap.xxl.',
        isRequired: true,
      ),
      PropDoc(
        'indent',
        'double',
        'EmptyDivider: recuo à esquerda.',
        defaultValue: '0',
      ),
    ],
    dos: const ['Gap.<token> entre elementos, em vez de SizedBox.'],
    donts: const ['Números soltos (Gap(13)): use a escala.'],
  ),
  ComponentDoc(
    id: 'state-view',
    name: 'StateView',
    group: _group,
    source: 'state_view.dart',
    summary:
        'Área inteira para os três estados sem conteúdo de uma tela: '
        'carregando, vazio e erro (com "Tentar novamente").',
    demo: (_) => const _StateViewPlayground(),
    code: r'''
switch (viewModel.state) {
  Loading() => const StateView.loading(message: 'Buscando corridas'),
  Empty()   => const StateView.empty(message: 'Nenhuma corrida por aqui'),
  Failed(:final message) =>
      StateView.error(message: message, onRetry: viewModel.load),
  Loaded(:final rides) => _List(rides),
}
''',
    props: const [
      PropDoc('message', 'String?', 'Texto (obrigatório em empty e error).'),
      PropDoc('icon', 'IconData?', 'Ícone de empty/error.'),
      PropDoc('actionLabel', 'String?', 'Texto do botão.'),
      PropDoc(
        'onAction / onRetry',
        'VoidCallback?',
        'Ação do botão (empty / error).',
      ),
    ],
    dos: const ['Todo carregamento de lista ou detalhe trata os três estados.'],
    donts: const ['Tela em branco enquanto carrega.'],
  ),
];

enum _Kind { loading, empty, error }

class _StateViewPlayground extends StatefulWidget {
  const _StateViewPlayground();

  @override
  State<_StateViewPlayground> createState() => _StateViewPlaygroundState();
}

class _StateViewPlaygroundState extends State<_StateViewPlayground> {
  _Kind _kind = _Kind.empty;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Controls(
          children: [
            ChoiceControl<_Kind>(
              values: _Kind.values,
              selected: _kind,
              labelOf: (k) => k.name,
              onChanged: (k) => setState(() => _kind = k),
            ),
          ],
        ),
        SizedBox(
          height: 240,
          child: switch (_kind) {
            _Kind.loading => const StateView.loading(
              message: 'Buscando corridas',
            ),
            _Kind.empty => const StateView.empty(
              message: 'Nenhuma corrida por aqui',
            ),
            _Kind.error => StateView.error(
              message: 'Sem conexão',
              onRetry: () {},
            ),
          },
        ),
      ],
    );
  }
}
