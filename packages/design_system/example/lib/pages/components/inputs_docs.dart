import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import '../../catalog/component_doc.dart';
import '../../catalog/doc_widgets.dart';

const _group = 'Campos';

final inputDocs = <ComponentDoc>[
  ComponentDoc(
    id: 'app-text-field',
    name: 'AppTextField',
    group: _group,
    source: 'app_text_field.dart',
    summary:
        'Campo de texto com a decoração do tema. A validação fica fora: a '
        'ViewModel decide a mensagem e o campo só a mostra em errorText.',
    demo: (_) => const _TextFieldPlayground(),
    code: r'''
AppTextField(
  label: 'E-mail',
  hint: 'voce@exemplo.com',
  keyboardType: TextInputType.emailAddress,
  textInputAction: TextInputAction.next,
  autofillHints: const [AutofillHints.email],
  prefixIcon: Icons.mail_outline,
  errorText: viewModel.emailError,
  onChanged: viewModel.onEmailChanged,
)
''',
    props: const [
      PropDoc('label', 'String', 'Rótulo flutuante.', isRequired: true),
      PropDoc('controller', 'TextEditingController?', 'Controle do texto.'),
      PropDoc('hint', 'String?', 'Exemplo dentro do campo vazio.'),
      PropDoc('errorText', 'String?', 'Mensagem de erro (borda vermelha).'),
      PropDoc(
        'helperText',
        'String?',
        'Ajuda abaixo do campo (ex.: "12/280").',
      ),
      PropDoc('keyboardType', 'TextInputType?', 'Teclado adequado ao dado.'),
      PropDoc('textInputAction', 'TextInputAction?', 'Botão "próximo"/"ok".'),
      PropDoc(
        'textCapitalization',
        'TextCapitalization',
        'Maiúsculas automáticas.',
        defaultValue: 'none',
      ),
      PropDoc('obscureText', 'bool', 'Esconde o texto.', defaultValue: 'false'),
      PropDoc('enabled', 'bool', 'Aceita edição.', defaultValue: 'true'),
      PropDoc('autofocus', 'bool', 'Foca ao abrir.', defaultValue: 'false'),
      PropDoc('maxLines', 'int', 'Linhas visíveis.', defaultValue: '1'),
      PropDoc('prefixIcon', 'IconData?', 'Ícone à esquerda.'),
      PropDoc('suffix', 'Widget?', 'Widget à direita (ex.: botão limpar).'),
      PropDoc(
        'inputFormatters',
        'List<TextInputFormatter>?',
        'Máscaras e limites (ex.: LengthLimitingTextInputFormatter).',
      ),
      PropDoc(
        'autofillHints',
        'Iterable<String>?',
        'Preenchimento automático.',
      ),
      PropDoc('onChanged', 'ValueChanged<String>?', 'A cada digitação.'),
      PropDoc(
        'onSubmitted',
        'ValueChanged<String>?',
        'Ao confirmar no teclado.',
      ),
      PropDoc('focusNode', 'FocusNode?', 'Controle de foco.'),
    ],
    dos: const [
      'Rótulo curto e explícito; exemplo no hint.',
      'Erro só depois da primeira tentativa de envio.',
      'Teclado e autofill certos para o dado (e-mail, celular).',
    ],
    donts: const [
      'Usar hint no lugar do rótulo: ele some ao digitar.',
      'Validar dentro do widget: a regra mora na ViewModel.',
    ],
    accessibility:
        'O rótulo vira o nome do campo para leitores de tela; errorText é '
        'anunciado quando aparece.',
  ),
  ComponentDoc(
    id: 'password-field',
    name: 'PasswordField',
    group: _group,
    source: 'password_field.dart',
    summary:
        'Campo de senha com botão de mostrar/esconder e barra de força '
        'opcional (Fraca, Razoável, Forte). Guarda sozinho se o texto está '
        'visível, porque isso é estado de interface.',
    demo: (_) => const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PasswordField(),
        Gap.md(),
        PasswordField(label: 'Crie uma senha', showStrength: true),
      ],
    ),
    code: r'''
PasswordField(
  controller: _password,
  showStrength: true,           // só no cadastro
  errorText: viewModel.passwordError,
  onSubmitted: (_) => _submit(),
)

// A mesma regra da barra, para a ViewModel:
PasswordField.strengthOf('abc123')     // PasswordStrength.weak
PasswordField.strengthOf('abc12345')   // PasswordStrength.fair
PasswordField.strengthOf('Abc123!xyz') // PasswordStrength.strong
''',
    props: const [
      PropDoc('label', 'String', 'Rótulo.', defaultValue: "'Senha'"),
      PropDoc('controller', 'TextEditingController?', 'Controle do texto.'),
      PropDoc('errorText', 'String?', 'Mensagem de erro.'),
      PropDoc(
        'showStrength',
        'bool',
        'Mostra a barra de força abaixo.',
        defaultValue: 'false',
      ),
      PropDoc('textInputAction', 'TextInputAction?', 'Ação do teclado.'),
      PropDoc('onChanged', 'ValueChanged<String>?', 'A cada digitação.'),
      PropDoc('onSubmitted', 'ValueChanged<String>?', 'Ao confirmar.'),
      PropDoc(
        'autofillHints',
        'Iterable<String>?',
        'Ex.: AutofillHints.newPassword.',
      ),
      PropDoc('focusNode', 'FocusNode?', 'Controle de foco.'),
      PropDoc('enabled', 'bool', 'Aceita edição.', defaultValue: 'true'),
    ],
    dos: const [
      'showStrength no cadastro, nunca no login.',
      'AutofillHints.password no login e newPassword no cadastro.',
    ],
    donts: const ['Um AppTextField com obscureText: perde o botão de mostrar.'],
    accessibility:
        'O botão de mostrar/esconder tem tooltip ("Mostrar senha" / '
        '"Ocultar senha").',
  ),
  ComponentDoc(
    id: 'app-segmented-tabs',
    name: 'AppSegmentedTabs',
    group: _group,
    source: 'app_segmented_tabs.dart',
    summary:
        'Seletor em pílula para alternar entre duas ou mais visões da mesma '
        'tela, como "Entrar | Criar conta". Sem estado: a tela guarda o índice.',
    demo: (_) => const _TabsDemo(),
    code: r'''
AppSegmentedTabs(
  labels: const ['Entrar', 'Criar conta'],
  selectedIndex: _tab,
  onChanged: (index) => setState(() => _tab = index),
)
// Cada aba tem a Key 'segmented_tab_<index>' para testes.
''',
    props: const [
      PropDoc(
        'labels',
        'List<String>',
        'Textos das abas (mínimo 2).',
        isRequired: true,
      ),
      PropDoc('selectedIndex', 'int', 'Aba ativa.', isRequired: true),
      PropDoc(
        'onChanged',
        'ValueChanged<int>',
        'Nova aba escolhida.',
        isRequired: true,
      ),
    ],
    dos: const ['Duas ou três opções curtas e excludentes.'],
    donts: const [
      'Navegação entre telas diferentes: use o Coordinator.',
      'Mais de três abas: os rótulos ficam apertados no celular.',
    ],
  ),
  ComponentDoc(
    id: 'star-rating',
    name: 'StarRating',
    group: _group,
    source: 'star_rating.dart',
    summary:
        'Cinco estrelas para avaliar de 1 a 5. value 0 = nenhuma escolhida. '
        'Sem onChanged fica somente leitura (para mostrar uma nota).',
    demo: (_) => const _StarsPlayground(),
    code: r'''
StarRating(
  value: viewModel.stars,          // 0..5
  onChanged: viewModel.setStars,   // null = somente leitura
)

const StarRating(value: 4, size: 20) // nota no histórico
''',
    props: const [
      PropDoc('value', 'int', 'Estrelas preenchidas, 0 a 5.', isRequired: true),
      PropDoc('onChanged', 'ValueChanged<int>?', 'Estrela tocada (1 a 5).'),
      PropDoc('size', 'double', 'Tamanho de cada estrela.', defaultValue: '40'),
    ],
    dos: const [
      'Avaliação ao fim da corrida, com o botão de enviar desabilitado até a 1ª estrela.',
      'Versão pequena e somente leitura em listas.',
    ],
    donts: const ['Notas fracionadas (4,5): use texto, como faz o DriverCard.'],
    accessibility:
        'Cada estrela é anunciada como "N estrelas", marcada como selecionada '
        'quando faz parte da nota. Keys star_1 … star_5 para testes.',
  ),
];

