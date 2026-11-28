import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import '../../catalog/component_doc.dart';
import '../../catalog/doc_widgets.dart';

const _group = 'Ações';

final actionDocs = <ComponentDoc>[
  ComponentDoc(
    id: 'app-button',
    name: 'AppButton',
    group: _group,
    source: 'app_button.dart',
    summary:
        'Botão do design system em três pesos: primary (ação principal da '
        'tela), secondary (alternativa) e text (ação discreta). Com isLoading '
        'mostra um spinner e ignora toques, para ligar direto a um comando da '
        'ViewModel.',
    demo: (_) => const _ButtonPlayground(),
    code: r'''
AppButton(
  label: 'Confirmar Eco · R$ 12,40',
  icon: Icons.bolt_rounded,
  isLoading: viewModel.isRequesting,
  onPressed: viewModel.submit,
)

AppButton.secondary(label: 'Cancelar corrida', onPressed: onCancel)

AppButton.text(label: 'Pular', onPressed: onSkip)
''',
    props: const [
      PropDoc('label', 'String', 'Texto do botão.', isRequired: true),
      PropDoc(
        'onPressed',
        'VoidCallback?',
        'Ação do toque. null deixa o botão desabilitado.',
        isRequired: true,
      ),
      PropDoc(
        'variant',
        'AppButtonVariant',
        'primary, secondary ou text. Os construtores nomeados já escolhem.',
        defaultValue: 'primary',
      ),
      PropDoc(
        'isLoading',
        'bool',
        'Mostra spinner e bloqueia toques.',
        defaultValue: 'false',
      ),
      PropDoc('icon', 'IconData?', 'Ícone antes do texto.'),
      PropDoc(
        'expanded',
        'bool',
        'Ocupa toda a largura. text começa com false.',
        defaultValue: 'true',
      ),
    ],
    dos: const [
      'Um único primary por tela, para a ação que leva adiante.',
      'Texto com verbo e contexto: "Confirmar Eco · R\$ 12,40".',
      'isLoading enquanto a ViewModel espera o servidor.',
    ],
    donts: const [
      'Dois primary lado a lado: use secondary para a alternativa.',
      'Desabilitar sem explicar o motivo na tela.',
      'Montar um ElevatedButton próprio: perde o tema e o estado de carga.',
    ],
    accessibility:
        'Altura mínima de 52 px (área de toque confortável). Com isLoading o '
        'rótulo some da tela, então mantenha um título claro na tela que diga '
        'o que está acontecendo.',
  ),
];

class _ButtonPlayground extends StatefulWidget {
  const _ButtonPlayground();

  @override
  State<_ButtonPlayground> createState() => _ButtonPlaygroundState();
}

class _ButtonPlaygroundState extends State<_ButtonPlayground> {
  AppButtonVariant _variant = AppButtonVariant.primary;
  bool _loading = false;
  bool _enabled = true;
  bool _icon = true;
  int _taps = 0;

  @override
  Widget build(BuildContext context) {
    final onPressed = _enabled ? () => setState(() => _taps++) : null;
    final icon = _icon ? Icons.bolt_rounded : null;
    final button = switch (_variant) {
      AppButtonVariant.primary => AppButton(
        label: 'Confirmar corrida',
        icon: icon,
        isLoading: _loading,
        onPressed: onPressed,
      ),
      AppButtonVariant.secondary => AppButton.secondary(
        label: 'Cancelar corrida',
        icon: icon,
        isLoading: _loading,
        onPressed: onPressed,
      ),
      AppButtonVariant.text => AppButton.text(
        label: 'Pular',
        icon: icon,
        isLoading: _loading,
        onPressed: onPressed,
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Controls(
          children: [
            ChoiceControl<AppButtonVariant>(
              values: AppButtonVariant.values,
              selected: _variant,
              labelOf: (v) => v.name,
              onChanged: (v) => setState(() => _variant = v),
            ),
            SwitchControl(
              label: 'carregando',
              value: _loading,
              onChanged: (v) => setState(() => _loading = v),
            ),
            SwitchControl(
              label: 'habilitado',
              value: _enabled,
              onChanged: (v) => setState(() => _enabled = v),
            ),
            SwitchControl(
              label: 'ícone',
              value: _icon,
              onChanged: (v) => setState(() => _icon = v),
            ),
          ],
        ),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: button,
          ),
        ),
        const Gap.sm(),
        Text(
          'Toques: $_taps',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
