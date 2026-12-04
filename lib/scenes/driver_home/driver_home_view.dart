import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import 'driver_home_view_model.dart';
import 'tabs/achievements_tab.dart';
import 'tabs/drive_tab.dart';
import 'tabs/stations_tab.dart';
import 'tabs/vehicle_tab.dart';

/// Driver area: Dirigir, Eletropostos, Conquistas and Veículo tabs.
class DriverHomeView extends StatefulWidget {
  const DriverHomeView({required this.viewModel, super.key});

  final DriverHomeViewModel viewModel;

  @override
  State<DriverHomeView> createState() => _DriverHomeViewState();
}

class _DriverHomeViewState extends State<DriverHomeView> {
  @override
  void initState() {
    super.initState();
    widget.viewModel
      ..addListener(_showNotice)
      ..load();
  }

  @override
  void dispose() {
    widget.viewModel
      ..removeListener(_showNotice)
      ..dispose();
    super.dispose();
  }

  void _showNotice() {
    final notice = widget.viewModel.takeNotice();
    if (notice == null || !mounted) return;
    final scheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          key: const Key('driver_notice'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 5),
          content: Row(
            children: [
              Icon(Icons.bolt_rounded, color: scheme.onInverseSurface),
              const Gap.sm(),
              Expanded(child: Text(notice)),
            ],
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final profile = viewModel.profile;
        final Widget body;
        if (profile == null) {
          body = viewModel.errorMessage == null
              ? const StateView.loading(message: 'Carregando sua área')
              : StateView.error(
                  message: viewModel.errorMessage!,
                  onRetry: viewModel.load,
                );
        } else {
          body = IndexedStack(
            index: viewModel.tab.index,
            children: [
              DriveTab(viewModel: viewModel),
              StationsTab(viewModel: viewModel),
              AchievementsTab(viewModel: viewModel),
              VehicleTab(viewModel: viewModel),
            ],
          );
        }
        return Scaffold(
          body: body,
          bottomNavigationBar: NavigationBar(
            key: const Key('driver_nav'),
            selectedIndex: viewModel.tab.index,
            onDestinationSelected: (index) =>
                viewModel.selectTab(DriverTab.values[index]),
            destinations: const [
              NavigationDestination(
                key: Key('driver_tab_drive'),
                icon: Icon(Icons.electric_car_outlined),
                selectedIcon: Icon(Icons.electric_car_rounded),
                label: 'Dirigir',
              ),
              NavigationDestination(
                key: Key('driver_tab_stations'),
                icon: Icon(Icons.ev_station_outlined),
                selectedIcon: Icon(Icons.ev_station_rounded),
                label: 'Eletropostos',
              ),
              NavigationDestination(
                key: Key('driver_tab_achievements'),
                icon: Icon(Icons.emoji_events_outlined),
                selectedIcon: Icon(Icons.emoji_events_rounded),
                label: 'Conquistas',
              ),
              NavigationDestination(
                key: Key('driver_tab_vehicle'),
                icon: Icon(Icons.badge_outlined),
                selectedIcon: Icon(Icons.badge_rounded),
                label: 'Veículo',
              ),
            ],
          ),
        );
      },
    );
  }
}
