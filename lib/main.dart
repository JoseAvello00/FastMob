import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import 'shared/app_services.dart';
import 'scenes/auth/auth_factory.dart';

void main() {
  // Swap for AppServices.realAuth() to log in against the real API.
  final services = AppServices.mock();

  // The first scene is built once, here. Building it inside FastMobApp.build
  // would create new, empty ViewModels on every rebuild (a hot reload, for
  // one), while the text fields kept showing what had been typed.
  runApp(FastMobApp(home: AuthFactory.make(services)));
}

class FastMobApp extends StatelessWidget {
  const FastMobApp({required this.home, super.key});

  final Widget home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FastMob',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: home,
    );
  }
}
