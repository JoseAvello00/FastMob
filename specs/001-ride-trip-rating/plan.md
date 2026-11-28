# Implementation Plan: Em viagem e Avaliação

**Branch**: `001-ride-trip-rating` | **Date**: 2026-11-27 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/001-ride-trip-rating/spec.md`

## Summary

Completar o ciclo da corrida. A cena de acompanhamento (`searching_driver`)
continua consultando o status depois que o motorista é encontrado e mostra três
etapas: procurando, motorista a caminho (pode cancelar) e em viagem (não pode
cancelar nem voltar). Quando a corrida é concluída, abre a nova cena
`rate_ride` (resumo + 1–5 estrelas + comentário opcional, ou "Pular"), que
volta à Home com uma mensagem do CO₂ evitado. O `DefaultRideService` passa a
simular as etapas `driver_arriving → in_progress → completed` e ganha
`rateRide`, seguindo `POST /rides/{id}/rating` de `docs/api/rides.md`.

## Technical Context

**Language/Version**: Dart `^3.13` / Flutter estável (3.47.9 no computador do usuário)

**Primary Dependencies**: Flutter SDK, `flutter_map` 8.3 + `latlong2` (já no
projeto), `fastmob_design_system` (pacote local). Nenhuma dependência nova.

**Storage**: N/A (corridas e avaliações em memória no `DefaultRideService`)

**Testing**: `flutter_test` (unitários de ViewModel/serviço e testes de widget)

**Target Platform**: Android e Web (Chrome) como alvos de demonstração; Windows funciona

**Project Type**: mobile-app (Flutter) + pacote local de design system

**Performance Goals**: fluxo completo simulado em < 1 min (SC-001); UI a 60 fps

**Constraints**: roda offline (`AppServices.mock()`); sem `pumpAndSettle` em telas com mapa pulsante

**Scale/Scope**: 1 cena nova, 1 cena estendida, 1 componente novo no DS, ~10 arquivos

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Princípio | Como o plano atende | Status |
| --- | --- | --- |
| I. MVVM + Factory + Coordinator | `rate_ride/` com view, view_model, factory, coordinator; navegação para a avaliação e para a Home só pelos coordinators | ✅ |
| II. Strategy + AppServices | `rateRide` entra na interface `RideService`; resultado `sealed RatingResult`; mock simula todas as etapas | ✅ |
| III. Testes | Testes do serviço (etapas + avaliação), das ViewModels e das Views; `ScriptedRideService` ganha `rateRide` | ✅ |
| IV. Design system | Novo `StarRating` no DS, com teste e entrada na galeria; telas usam `Theme`/`semanticColors` | ✅ |
| V. Sustentabilidade | "Em viagem", avaliação e Home mostram o CO₂ evitado | ✅ |
| VI. Simplicidade | Reaproveita a cena de acompanhamento em vez de criar uma cena "em viagem"; comentário limitado por `LengthLimitingTextInputFormatter` sem mudar a API do `AppTextField` | ✅ |
| Docs | `docs/design/tema.md` (telas), `README.md` (fluxo), `HANDOFF.md`; contrato de avaliação já existe em `docs/api/rides.md` | ✅ |

Re-check pós-design: sem violações. Complexity Tracking vazio.

## Project Structure

### Documentation (this feature)

```text
specs/001-ride-trip-rating/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   ├── ride_service.md     # interface Dart + mapeamento para a API
│   └── ui.md               # telas, Keys e navegação
├── checklists/requirements.md
└── tasks.md                # /speckit-tasks
```

### Source Code (repository root)

```text
lib/
  shared/rides/
    ride_rating.dart          # NOVO: RideRating + RatingResult (sealed)
    ride_service.dart         # rateRide + simulação das etapas
  scenes/
    searching_driver/         # etapas a caminho / em viagem; abre a avaliação
      searching_driver_view.dart
      searching_driver_view_model.dart
      searching_driver_coordinator.dart   # + showRating
    rate_ride/                # NOVO
      rate_ride_view.dart
      rate_ride_view_model.dart
      rate_ride_factory.dart
      rate_ride_coordinator.dart
    home/
      home_factory.dart       # + notice opcional
      home_view.dart          # mostra o SnackBar do notice
      home_view_model.dart    # + takeNotice()
packages/design_system/
  lib/src/components/star_rating.dart     # NOVO
  test/components/star_rating_test.dart   # NOVO
  example/lib/pages/mobility_page.dart    # + seção StarRating
test/
  fakes.dart                              # ScriptedRideService.rateRide
  shared/ride_service_test.dart           # etapas + avaliação
  scenes/searching_driver/searching_driver_test.dart
  scenes/rate_ride/rate_ride_test.dart    # NOVO
  scenes/home/home_view_test.dart         # notice
```

**Structure Decision**: segue a estrutura existente de cenas em `lib/scenes/` e
domínio em `lib/shared/`. O nome da cena `searching_driver` é mantido (ver
research.md, R1).

## Complexity Tracking

Sem violações da constituição.
