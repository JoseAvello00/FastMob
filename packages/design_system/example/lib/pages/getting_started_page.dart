import 'package:fastmob_design_system/fastmob_design_system.dart';
import 'package:flutter/material.dart';

import '../catalog/doc_widgets.dart';

class GettingStartedPage extends StatelessWidget {
  const GettingStartedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DocPage(
      eyebrow: 'Começar',
      title: 'FastMob Design System',
      summary:
          'Tokens, tema e componentes da mobilidade 100% elétrica do FastMob. '
          'Um pacote Flutter independente (fastmob_design_system), com este '
          'catálogo como documentação viva: tudo o que aparece aqui é o '
          'componente real, não uma imagem.',
      children: [
        const DemoBox(child: FastMobLogo()),
        const DocHeading('1. Adicionar o pacote'),
        const DocText('No pubspec.yaml do app (dependência por caminho):'),
        const CodeBlock(language: 'yaml', r'''
dependencies:
  fastmob_design_system:
    path: packages/design_system
'''),
        const DocHeading('2. Aplicar o tema'),
        const CodeBlock(r'''
import 'package:fastmob_design_system/fastmob_design_system.dart';

MaterialApp(
  theme: AppTheme.light(),
  darkTheme: AppTheme.dark(),
  themeMode: ThemeMode.system,
  home: const LoginView(),
)
'''),
        const DocHeading('3. Usar os componentes'),
        const CodeBlock(r'''
AppScaffold(
  title: 'Confirmar corrida',
  body: Column(
    children: [
      const ImpactCard(value: '1,2 kg de CO₂ evitados'),
      const Gap.lg(),
      AppButton(label: 'Confirmar', onPressed: viewModel.submit),
    ],
  ),
)
'''),
        const DocHeading('Regras de ouro'),
        const DocBullets([
          'Nunca leia AppColors nos widgets: use Theme.of(context) ou context.semanticColors.',
          'Espaços com Gap.<token> e AppSpacing; raios com AppRadius.',
          'Laranja = marca e ação; verde (success) = elétrico e ecológico.',
          'Dinheiro em centavos (int) e CO₂ em gramas: os componentes recebem dados prontos.',
          'Componentes não conhecem o domínio do app (corrida, API): só textos, números e callbacks.',
          'Interface em português; código e nomes de API em inglês.',
        ]),
        const DocHeading('Estrutura do pacote'),
        const CodeBlock(language: 'text', r'''
packages/design_system/
  lib/
    fastmob_design_system.dart   # único import público
    src/tokens/                  # AppColors, AppTypography, AppSpacing, AppRadius, AppDurations
    src/theme/                   # AppTheme, AppSemanticColors
    src/components/              # um arquivo por componente
  test/                          # um teste por componente + tema
  example/                       # este catálogo
'''),
        const DocHeading('Rodar o catálogo e os testes'),
        const CodeBlock(language: 'shell', r'''
cd packages/design_system
flutter test                    # testes do pacote

cd example
flutter run -d chrome           # catálogo no navegador
flutter test                    # garante que todas as páginas abrem
'''),
        const DocHeading('Criar um componente novo'),
        const DocBullets([
          'Crie lib/src/components/<nome>.dart e exporte em fastmob_design_system.dart.',
          'Escreva o teste em test/components/<nome>_test.dart.',
          'Adicione um ComponentDoc em example/lib/pages/components/: o teste do catálogo falha se faltar.',
          'Use só tokens e o tema; nada de cor ou tamanho solto.',
        ]),
        const Gap.xl(),
        Text(
          'Versão 1.0.0',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: context.semanticColors.muted),
        ),
      ],
    );
  }
}