class _TextFieldPlayground extends StatefulWidget {
  const _TextFieldPlayground();

  @override
  State<_TextFieldPlayground> createState() => _TextFieldPlaygroundState();
}

class _TextFieldPlaygroundState extends State<_TextFieldPlayground> {
  bool _error = false;
  bool _helper = false;
  bool _enabled = true;
  bool _icon = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Controls(
          children: [
            SwitchControl(
              label: 'erro',
              value: _error,
              onChanged: (v) => setState(() => _error = v),
            ),
            SwitchControl(
              label: 'ajuda',
              value: _helper,
              onChanged: (v) => setState(() => _helper = v),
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
        AppTextField(
          label: 'E-mail',
          hint: 'voce@exemplo.com',
          keyboardType: TextInputType.emailAddress,
          prefixIcon: _icon ? Icons.mail_outline : null,
          errorText: _error ? 'Informe um e-mail válido.' : null,
          helperText: _helper ? 'Usamos para enviar os recibos.' : null,
          enabled: _enabled,
        ),
      ],
    );
  }
}

class _TabsDemo extends StatefulWidget {
  const _TabsDemo();

  @override
  State<_TabsDemo> createState() => _TabsDemoState();
}

class _TabsDemoState extends State<_TabsDemo> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppSegmentedTabs(
          labels: const ['Entrar', 'Criar conta'],
          selectedIndex: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ),
        const Gap.md(),
        Text(_tab == 0 ? 'Formulário de login' : 'Formulário de cadastro'),
      ],
    );
  }
}

class _StarsPlayground extends StatefulWidget {
  const _StarsPlayground();

  @override
  State<_StarsPlayground> createState() => _StarsPlaygroundState();
}

class _StarsPlaygroundState extends State<_StarsPlayground> {
  int _stars = 0;
  bool _readOnly = false;
  double _size = 40;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Controls(
          children: [
            ChoiceControl<double>(
              values: const [20, 32, 40],
              selected: _size,
              labelOf: (v) => '${v.round()} px',
              onChanged: (v) => setState(() => _size = v),
            ),
            SwitchControl(
              label: 'somente leitura',
              value: _readOnly,
              onChanged: (v) => setState(() => _readOnly = v),
            ),
          ],
        ),
        StarRating(
          value: _stars,
          size: _size,
          onChanged: _readOnly ? null : (v) => setState(() => _stars = v),
        ),
        const Gap.sm(),
        Text(_stars == 0 ? 'Nenhuma estrela' : 'Nota: $_stars'),
      ],
    );
  }
}
