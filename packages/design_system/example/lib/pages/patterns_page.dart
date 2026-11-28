import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import '../catalog/doc_widgets.dart';

/// Screens assembled only from design-system pieces, as the app does.
class PatternsPage extends StatelessWidget {
  const PatternsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const DocPage(
      eyebrow: 'Padrões',
      title: 'Composições de tela',
      summary:
          'Como os componentes se combinam nas telas do FastMob. Cada moldura '
          'tem o tamanho de um celular e usa só peças do design system.',
      children: [
        DocHeading('Entrada'),
        DocText(
          'BrandHeader no topo, AppSegmentedTabs para alternar Entrar/Criar '
          'conta, campos e um único botão primary.',
        ),
        _PhoneFrame(child: _EntryPattern()),
        DocHeading('Escolher a corrida'),
        DocText(
          'Mapa ao fundo, BottomPanel com o destino, RideOptionCard em lista '
          'horizontal, ImpactCard e o botão com categoria e preço.',
        ),
        _PhoneFrame(child: _ChooseRidePattern()),
        DocHeading('Avaliação'),
        DocText(
          'StatusChip de sucesso, AppAvatar, StarRating, comentário opcional e '
          'a ação principal embaixo, com "Pular" como text.',
        ),
        _PhoneFrame(child: _RatePattern()),
      ],
    );
  }
}

class _PhoneFrame extends StatelessWidget {
  const _PhoneFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 360,
        height: 640,
        decoration: BoxDecoration(
          borderRadius: AppRadius.xlAll,
          border: Border.all(
            color: Theme.of(context).colorScheme.outline,
            width: 6,
          ),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.all(
            Radius.circular(AppRadius.xl - 6),
          ),
          child: Material(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: child,
          ),
        ),
      ),
    );
  }
}

class _EntryPattern extends StatefulWidget {
  const _EntryPattern();

  @override
  State<_EntryPattern> createState() => _EntryPatternState();
}

class _EntryPatternState extends State<_EntryPattern> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const BrandHeader(
            title: 'Mobilidade 100% elétrica',
            subtitle: 'Corridas em Palmas sem emissão.',
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSegmentedTabs(
                  labels: const ['Entrar', 'Criar conta'],
                  selectedIndex: _tab,
                  onChanged: (i) => setState(() => _tab = i),
                ),
                const Gap.lg(),
                if (_tab == 1) ...[
                  const AppTextField(
                    label: 'Nome',
                    prefixIcon: Icons.person_outline,
                  ),
                  const Gap.md(),
                ],
                const AppTextField(
                  label: 'E-mail',
                  prefixIcon: Icons.mail_outline,
                ),
                const Gap.md(),
                PasswordField(showStrength: _tab == 1),
                const Gap.lg(),
                AppButton(
                  label: _tab == 0 ? 'Entrar' : 'Criar conta',
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChooseRidePattern extends StatefulWidget {
  const _ChooseRidePattern();

  @override
  State<_ChooseRidePattern> createState() => _ChooseRidePatternState();
}

class _ChooseRidePatternState extends State<_ChooseRidePattern> {
  int _selected = 0;

  static const _options = [
    ('Eco', 'Compacto', 1240, '4 min', Icons.electric_car_outlined),
    ('Conforto', 'Sedã', 1790, '6 min', Icons.directions_car_filled_outlined),
    ('Moto', 'Ágil', 860, '3 min', Icons.electric_moped_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final (name, _, cents, _, _) = _options[_selected];
    return Stack(
      children: [
        Positioned.fill(
          child: ColoredBox(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Align(
              alignment: const Alignment(0, -0.6),
              child: Icon(
                Icons.location_on,
                size: 48,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: BottomPanel(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const LocationTile(
                  title: 'Aeroporto de Palmas',
                  subtitle: 'Av. Joaquim Teotônio Segurado',
                ),
                const Gap.sm(),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, (n, sub, c, eta, icon))
                            in _options.indexed) ...[
                          if (i > 0) const Gap.sm(),
                          RideOptionCard(
                            name: n,
                            subtitle: sub,
                            priceCents: c,
                            eta: eta,
                            icon: icon,
                            selected: i == _selected,
                            onTap: () => setState(() => _selected = i),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const Gap.md(),
                const ImpactCard(value: '1,2 kg de CO₂ evitados'),
                const Gap.md(),
                AppButton(
                  label: 'Continuar com $name · ${PriceText.format(cents)}',
                  icon: Icons.bolt_rounded,
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RatePattern extends StatefulWidget {
  const _RatePattern();

  @override
  State<_RatePattern> createState() => _RatePatternState();
}

class _RatePatternState extends State<_RatePattern> {
  int _stars = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: StatusChip(
                  label: 'Corrida concluída',
                  tone: StatusTone.success,
                  icon: Icons.check_circle_outline,
                ),
              ),
              const Gap.lg(),
              const Center(child: AppAvatar(name: 'Carlos Souza', size: 72)),
              const Gap.md(),
              Text(
                'Como foi a corrida com Carlos Souza?',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const Gap.lg(),
              Center(
                child: StarRating(
                  value: _stars,
                  onChanged: (v) => setState(() => _stars = v),
                ),
              ),
              const Gap.lg(),
              const AppTextField(label: 'Comentário (opcional)', maxLines: 3),
              const Gap.md(),
              const ImpactCard(value: '1,2 kg de CO₂ evitados'),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppButton(
                label: 'Enviar avaliação',
                onPressed: _stars == 0 ? null : () {},
              ),
              AppButton.text(label: 'Pular', onPressed: () {}),
            ],
          ),
        ),
      ],
    );
  }
}
