# FastMob Design System

Tokens, tema e componentes do FastMob: mobilidade urbana **100% elétrica**,
identidade **laranja** para marca e ação, **verde** para o que é ecológico.

É um pacote Flutter **independente** (`fastmob_design_system`): compila, é
analisado e testado sozinho, sem o app. O app consome o pacote por `path`, e
qualquer outro projeto pode fazer o mesmo.

| | |
| --- | --- |
| Versão | 1.0.0 |
| Flutter | ≥ 3.47 · Dart ^3.13 |
| Dependências | só o SDK Flutter |
| Componentes | 19 arquivos públicos (20 widgets) |
| Catálogo | [`example/`](example/README.md): documentação viva para desenvolvedores |

## Catálogo para desenvolvedores

O catálogo é a documentação oficial: um app Flutter (web e celular) com uma
página para cada token e componente. Cada página traz exemplo ao vivo,
playground (variações liga/desliga), tabela de propriedades, código pronto
para copiar e orientações de quando usar e quando evitar.

```sh
cd packages/design_system/example
flutter run -d chrome
```

No VS Code: **Run and Debug → "Catálogo do design system (Chrome)"**.

```text
Começar       Introdução (instalação, tema, regras, estrutura, contribuição)
Fundamentos   Cores · Tipografia · Espaçamento e raios · Movimento
Componentes   Ações · Campos · Corrida · Marca · Estrutura
Padrões       Entrada · Escolher a corrida · Avaliação
```

## Instalação

```yaml
# pubspec.yaml do app
dependencies:
  fastmob_design_system:
    path: packages/design_system
```

```dart
import 'package:fastmob_design_system/fastmob_design_system.dart';

MaterialApp(
  theme: AppTheme.light(),
  darkTheme: AppTheme.dark(),
  home: const LoginView(),
);
```

## Conteúdo

```text
lib/
  fastmob_design_system.dart   único import público
  src/tokens/                  AppColors (paletas clara/escura), AppTypography,
                               AppSpacing (grade de 4 pt), AppRadius, AppDurations
  src/theme/                   AppTheme.light()/dark(), AppSemanticColors
                               (ThemeExtension: context.semanticColors)
  src/components/              um arquivo por componente
test/                          testes dos componentes e do tema
example/                       catálogo para desenvolvedores (+ teste que abre
                               todas as páginas)
```

### Componentes

| Grupo | Componentes |
| --- | --- |
| Ações | `AppButton` (primary, secondary, text; isLoading) |
| Campos | `AppTextField`, `PasswordField` (força da senha), `AppSegmentedTabs`, `StarRating` |
| Corrida | `RideOptionCard`, `LocationTile`, `DriverCard` (bateria), `ImpactCard` (CO₂), `StatusChip`, `PriceText`, `BottomPanel` |
| Marca | `FastMobLogo`, `BrandHeader` |
| Estrutura | `AppScaffold`, `AppAvatar`, `SectionHeader`, `Gap` / `EmptyDivider`, `StateView` (loading, empty, error) |

## Regras

1. Widgets nunca leem `AppColors` direto: usam `Theme.of(context).colorScheme`
   ou `context.semanticColors`.
2. Espaços com `Gap.<token>` / `AppSpacing`; raios com `AppRadius`; durações com
   `AppDurations`. Nada de número solto.
3. Laranja (`primary`) = marca e ação; verde (`success`) = elétrico e ecológico.
4. Componentes são "burros": recebem textos prontos, centavos (`int`) e
   callbacks. Não conhecem corrida, API nem ViewModel.
5. Interface em português; código e nomes de API em inglês.

## Qualidade

```sh
cd packages/design_system
dart analyze        # sem problemas
flutter test        # testes do pacote

cd example
flutter test        # abre todas as páginas do catálogo (celular, computador,
                    # tema escuro) e confere que todo componente tem página
```

## Criar um componente

1. `lib/src/components/<nome>.dart`, usando só tokens e o tema.
2. Exportar em `lib/fastmob_design_system.dart`.
3. Teste em `test/components/<nome>_test.dart`.
4. `ComponentDoc` em `example/lib/pages/components/` (o teste do catálogo falha
   se o componente exportado não tiver página).
