import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

enum AuthTab { login, signUp }

/// Entry screen: orange header, "Entrar | Criar conta" tabs and the form of
/// the chosen tab.
///
/// Both forms stay mounted (IndexedStack), so switching tabs keeps what was
/// typed. Which tab is visible is plain UI state, so it lives here and not in
/// a ViewModel.
class AuthView extends StatefulWidget {
  const AuthView({
    required this.login,
    required this.signUp,
    super.key,
    this.initialTab = AuthTab.login,
  });

  final Widget login;
  final Widget signUp;
  final AuthTab initialTab;

  @override
  State<AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<AuthView> {
  late AuthTab _tab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      showAppBar: false,
      padded: false,
      safeAreaTop: false,
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const BrandHeader(
              title: 'Mobilidade 100% elétrica.',
              subtitle:
                  'Corridas rápidas, silenciosas e sem emissão em Palmas.',
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppSegmentedTabs(
                    key: const Key('auth_tabs'),
                    labels: const ['Entrar', 'Criar conta'],
                    selectedIndex: _tab.index,
                    onChanged: (index) =>
                        setState(() => _tab = AuthTab.values[index]),
                  ),
                  const Gap.xl(),
                  IndexedStack(
                    index: _tab.index,
                    children: [widget.login, widget.signUp],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
