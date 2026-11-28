import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import '../../shared/format.dart';
import '../../shared/map/city_map.dart';
import '../../shared/rides/ride_category_ui.dart';
import 'home_view_model.dart';

class HomeView extends StatefulWidget {
  const HomeView({required this.viewModel, super.key});

  final HomeViewModel viewModel;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showNotice());
  }

  void _showNotice() {
    final notice = widget.viewModel.takeNotice();
    if (notice == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        key: const Key('home_notice'),
        content: Row(
          children: [
            Icon(
              Icons.eco_outlined,
              color: Theme.of(context).colorScheme.onInverseSurface,
            ),
            const Gap.sm(),
            Expanded(child: Text(notice)),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 5),
      ),
    );
  }

  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final topInset = MediaQuery.paddingOf(context).top;
    final height = MediaQuery.sizeOf(context).height;

    return Scaffold(
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final destination = viewModel.destination;
          return Stack(
            children: [
              Positioned.fill(
                child: CityMap(
                  origin: viewModel.origin.location,
                  destination: destination?.location,
                  padding: EdgeInsets.only(
                    top: topInset + 64,
                    bottom: destination == null ? height * 0.42 : height * 0.5,
                  ),
                ),
              ),
              _TopBar(
                firstName: viewModel.session.firstName,
                onLogout: () => viewModel.logout(context),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: BottomPanel(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: height * 0.58),
                    child: SingleChildScrollView(
                      child: destination == null
                          ? _SearchPanel(viewModel: viewModel)
                          : _ChooseRidePanel(viewModel: viewModel),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.firstName, required this.onLogout});

  final String firstName;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const shadow = [
      BoxShadow(color: Color(0x26000000), blurRadius: 8, offset: Offset(0, 2)),
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: AppRadius.pillAll,
                boxShadow: shadow,
              ),
              child: const FastMobLogo(size: 24),
            ),
            const Spacer(),
            Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: shadow,
              ),
              child: PopupMenuButton<void>(
                key: const Key('home_profile'),
                tooltip: 'Perfil',
                position: PopupMenuPosition.under,
                itemBuilder: (_) => [
                  PopupMenuItem<void>(
                    enabled: false,
                    child: Text('Olá, $firstName'),
                  ),
                  PopupMenuItem<void>(
                    key: const Key('home_logout'),
                    onTap: onLogout,
                    child: const Text('Sair'),
                  ),
                ],
                child: AppAvatar(name: firstName, size: 44),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchPanel extends StatelessWidget {
  const _SearchPanel({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Olá, ${viewModel.session.firstName}! Para onde vamos?',
                style: textTheme.titleLarge,
              ),
            ),
          ],
        ),
        const Gap.sm(),
        const Align(
          alignment: Alignment.centerLeft,
          child: StatusChip(
            label: 'Frota 100% elétrica',
            tone: StatusTone.success,
            icon: Icons.bolt_rounded,
          ),
        ),
        const Gap.md(),
        AppTextField(
          key: const Key('home_search'),
          label: 'Destino',
          hint: 'Busque um lugar em Palmas',
          prefixIcon: Icons.search,
          textInputAction: TextInputAction.search,
          onChanged: viewModel.onQueryChanged,
        ),
        const Gap.sm(),
        if (viewModel.suggestions.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: StateView.empty(
              message: 'Nenhum lugar encontrado em Palmas',
              icon: Icons.location_off_outlined,
            ),
          )
        else
          for (final place in viewModel.suggestions)
            LocationTile(
              key: Key('place_${place.id}'),
              title: place.name,
              subtitle: place.address,
              trailing: const Icon(Icons.chevron_right),
              onTap: () => viewModel.selectDestination(place),
            ),
      ],
    );
  }
}

class _ChooseRidePanel extends StatelessWidget {
  const _ChooseRidePanel({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted = context.semanticColors.muted;
    final destination = viewModel.destination!;
    final estimate = viewModel.estimate;
    final quote = viewModel.selectedQuote;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LocationTile(
          kind: LocationKind.origin,
          title: viewModel.origin.name,
          subtitle: viewModel.origin.address,
        ),
        LocationTile(
          title: destination.name,
          subtitle: destination.address,
          trailing: IconButton(
            key: const Key('home_clear_destination'),
            tooltip: 'Trocar destino',
            icon: const Icon(Icons.close),
            onPressed: viewModel.clearDestination,
          ),
        ),
        const Gap.sm(),
        if (estimate == null)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: StateView.loading(message: 'Calculando sua rota…'),
          )
        else ...[
          Row(
            children: [
              Text('Escolha sua corrida', style: textTheme.titleMedium),
              const Spacer(),
              Text(
                '${formatDistance(estimate.distanceMeters)} · '
                '${formatEta(estimate.durationSeconds)}',
                style: textTheme.bodySmall?.copyWith(color: muted),
              ),
            ],
          ),
          const Gap.md(),
          // Height comes from the cards' content (no fixed height), so the
          // cards never overflow with bigger system fonts.
          SingleChildScrollView(
            key: const Key('ride_options'),
            scrollDirection: Axis.horizontal,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, option) in estimate.quotes.indexed) ...[
                    if (index > 0) const Gap.sm(),
                    RideOptionCard(
                      key: Key('ride_${option.category.apiValue}'),
                      name: option.category.label,
                      subtitle: option.category.description,
                      priceCents: option.priceCents,
                      eta: formatEta(option.etaSeconds),
                      icon: option.category.icon,
                      selected: option.category == viewModel.selectedCategory,
                      onTap: () => viewModel.selectCategory(option.category),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (quote != null) ...[
            const Gap.md(),
            Row(
              children: [
                Icon(
                  Icons.eco_outlined,
                  size: 18,
                  color: context.semanticColors.success,
                ),
                const Gap.xs(),
                Expanded(
                  child: Text(
                    'Você evita ${formatCo2(quote.co2AvoidedGrams)} de CO₂ '
                    'nesta corrida',
                    key: const Key('home_co2'),
                    style: textTheme.bodySmall?.copyWith(
                      color: context.semanticColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const Gap.lg(),
          AppButton(
            key: const Key('home_continue'),
            label: 'Continuar com ${viewModel.selectedCategory.label}',
            onPressed: viewModel.canContinue
                ? () => viewModel.continueToConfirm(context)
                : null,
          ),
        ],
      ],
    );
  }
}
