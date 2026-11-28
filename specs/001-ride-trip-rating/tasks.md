# Tasks: Em viagem e Avaliação

**Input**: Design documents from `specs/001-ride-trip-rating/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/

**Tests**: obrigatórios pela constituição (princípio III).

**Organization**: tarefas agrupadas por história de usuário.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: pode rodar em paralelo (arquivos diferentes, sem dependência pendente)
- **[Story]**: história de spec.md (US1, US2, US3)

## Phase 1: Setup

Nenhuma tarefa: projeto, dependências e estrutura já existem.

---

## Phase 2: Foundational (bloqueia todas as histórias)

- [X] T001 Criar `RideRating` (citando data-model.md `RideRating.stars`, `RideRating.comment`) e `sealed RatingResult` (`RatingSent`, `RatingFailure`) em lib/shared/rides/ride_rating.dart
- [X] T002 Adicionar `rateRide(String id, RideRating rating)` à interface `RideService` em lib/shared/rides/ride_service.dart (contracts/ride_service.md)
- [X] T003 Adicionar `rateRide` e `rateAnswer`/`lastRating` ao `ScriptedRideService` em test/fakes.dart

**Checkpoint**: interface e fakes compilam.

---

## Phase 3: User Story 1 - Acompanhar a viagem até o destino (P1) 🎯 MVP

**Goal**: a corrida avança sozinha de "a caminho" para "em viagem" e "concluída".

**Independent Test**: pedir uma corrida no modo offline e ver as três etapas sem tocar em nada.

### Tests for User Story 1

- [X] T004 [P] [US1] Testar a simulação de etapas e ETA decrescente (data-model.md `Ride.status`, `Ride.etaSeconds`) em test/shared/ride_service_test.dart
- [X] T005 [P] [US1] Testar polling até estado terminal, `canCancel`, painel `in_trip_panel` sem botão cancelar e `showRating` ao concluir em test/scenes/searching_driver/searching_driver_test.dart

### Implementation for User Story 1

- [X] T006 [US1] Simular `driverArriving → inProgress → completed` com `arriveAfterPolls`/`tripPolls` e duração da rota no `DefaultRideService` em lib/shared/rides/ride_service.dart (research.md R3)
- [X] T007 [US1] Estender `SearchingDriverViewModel` com `isInProgress`, `isCompleted`, `canCancel`, polling até estado terminal e `openRating(context)` (data-model.md `SearchingDriverViewModel`) em lib/scenes/searching_driver/searching_driver_view_model.dart
- [X] T008 [US1] Adicionar `showRating(context, ride)` ao `SearchingDriverCoordinator` em lib/scenes/searching_driver/searching_driver_coordinator.dart
- [X] T009 [US1] Adicionar painel "Em viagem" (`in_trip_panel`), esconder cancelar quando `!canCancel` e ouvir a conclusão para chamar `openRating` em lib/scenes/searching_driver/searching_driver_view.dart

**Checkpoint**: US1 funciona; ao concluir, abre a avaliação (T008 depende da cena de US2 para compilar → T008 usa `RateRideFactory`, criado em T012).

---

## Phase 4: User Story 2 - Avaliar o motorista (P2)

**Goal**: resumo + 1–5 estrelas + comentário opcional, enviar ou pular, voltar à Home.

**Independent Test**: com uma corrida concluída, avaliar com 4 estrelas e depois pular; ambos voltam à Home.

### Tests for User Story 2

- [X] T010 [P] [US2] Testar o componente `StarRating` (toque, somente leitura, semântica) em packages/design_system/test/components/star_rating_test.dart
- [X] T011 [P] [US2] Testar `rateRide` do `DefaultRideService` (não concluída, já avaliada, sucesso) em test/shared/ride_service_test.dart
- [X] T012 [P] [US2] Testar `RateRideViewModel` e `RateRideView` (botão desabilitado, envio, erro preserva dados, envio duplicado, pular) em test/scenes/rate_ride/rate_ride_test.dart

### Implementation for User Story 2

- [X] T013 [P] [US2] Criar `StarRating` e exportar em packages/design_system/lib/src/components/star_rating.dart e packages/design_system/lib/fastmob_design_system.dart (contracts/ui.md)
- [X] T014 [P] [US2] Adicionar seção `StarRating` à galeria em packages/design_system/example/lib/pages/mobility_page.dart
- [X] T015 [US2] Implementar `rateRide` no `DefaultRideService` em lib/shared/rides/ride_service.dart (contracts/ride_service.md)
- [X] T016 [US2] Criar `RateRideViewModel` (data-model.md `RateRideViewModel`; comentário conforme `RideRating.comment`) em lib/scenes/rate_ride/rate_ride_view_model.dart
- [X] T017 [US2] Criar `RateRideCoordinator` + `DefaultRateRideCoordinator.backToHome` em lib/scenes/rate_ride/rate_ride_coordinator.dart
- [X] T018 [US2] Criar `RateRideView` (resumo, `ImpactCard`, `StarRating`, comentário N/280, enviar, pular, `PopScope`) em lib/scenes/rate_ride/rate_ride_view.dart
- [X] T019 [US2] Criar `RateRideFactory.make(ride, session, services)` em lib/scenes/rate_ride/rate_ride_factory.dart

**Checkpoint**: fluxo completo até a Home.

---

## Phase 5: User Story 3 - Ver o impacto na volta à Home (P3)

**Goal**: SnackBar com o CO₂ evitado só ao voltar de uma corrida concluída.

**Independent Test**: concluir uma corrida e ver a mensagem; cancelar e não ver.

### Tests for User Story 3

- [X] T020 [P] [US3] Testar que a Home mostra o `notice` uma única vez e não mostra sem ele em test/scenes/home/home_view_test.dart

### Implementation for User Story 3

- [X] T021 [US3] Adicionar `notice` + `takeNotice()` (data-model.md `HomeViewModel.notice`) em lib/scenes/home/home_view_model.dart
- [X] T022 [US3] Repassar `notice` em lib/scenes/home/home_factory.dart e mostrar o SnackBar no primeiro frame em lib/scenes/home/home_view.dart
- [X] T023 [US3] Montar o texto "Corrida concluída · X de CO₂ evitados" no `DefaultRateRideCoordinator` em lib/scenes/rate_ride/rate_ride_coordinator.dart

---

## Phase 6: Polish & Cross-Cutting

- [X] T024 [P] Atualizar fluxo e estrutura em README.md
- [X] T025 [P] Atualizar a lista de telas (Em viagem, Avaliação) em docs/design/tema.md
- [X] T026 [P] Atualizar estado e próximos passos em HANDOFF.md
- [X] T027 Rodar `flutter test` (app e design system) e `dart analyze`; corrigir falhas (quickstart.md)

---

## Dependencies & Execution Order

- Phase 2 → bloqueia todas as histórias.
- US1 (T006–T009) navega para a cena de US2: `T008` depende de `T019`. Na
  prática: T006, T007, T009 → T013–T019 → T008.
- US3 depende de US2 (o coordinator da avaliação é quem envia o `notice`).
- Polish depois de todas as histórias.

## Parallel Example

```text
T004, T005, T010, T011, T012, T020   # testes em arquivos diferentes
T013, T014                           # design system
T024, T025, T026                     # docs
```

## Implementation Strategy

1. Phase 2 → US1 → validar o acompanhamento até "concluída" (MVP).
2. US2 → fluxo completo com avaliação.
3. US3 → mensagem de CO₂ na Home.
4. Polish → docs e portões de qualidade da constituição.
