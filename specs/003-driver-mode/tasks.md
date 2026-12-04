# Tasks: Modo motorista

**Input**: `specs/003-driver-mode/` (spec.md, plan.md, data-model.md)

**Tests**: obrigatórios (constituição, princípio III).

## Phase 1: Foundational

- [X] T001 `UserRole` e `UserSession.role` (data-model.md `UserSession.role`) em lib/shared/session/user_session.dart
- [X] T002 Papel em `LoginSuccess`/`SignUpSuccess`, conta demo do motorista no `DefaultServerLogin`, `role` no real e no `SignUpRequest` em lib/scenes/login/ e lib/scenes/sign_up/
- [X] T003 `RoleHome.make` e coordinators de login/cadastro usando-o em lib/scenes/role_home.dart
- [X] T004 Domínio do motorista: `EvModel`, `Vehicle` (data-model.md `Vehicle.plate`, `Vehicle.year`, `Vehicle.color`), `ChargingStation`, `DriverProfile`, `RideOffer`, `RechargeReceipt` em lib/shared/driver/
- [X] T005 Regras puras (data-model.md Níveis, Pontos, Missões, Conquistas) em lib/shared/driver/gamification.dart
- [X] T006 `DriverService` + `DefaultDriverService` e `AppServices.driverService` em lib/shared/driver/driver_service.dart
- [X] T007 `CityMap` com marcadores extras em lib/shared/map/city_map.dart
- [X] T008 [P] `LevelProgressCard` e `ChargingStationTile` + testes + `ComponentDoc` no submódulo packages/design_system/

## Phase 2: US1 - Dois tipos de conta (P1)

- [X] T009 [US1] Escolha Passageiro | Motorista no cadastro (VM + View) em lib/scenes/sign_up/
- [X] T010 [P] [US1] Testes: login do motorista abre a área do motorista; cadastro com papel em test/scenes/

## Phase 3: US2 - Cadastrar o carro (P1)

- [X] T011 [US2] Cena `vehicle_form` (view, view_model, factory, coordinator) em lib/scenes/vehicle_form/
- [X] T012 [P] [US2] Testes da validação e da cena em test/scenes/vehicle_form/ e test/shared/driver/

## Phase 4: US3 - Dirigir e receber corridas (P2)

- [X] T013 [US3] Cena `driver_home`: abas, aba Dirigir (mapa, online, bateria, ganhos, ofertas) em lib/scenes/driver_home/
- [X] T014 [P] [US3] Testes de serviço (online, ofertas, aceitar) e da aba em test/

## Phase 5: US4 - Eletropostos com desconto (P2)

- [X] T015 [US4] Aba Eletropostos (mapa + lista por distância) em lib/scenes/driver_home/
- [X] T016 [US4] Cena `charging_station` (check-in, kWh, preço com desconto, recibo) em lib/scenes/charging_station/
- [X] T017 [P] [US4] Testes de recarga e da cena em test/

## Phase 6: US5 - Gamificação (P3)

- [X] T018 [US5] Aba Conquistas (nível, missões, selos, tabela de pontos) em lib/scenes/driver_home/
- [X] T019 [P] [US5] Testes das regras de gamificação em test/shared/driver/

## Phase 7: Polish

- [X] T020 [P] docs/api/driver.md e papel em docs/api/auth.md
- [X] T021 [P] Telas novas em docs/design/tema.md; README; HANDOFF; roadmap
- [X] T022 `dart analyze` + `flutter test` no app, no DS e no catálogo; commits sem coautor
