# Implementation Plan: Modo motorista

**Branch**: `003-driver-mode` | **Date**: 2026-12-04 | **Spec**: [spec.md](spec.md)

## Summary

`UserSession` ganha `role` (passageiro/motorista); login e cadastro trazem o
papel e um roteador único (`RoleHome`) abre a Home do passageiro ou a nova
**área do motorista** (`driver_home`, com `NavigationBar`: Dirigir,
Eletropostos, Conquistas, Veículo). Duas cenas novas são empilhadas a partir
dela: `vehicle_form` (cadastrar/editar carro) e `charging_station` (check-in e
recarga com desconto). Um `DriverService` (Strategy, mock em memória) guarda o
perfil, gera ofertas, conclui corridas, aplica recargas e paga missões. As
regras de níveis, pontos, missões e conquistas ficam em funções puras
(`gamification.dart`). O `CityMap` aceita marcadores extras para os
eletropostos. No design system entram `LevelProgressCard` e
`ChargingStationTile`.

## Technical Context

**Language/Version**: Dart `^3.13` / Flutter estável

**Primary Dependencies**: as atuais (`flutter_map`, `latlong2`, `http`, design system); nenhuma nova

**Storage**: N/A (perfil em memória no `DefaultDriverService`)

**Testing**: `flutter_test` (regras, serviço, ViewModels, Views)

**Target Platform**: Android, iOS, web

**Project Type**: mobile-app + pacote de design system (submódulo)

**Constraints**: offline; sem `pumpAndSettle` em telas com timer/animação

**Scale/Scope**: 3 cenas novas, 1 serviço, 2 componentes de DS, ~30 arquivos

## Constitution Check

| Princípio | Como atende | Status |
| --- | --- | --- |
| I. MVVM + Factory + Coordinator | `driver_home`, `vehicle_form`, `charging_station` com view, view_model, factory, coordinator; roteamento por papel em coordinators | ✅ |
| II. Strategy + AppServices | `DriverService` (interface + `DefaultDriverService`) em `AppServices`; resultados `sealed` | ✅ |
| III. Testes | regras puras, serviço, VMs e Views; login/cadastro com papel | ✅ |
| IV. Design system | `LevelProgressCard` e `ChargingStationTile` no DS com teste e página no catálogo | ✅ |
| V. Sustentabilidade | CO₂ evitado por corrida; recarga e eletropostos como mecânica central | ✅ |
| VI. Simplicidade | regras de jogo em funções puras; sem dependência nova | ✅ |
| Docs | `docs/api/driver.md`, `auth.md` (role), `tema.md` (telas), README, HANDOFF | ✅ |

## Decisões

- **R1 — Uma área com abas** (`NavigationBar` + `IndexedStack`) em vez de
  quatro cenas: as abas compartilham o perfil; cadastro do carro e eletroposto
  são cenas próprias por terem fluxo e validação próprios.
- **R2 — Volta das cenas empilhadas**: o coordinator devolve `Future<void>` e a
  ViewModel recarrega o perfil quando a cena fecha.
- **R3 — Ofertas por polling** (como a busca de motorista): timer de 4 s
  enquanto online; o mock entrega uma oferta a cada 2 consultas.
- **R4 — Check-in simulado**: "Cheguei ao eletroposto" move a posição do
  motorista para o posto; sem GPS nesta feature.
- **R5 — Papel padrão passageiro** em `UserSession`, `LoginSuccess` e
  `SignUpSuccess`, para não quebrar o que já existe.

## Project Structure

```text
lib/
  shared/
    session/user_session.dart        # + UserRole
    driver/                          # NOVO
      ev_models.dart                 # EvModel + catálogo
      vehicle.dart                   # Vehicle + validação de placa/ano/cor
      charging_station.dart          # ChargingStation + ChargingStations.all
      driver_profile.dart            # DriverProfile, RideOffer, RechargeReceipt
      gamification.dart              # níveis, pontos, missões, conquistas, preço
      driver_result.dart             # sealed results
      driver_service.dart            # DriverService + DefaultDriverService
    map/city_map.dart                # + markers extras
  scenes/
    role_home.dart                   # NOVO: abre a área certa pelo papel
    login/, sign_up/                 # papel no resultado e no cadastro
    driver_home/                     # NOVO (abas)
    vehicle_form/                    # NOVO
    charging_station/                # NOVO
packages/design_system/              # LevelProgressCard, ChargingStationTile
docs/api/driver.md                   # NOVO
```

## Complexity Tracking

Sem violações.
