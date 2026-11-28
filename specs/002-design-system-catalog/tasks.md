# Tasks: Design system separado e catálogo para desenvolvedores

**Input**: `specs/002-design-system-catalog/` (spec.md, plan.md)

**Tests**: obrigatórios (constituição, princípio III).

## Phase 1: Setup

- [X] T001 Gerar a pasta web do catálogo com `flutter create --platforms=web .` em packages/design_system/example/

## Phase 2: Foundational

- [X] T002 Remover código morto: packages/design_system/lib/carteira_design_system.dart, lib/src/components/{balance_card,category_bar,money_text,transaction_tile}.dart, os 4 testes correspondentes, example/lib/pages/lists_page.dart e lib/scenes/home/ride_option.dart
- [X] T003 Corrigir textos herdados da "carteira" (ex.: comentário de tipografia "finance app") em packages/design_system/lib/src/tokens/app_typography.dart

**Checkpoint**: `dart analyze` e `flutter test` limpos no pacote (US1).

## Phase 3: User Story 1 - Design system independente (P1)

- [X] T004 [US1] Rodar `dart analyze` e `flutter test` em packages/design_system/ e corrigir o que aparecer

## Phase 4: User Story 2 - Catálogo navegável (P1) 🎯 MVP

- [X] T005 [P] [US2] Criar modelo `ComponentDoc`/`PropDoc` em packages/design_system/example/lib/catalog/component_doc.dart
- [X] T006 [P] [US2] Criar `DocPage`, `DemoBox`, `CodeBlock` (copiar), `PropsTable`, `Guidelines` em packages/design_system/example/lib/catalog/doc_widgets.dart
- [X] T007 [US2] Criar `ComponentPage` genérica em packages/design_system/example/lib/catalog/component_page.dart
- [X] T008 [P] [US2] Página Começar em packages/design_system/example/lib/pages/getting_started_page.dart
- [X] T009 [P] [US2] Fundamentos: cores, tipografia, espaçamento e raios, movimento em packages/design_system/example/lib/pages/foundations/
- [X] T010 [P] [US2] Docs dos componentes por grupo em packages/design_system/example/lib/pages/components/
- [X] T011 [US2] Registro do menu em packages/design_system/example/lib/catalog/registry.dart
- [X] T012 [US2] Shell responsivo com busca e troca de tema em packages/design_system/example/lib/catalog/shell.dart e packages/design_system/example/lib/main.dart
- [X] T013 [US2] Remover as páginas antigas da galeria em packages/design_system/example/lib/pages/
- [X] T014 [US2] Teste que abre todas as páginas (largura de celular e de computador) e teste de cobertura dos exports em packages/design_system/example/test/catalog_test.dart

## Phase 5: User Story 3 - Experimentar variações (P2)

- [X] T015 [US3] Playgrounds (variante, carregando, desabilitado, ícone, tom, seleção) nas docs de AppButton, StatusChip, StarRating, AppTextField e RideOptionCard em packages/design_system/example/lib/pages/components/

## Phase 6: User Story 4 - Padrões (P3)

- [X] T016 [US4] Composições Entrada, Escolher corrida e Avaliação em packages/design_system/example/lib/pages/patterns_page.dart

## Phase 7: Polish

- [X] T017 [P] Reescrever packages/design_system/README.md (instalação, tema, regras, componentes, catálogo)
- [X] T018 [P] README do catálogo em packages/design_system/example/README.md
- [X] T019 [P] Atualizar README.md, HANDOFF.md e .vscode/launch.json (mover `_vscode/` para `.vscode/`)
- [X] T020 Rodar `flutter test` no app, no pacote e no catálogo; `dart analyze` nos três

## Dependencies

- T002 antes de tudo; T005–T007 antes de T010/T011; T011 antes de T012/T014.
- US3 e US4 dependem do shell (T012).
