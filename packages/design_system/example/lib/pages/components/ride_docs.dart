import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import '../../catalog/component_doc.dart';
import '../../catalog/doc_widgets.dart';

const _group = 'Corrida';

final rideDocs = <ComponentDoc>[
  ComponentDoc(
    id: 'ride-option-card',
    name: 'RideOptionCard',
    group: _group,
    source: 'ride_option_card.dart',
    summary:
        'Cartão selecionável de uma categoria de corrida (Eco, Eco Conforto, '
        'Moto Elétrica) com preço e tempo de chegada. Mede-se pelo conteúdo.',
    demo: (_) => const _RideOptionsDemo(),
    code: r'''
SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  child: IntrinsicHeight(            // altura pelo conteúdo, não fixa
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final quote in quotes)
          RideOptionCard(
            name: quote.category.label,
            subtitle: quote.category.description,
            priceCents: quote.priceCents,
            eta: formatEta(quote.etaSeconds),
            icon: quote.category.icon,
            selected: quote.category == viewModel.selectedCategory,
            onTap: () => viewModel.selectCategory(quote.category),
          ),
      ],
    ),
  ),
)
''',
    props: const [
      PropDoc('name', 'String', 'Nome da categoria.', isRequired: true),
      PropDoc('subtitle', 'String', 'Descrição curta.', isRequired: true),
      PropDoc('priceCents', 'int', 'Preço em centavos.', isRequired: true),
      PropDoc(
        'eta',
        'String',
        'Tempo de chegada já formatado.',
        isRequired: true,
      ),
      PropDoc('icon', 'IconData', 'Ícone do veículo.', isRequired: true),
      PropDoc('onTap', 'VoidCallback', 'Selecionar.', isRequired: true),
      PropDoc(
        'selected',
        'bool',
        'Borda e fundo laranja.',
        defaultValue: 'false',
      ),
    ],
    dos: const [
      'Lista horizontal com IntrinsicHeight, como no exemplo.',
      'Sempre uma opção selecionada.',
    ],
    donts: const [
      'Altura fixa na lista: corta o cartão com fonte grande do sistema.',
      'Preço em double: o DS só aceita centavos (int).',
    ],
    accessibility:
        'O cartão é lido como um botão único: "Eco, R\$ 12,40, chega em '
        '4 min", com estado selecionado.',
  ),
  ComponentDoc(
    id: 'location-tile',
    name: 'LocationTile',
    group: _group,
    source: 'location_tile.dart',
    summary:
        'Linha de endereço com marcador à esquerda: origem (círculo), parada '
        'ou destino (pino). Aceita subtítulo, widget à direita e toque.',
    demo: (_) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const LocationTile(
          kind: LocationKind.origin,
          title: 'Meu local',
          subtitle: 'Quadra 104 Sul, Palmas',
        ),
        const LocationTile(
          kind: LocationKind.stop,
          title: 'Parada',
          subtitle: 'Praça dos Girassóis',
        ),
        LocationTile(
          title: 'Aeroporto de Palmas',
          subtitle: 'Av. Joaquim Teotônio Segurado',
          trailing: const PriceText(cents: 3290),
          onTap: () {},
        ),
      ],
    ),
    code: r'''
LocationTile(
  kind: LocationKind.origin,       // origin | stop | destination (padrão)
  title: 'Meu local',
  subtitle: 'Quadra 104 Sul, Palmas',
)

LocationTile(
  title: place.name,
  subtitle: place.address,
  trailing: const Icon(Icons.chevron_right),
  onTap: () => viewModel.selectDestination(place),
)
''',
    props: const [
      PropDoc('title', 'String', 'Nome do lugar.', isRequired: true),
      PropDoc('subtitle', 'String?', 'Endereço.'),
      PropDoc(
        'kind',
        'LocationKind',
        'origin, stop ou destination: muda o marcador.',
        defaultValue: 'destination',
      ),
      PropDoc('trailing', 'Widget?', 'Preço, seta ou ação à direita.'),
      PropDoc('onTap', 'VoidCallback?', 'Torna a linha tocável.'),
    ],
    dos: const ['Sugestões de busca e resumo de origem/destino.'],
    donts: const [
      'Endereço longo no título: título é o nome, endereço vai no subtítulo.',
    ],
  ),
  ComponentDoc(
    id: 'driver-card',
    name: 'DriverCard',
    group: _group,
    source: 'driver_card.dart',
    summary:
        'Motorista e veículo enquanto a corrida está a caminho ou em viagem: '
        'foto ou iniciais, nota, carro, placa, bateria do elétrico e atalhos '
        'de ligar e mensagem.',
    demo: (_) => const _DriverCardDemo(),
    code: r'''
DriverCard(
  name: driver.name,
  rating: driver.rating,           // 4.9 → "4,9"
  vehicle: driver.vehicle,         // "BYD Dolphin Mini branco"
  plate: driver.plate,
  batteryPercent: driver.batteryPercent,
  onCall: () => launchCall(driver),
  onMessage: () => openChat(driver),
)
''',
    props: const [
      PropDoc('name', 'String', 'Nome do motorista.', isRequired: true),
      PropDoc('rating', 'double', 'Nota de 0 a 5.', isRequired: true),
      PropDoc('vehicle', 'String', 'Modelo e cor.', isRequired: true),
      PropDoc('plate', 'String', 'Placa.', isRequired: true),
      PropDoc('imageUrl', 'String?', 'Foto; sem ela mostra as iniciais.'),
      PropDoc('batteryPercent', 'int?', 'Carga do veículo elétrico, 0 a 100.'),
      PropDoc('onCall', 'VoidCallback?', 'Mostra o botão de ligar.'),
      PropDoc('onMessage', 'VoidCallback?', 'Mostra o botão de mensagem.'),
    ],
    dos: const ['Mostrar a placa em destaque: é o que o passageiro confere.'],
    donts: const [
      'Botões de ligar/mensagem sem ação: passe null para escondê-los.',
    ],
  ),
  ComponentDoc(
    id: 'impact-card',
    name: 'ImpactCard',
    group: _group,
    source: 'impact_card.dart',
    summary:
        'Cartão verde com o ganho ambiental da corrida. Recebe os textos '
        'prontos: o DS não sabe calcular CO₂.',
    demo: (_) => const ImpactCard(
      value: '1,2 kg de CO₂ evitados',
      description: 'Comparado a um veículo a combustão no mesmo trajeto.',
    ),
    code: r'''
ImpactCard(
  value: '${formatCo2(quote.co2AvoidedGrams)} de CO₂ evitados',
  description: 'Comparado a um veículo a combustão no mesmo trajeto.',
)
''',
    props: const [
      PropDoc('value', 'String', 'Número principal.', isRequired: true),
      PropDoc(
        'title',
        'String',
        'Título.',
        defaultValue: "'Corrida 100% elétrica'",
      ),
      PropDoc('description', 'String?', 'Explicação abaixo.'),
      PropDoc('icon', 'IconData', 'Ícone.', defaultValue: 'Icons.eco_outlined'),
    ],
    dos: const [
      'Em toda tela ligada a uma corrida: é o diferencial do FastMob.',
    ],
    donts: const [
      'Usar o verde dele para ações: verde = ecológico, laranja = ação.',
    ],
  ),
  ComponentDoc(
    id: 'status-chip',
    name: 'StatusChip',
    group: _group,
    source: 'status_chip.dart',
    summary:
        'Pílula que nomeia o estado de algo ("Motorista a caminho"). O tom '
        'escolhe a cor semântica.',
    demo: (_) => const _StatusChipPlayground(),
    code: r'''
StatusChip(
  label: 'Motorista a caminho · 4 min',
  tone: StatusTone.info,            // neutral | success | info | warning | danger
  icon: Icons.electric_car_outlined,
)
''',
    props: const [
      PropDoc('label', 'String', 'Texto curto.', isRequired: true),
      PropDoc(
        'tone',
        'StatusTone',
        'neutral, success, info, warning ou danger.',
        defaultValue: 'neutral',
      ),
      PropDoc('icon', 'IconData?', 'Ícone à esquerda.'),
    ],
    dos: const [
      'success para elétrico/concluído, info para em andamento, danger para cancelado.',
    ],
    donts: const ['Usar como botão: o chip não é tocável.'],
  ),
  ComponentDoc(
    id: 'price-text',
    name: 'PriceText',
    group: _group,
    source: 'price_text.dart',
    summary:
        'Preço em reais a partir de centavos (1240 → R\$ 12,40), com dígitos '
        'tabulares para alinhar colunas. PriceText.format devolve só a string.',
    demo: (context) {
      final theme = Theme.of(context);
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PriceText(cents: 1240, style: theme.textTheme.headlineMedium),
          const Gap.sm(),
          const PriceText(cents: 123456),
          const Gap.sm(),
          Text('PriceText.format(860) → "${PriceText.format(860)}"'),
        ],
      );
    },
    code: r'''
PriceText(cents: ride.priceCents, style: theme.textTheme.titleLarge)

// Em textos compostos:
'Confirmar ${category.label} · ${PriceText.format(quote.priceCents)}'
''',
    props: const [
      PropDoc('cents', 'int', 'Valor em centavos.', isRequired: true),
      PropDoc('style', 'TextStyle?', 'Estilo; recebe dígitos tabulares.'),
    ],
    dos: const ['Dinheiro sempre em centavos (int), como a API manda.'],
    donts: const ['Formatar preço na mão com toStringAsFixed.'],
  ),
  ComponentDoc(
    id: 'bottom-panel',
    name: 'BottomPanel',
    group: _group,
    source: 'bottom_panel.dart',
    summary:
        'Folha que sobe da parte de baixo das telas com mapa, com alça de '
        'arrastar. Só se ajusta ao filho: posicione com Align(bottomCenter).',
    demo: (context) => SizedBox(
      height: 300,
      child: Stack(
        children: [
          Positioned.fill(
            child: ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Center(
                child: Icon(
                  Icons.map_outlined,
                  size: 64,
                  color: context.semanticColors.muted,
                ),
              ),
            ),
          ),
          const Align(
            alignment: Alignment.bottomCenter,
            child: BottomPanel(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Para onde vamos?'),
                  Gap.md(),
                  AppTextField(label: 'Destino', prefixIcon: Icons.search),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
    code: r'''
Stack(
  children: [
    Positioned.fill(child: CityMap(...)),
    Align(
      alignment: Alignment.bottomCenter,
      child: BottomPanel(child: _SearchPanel(viewModel: viewModel)),
    ),
  ],
)
''',
    props: const [
      PropDoc('child', 'Widget', 'Conteúdo do painel.', isRequired: true),
    ],
    dos: const [
      'Conteúdo longo dentro de SingleChildScrollView com altura máxima.',
    ],
    donts: const [
      'Usar fora de telas de mapa: para formulários use AppScaffold.',
    ],
  ),
];

class _RideOptionsDemo extends StatefulWidget {
  const _RideOptionsDemo();

  @override
  State<_RideOptionsDemo> createState() => _RideOptionsDemoState();
}

class _RideOptionsDemoState extends State<_RideOptionsDemo> {
  int _selected = 0;

  static const _options = [
    ('Eco', 'Compacto elétrico', 1240, '4 min', Icons.electric_car_outlined),
    (
      'Eco Conforto',
      'Sedã elétrico',
      1790,
      '6 min',
      Icons.directions_car_filled_outlined,
    ),
    ('Moto Elétrica', 'Mais ágil', 860, '3 min', Icons.electric_moped_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, (name, sub, cents, eta, icon))
                in _options.indexed) ...[
              if (i > 0) const Gap.sm(),
              RideOptionCard(
                name: name,
                subtitle: sub,
                priceCents: cents,
                eta: eta,
                icon: icon,
                selected: i == _selected,
                onTap: () => setState(() => _selected = i),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DriverCardDemo extends StatefulWidget {
  const _DriverCardDemo();

  @override
  State<_DriverCardDemo> createState() => _DriverCardDemoState();
}

class _DriverCardDemoState extends State<_DriverCardDemo> {
  bool _battery = true;
  bool _actions = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Controls(
          children: [
            SwitchControl(
              label: 'bateria',
              value: _battery,
              onChanged: (v) => setState(() => _battery = v),
            ),
            SwitchControl(
              label: 'ligar/mensagem',
              value: _actions,
              onChanged: (v) => setState(() => _actions = v),
            ),
          ],
        ),
        DriverCard(
          name: 'Carlos Souza',
          rating: 4.9,
          vehicle: 'BYD Dolphin Mini branco',
          plate: 'RKT-2E31',
          batteryPercent: _battery ? 82 : null,
          onCall: _actions ? () {} : null,
          onMessage: _actions ? () {} : null,
        ),
      ],
    );
  }
}

class _StatusChipPlayground extends StatefulWidget {
  const _StatusChipPlayground();

  @override
  State<_StatusChipPlayground> createState() => _StatusChipPlaygroundState();
}

class _StatusChipPlaygroundState extends State<_StatusChipPlayground> {
  StatusTone _tone = StatusTone.info;
  bool _icon = true;

  static const _labels = {
    StatusTone.neutral: 'Procurando motorista',
    StatusTone.success: 'Corrida concluída',
    StatusTone.info: 'Motorista a caminho',
    StatusTone.warning: 'Bateria baixa',
    StatusTone.danger: 'Cancelada',
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Controls(
          children: [
            ChoiceControl<StatusTone>(
              values: StatusTone.values,
              selected: _tone,
              labelOf: (t) => t.name,
              onChanged: (t) => setState(() => _tone = t),
            ),
            SwitchControl(
              label: 'ícone',
              value: _icon,
              onChanged: (v) => setState(() => _icon = v),
            ),
          ],
        ),
        StatusChip(
          label: _labels[_tone]!,
          tone: _tone,
          icon: _icon ? Icons.bolt_rounded : null,
        ),
      ],
    );
  }
}
