# Implementation Plan: Design system separado e catálogo para desenvolvedores

**Branch**: `002-design-system-catalog` | **Date**: 2026-11-27 | **Spec**: [spec.md](spec.md)

## Summary

Limpar o pacote `packages/design_system` (remover o código morto da
"carteira", que não compila) para que ele seja independente, e trocar a galeria
simples de `example/` por um **catálogo para desenvolvedores**: app Flutter
(web e celular) com menu responsivo e busca, páginas de Começar, Fundamentos
(tokens), uma página por componente (exemplo ao vivo, playground, propriedades,
código copiável, quando usar/não usar) e Padrões de composição. As páginas de
componente vêm de um registro único, e um teste abre todas.

## Technical Context

**Language/Version**: Dart `^3.13` / Flutter estável

**Primary Dependencies**: só o SDK Flutter e o próprio `fastmob_design_system` (sem pacotes novos)

**Storage**: N/A

**Testing**: `flutter_test` no pacote e no catálogo (`example/test/`)

**Target Platform**: Web (Chrome) como alvo principal do catálogo; Android/iOS também

**Project Type**: pacote Flutter + app de documentação

**Performance Goals**: navegação instantânea entre páginas (tudo local)

**Constraints**: funcionar em 360 px de largura; tema claro/escuro

**Scale/Scope**: 21 componentes públicos, 5 páginas de fundamentos, 3 padrões

## Constitution Check

| Princípio | Como atende | Status |
| --- | --- | --- |
| I. MVVM/Factory/Coordinator | Não se aplica: o catálogo é documentação do DS, não cena do app. O estado dele é só tema e página atual (`ValueNotifier`). | ✅ (N/A justificado) |
| II. Strategy/AppServices | Não se aplica (sem dados) | ✅ |
| III. Testes | Teste que abre todas as páginas; teste de cobertura (todo export de componente tem página); testes do DS continuam | ✅ |
| IV. Design system fonte única | O catálogo usa os próprios componentes do DS; a página de cores lê `AppColors` direto porque documenta a paleta | ✅ |
| VI. Simplicidade / código vivo | Remove `carteira_design_system.dart`, 4 componentes, 4 testes, `lists_page.dart` e `lib/scenes/home/ride_option.dart` | ✅ |
| Docs | README do pacote reescrito; README do catálogo; README e HANDOFF do app | ✅ |

## Decisões (research)

- **R1 — Onde fica o catálogo**: em `packages/design_system/example/`, no lugar
  da galeria (convenção de pacotes Dart; o VS Code já tem launch para ele).
  Alternativa rejeitada: Widgetbook/Storybook (dependência nova e configuração
  extra para um projeto acadêmico).
- **R2 — Páginas por dados**: `ComponentDoc` (nome, grupo, resumo, props,
  código, dicas, construtor do exemplo) num registro único; uma única
  `ComponentPage` renderiza todos. Garante formato igual e permite o teste de
  cobertura.
- **R3 — Layout**: largura ≥ 900 px → menu fixo à esquerda; menor → `Drawer`.
- **R4 — Copiar código**: `Clipboard.setData` + `SnackBar` "Código copiado".

## Project Structure

```text
packages/design_system/
  lib/                         # sem carteira_*, balance_card, category_bar, money_text, transaction_tile
  test/                        # sem os 4 testes mortos
  README.md                    # documentação do pacote
  example/                     # CATÁLOGO
    lib/
      main.dart                # CatalogApp + tema
      catalog/
        shell.dart             # layout responsivo, menu, busca
        doc_widgets.dart       # DocPage, DemoBox, CodeBlock, PropsTable, Guidelines
        component_doc.dart     # modelo ComponentDoc / PropDoc
        registry.dart          # todas as entradas do menu
      pages/
        getting_started_page.dart
        foundations/           # colors, typography, spacing (espaço + raios), motion
        components/            # docs agrupadas: actions, inputs, ride, brand, structure
        patterns_page.dart
    test/catalog_test.dart
    web/                       # gerado por flutter create --platforms=web
```

## Complexity Tracking

Sem violações.
