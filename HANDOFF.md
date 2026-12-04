# FastMob: documento de passagem de contexto

Leia este arquivo primeiro. Ele resume o pedido, as decisões, o que está pronto
e o que falta, para outra conversa continuar sem perder nada. Idioma com o
usuário: **português (pt-BR)**, respostas curtas, até 3 perguntas por vez.

## 1. Pedido (trabalho de faculdade, Mobile II)

App Flutter estilo **99/Uber**, nome **FastMob**, identidade **laranja**.
Requisitos da disciplina:

1. Remover a cena padrão; criar a **LoginScene** na pasta de cenas
   (`lib/scenes/login`).
2. LoginScene em **MVVM**, injetando `ServerLogin` e `Coordinator` a partir da
   **`LoginFactory`**.
3. View com `AppTextField` (e-mail), `PasswordField` (senha) e botão
   **primary**.
4. Definir o **tema** (inovador) e prototipar as telas.
5. **Componentes + sample app (galeria)** do design system.
6. **Documentação da API** (requests e responses).
7. Seguir os padrões de projeto do semestre. Referência do professor:
   `https://github.com/malfattito/mobileii/tree/Versao_2` (**não foi possível
   abrir**: bloqueado para acesso automatizado; pedir o ZIP ao usuário se for
   preciso comparar).

## 2. Decisões do usuário

| Pergunta | Resposta |
| --- | --- |
| Diferencial | **Sustentável**: frota 100% elétrica, CO₂ evitado visível |
| Mapa | **Gratuito, focado em Palmas (TO)** → `flutter_map` + OpenStreetMap |
| Próximas telas | Confirmar corrida + Procurando motorista (feitas) |
| Entrada | **Abas “Entrar” e “Criar conta”** no estilo 99 (feitas) |

## 3. Ambiente

- Flutter, Dart `^3.13.1`. Usa parâmetros nomeados privados
  (`required this._service`) e elementos null-aware (`[a, ?b]`).
- **Compilado e testado no computador do usuário** (Flutter 3.47.9, Dart
  3.13.7): `flutter test` do app passa (127 testes); design system (55) e
  catálogo (62) também.
- **Spec Kit** instalado (`specify-cli`, integração Claude, scripts PowerShell):
  constituição em `.specify/memory/constitution.md`, skills `/speckit-*` em
  `.claude/skills/`, features em `specs/NNN-nome/`. Toda feature nova passa por
  specify → plan → tasks → implement.
- `flutter analyze` **trava** neste caminho (bug do servidor LSP com o “Á” de
  “Área de Trabalho”). Use **`dart analyze`**, que funciona.
- Código morto do app antigo **removido** (feature 002): o design system é
  independente, `dart analyze` limpo e testes verdes sozinho.
- Em testes, a fonte padrão desenha cada letra com 1 em de largura: o catálogo
  testa em 360 px e pega estouros que no aparelho seriam raros. Foi assim que
  apareceram os estouros do `AppButton` (rótulo longo) e do `FastMobLogo`, já
  corrigidos.
- Testes: `setSurfaceSize` não muda o `MediaQuery`; use `useScreenSize`
  (`test/fakes.dart`). O `Future.delayed(Duration.zero)` dos mocks só dispara
  com `pump(duração > 0)`.
- **Projeto oficial no computador do usuário:**
  `C:\Users\jose0\OneDrive\Área de Trabalho\Mobile Projeto` (git, VS Code,
  pastas de plataforma). Atualizações vão direto para lá. `flutter_map`
  resolvido: 8.3.2; `latlong2` 0.9.1.
- **Repositórios:** app em `JoseAvello00/FastMob` (antes `Mobile-2`); design system em
  `JoseAvello00/fastmob-design-system`, embutido no app como **submódulo git**
  em `packages/design_system` (o `pubspec.yaml` usa `path`). Mudança no DS =
  commit + push dentro da pasta do submódulo, depois `git add
  packages/design_system` + commit na raiz. Clonar com `--recurse-submodules`.
- **Plataformas:** Android, iOS e web (demonstração). As pastas de desktop
  (`linux/`, `macos/`, `windows/`) foram removidas; se precisar, recrie com
  `flutter create --platforms=windows .`. Identificador do app:
  `dev.fastmob.app` (Android e iOS); catálogo do DS: `dev.fastmob.design_system_catalog`.
- **Commits sem coautor do Claude** (pedido do usuário): nada de
  `Co-Authored-By: Claude` nem "Generated with Claude Code".
- **Android no emulador:** o build Android falha com o “Á” do caminho. Use a
  junção `C:\dev\FastMob` (aponta para a mesma pasta) para `flutter run` no
  emulador `Flutter_Android_36`. Web e testes funcionam no caminho original.

## 4. Estado atual (Sprint 2 + projeto final: modo motorista)

### Modo motorista (feature 003, `specs/003-driver-mode`)

- **Duas contas:** `UserSession.role` (`UserRole.passenger` | `driver`), vindo
  de `LoginSuccess`/`SignUpSuccess` (API: `user.role`). Cadastro tem
  "Quero viajar | Quero dirigir". Demo: `ana@fastmob.dev` (passageira) e
  `carlos@fastmob.dev` (motorista), senha `123456`. `RoleHome` (em
  `lib/scenes/role_home.dart`) é o único lugar que decide a área; os
  coordinators de login e cadastro usam `RoleHome.open`.
- **`lib/shared/driver/`:** `EvModels` (7 modelos elétricos com bateria e
  autonomia), `Vehicle` (placa Mercosul/antiga, ano 2015..atual+1),
  `ChargingStations.all` (6 eletropostos **fictícios** de Palmas),
  `DriverProfile`/`RideOffer`/`RechargeQuote`/`RechargeReceipt`,
  `gamification.dart` (regras puras: níveis Bronze 0/5%, Prata 500/10%,
  Ouro 1500/15%, Diamante 3000/20%; desconto = nível + parceiro, máx. 40%;
  pontos; 3 missões com bônus pago uma vez; 4 selos), `DriverService` +
  `DefaultDriverService` (em memória: ofertas a cada 2 consultas, motorista
  fica com 80%, corrida gasta 2–6% de bateria, offline abaixo de 15%,
  recarga exige check-in e limita ao espaço livre), `BatteryBar`.
- **Cenas:** `driver_home` (abas Dirigir, Eletropostos, Conquistas, Veículo;
  polling de ofertas a cada 4 s; avisos de corrida/subida de nível em
  `SnackBar`), `vehicle_form`, `charging_station`. Coordinators devolvem
  `Future` e a área recarrega o perfil quando a cena empilhada fecha.
- **`CityMap`:** `pins` (`CityMapPin`) + `fitPins`; restrição de câmera agora
  `containCenter` (com `contain`, enquadrar todos os postos numa tela larga
  disparava asserção do `flutter_map`).
- **DS:** `LevelProgressCard` e `ChargingStationTile` (grupo "Motorista" no
  catálogo).
- **API:** `docs/api/driver.md` (contrato completo) e `role` em `auth.md`.

### Arquitetura

- `AppServices` (`lib/shared/app_services.dart`): criado uma vez no `main`
  (`AppServices.mock()` ou `.realAuth()`) e passado a todas as factories.
- Cada cena: View (Stateful, descarta a VM no `dispose`), ViewModel
  (`ChangeNotifier with SafeNotifier`), Factory, Coordinator (interface +
  `Default…`), serviço por interface (Strategy), resultado `sealed`.
- `UserSession(token, name)` vai do login/cadastro até as outras cenas.

### Cenas (`lib/scenes/`)

| Cena | O que faz |
| --- | --- |
| `auth` | `AuthView`: `BrandHeader` + `AppSegmentedTabs` + `IndexedStack` com Login e Cadastro (mantém o texto ao trocar de aba). `AuthFactory.make(services, initialTab:)` |
| `login` | Formulário (sem scaffold próprio). `LoginFactory.make(services)` injeta `ServerLogin` + `DefaultLoginCoordinator`. Demo: `ana@fastmob.dev` / `123456` |
| `sign_up` | Nome, e-mail, celular (máscara `(63) 99999-9999`), senha com força, aceite de termos. Validação na VM após o 1º envio. `ServerSignUp` (mock: `ana@fastmob.dev` já existe → erro no campo e-mail; real: `POST /auth/register`) |
| `home` | Mapa de Palmas, saudação, selo “Frota 100% elétrica”, busca de lugares, cartões Eco / Eco Conforto / Moto Elétrica, “Você evita X de CO₂”, “Continuar com …”. Menu do avatar com “Sair” |
| `confirm_ride` | Mapa com rota, origem/destino, categoria + preço, `ImpactCard`, pagamento (`SegmentedButton`: Pix/Cartão/Dinheiro), “Confirmar …” |
| `searching_driver` | Acompanhamento inteiro da corrida. Mapa com origem pulsante, polling a cada 2 s até `completed`/`cancelled`. Painéis: procurando → a caminho (`DriverCard` + `ImpactCard`, pode cancelar) → **Em viagem** (`in_trip_panel`, tempo até o destino, sem cancelar). `PopScope(canPop: false)`. Ao concluir, `openRating` abre a avaliação (uma vez) |
| `rate_ride` | Resumo (motorista, valor, pagamento, CO₂), `StarRating` 1–5, comentário opcional até 280 (contador). “Enviar avaliação” desabilitado sem estrela e protegido contra envio duplo; erro preserva os dados; “Pular”. Volta à Home com `notice` (“Corrida concluída · X de CO₂ evitados”) em `SnackBar` |

### Domínio (`lib/shared/`)

- `places/place.dart` (`Place`, reexporta `palmas_places.dart`) e
  `places/palmas_places.dart` (`Palmas`: centro, cantos da área, “Meu local”
  na 104 Sul e 7 lugares; **coordenadas aproximadas**).
- `rides/ride_category.dart`: `eco`, `comfort`, `moto` (todas elétricas) com
  tarifa, ETA e g/km de CO₂ evitado (120/150/60, ilustrativo).
- `rides/ride_estimator.dart`: distância (latlong2) × 1,3; 9 m/s; preço
  arredondado a 10 centavos com mínimo.
- `rides/ride_service.dart`: `DefaultRideService` em memória, contando
  consultas: motorista após `assignAfterPolls` (3), embarque após mais
  `arriveAfterPolls` (3), chegada após mais `tripPolls` (4); ETA cai a cada
  consulta (~20 s no total). Recusa 2ª corrida ativa; cancela só antes do
  embarque; `rateRide` só para `completed` e uma vez por corrida.
- `rides/ride_rating.dart`: `RideRating(stars 1–5, comment ≤ 280)` e
  `sealed RatingResult` (`RatingSent`/`RatingFailure`).
- `rides/ride.dart`: `PaymentMethod`, `RideStatus`, `Driver` (com
  `batteryPercent`), `Ride`; reexporta `rides/ride_result.dart` (`RideResult`).
- `map/city_map.dart`: `CityMap` (`flutter_map` 8.3), tiles OSM,
  `CameraFit.coordinates`, `CameraConstraint.contain` (Palmas), polyline reta,
  marcadores, atribuição “© OpenStreetMap” no topo direito,
  `debugDisableTiles` para testes.
- `format.dart`: `formatEta`, `formatCo2`, `formatDistance`,
  `BrazilianPhoneFormatter`.

### Design system (`packages/design_system`, submódulo de `fastmob-design-system`)

Novos: `AppSegmentedTabs`, `ImpactCard`, `StarRating` (cor `semanticColors.star`,
Keys `star_1`…`star_5`); `DriverCard.batteryPercent`; tema com
`segmentedButtonTheme` (selecionado em laranja claro) e `checkboxTheme`.
`AppButton` corta rótulo longo com “…”; `FastMobLogo` encolhe o nome em
espaço estreito.

**Catálogo para desenvolvedores** (`packages/design_system/example`, feature
002) no lugar da galeria: menu responsivo com busca (fixo ≥ 900 px, gaveta no
celular), tema claro/escuro, Começar, Fundamentos (cores com hex copiável,
tipografia, espaçamento/raios, movimento), uma página por componente gerada de
um `ComponentDoc` (exemplo, playground, props, código copiável, orientações,
acessibilidade) e Padrões (entrada, escolher corrida, avaliação).
`example/test/catalog_test.dart` abre as 25 páginas (celular, computador,
escuro) e falha se algum componente exportado não tiver `ComponentDoc`.
Componente novo = arquivo + export + teste + `ComponentDoc`.

### Docs

`docs/api/auth.md` (login, cadastro com validação e tratamento no app, perfil
com `co2_avoided_grams`), `docs/api/rides.md` (categorias elétricas,
`co2_avoided_grams`, `vehicle.electric`, `vehicle.battery_percent`, fórmula e
tabela de tarifas, exemplos calculados para a rota 104 Sul → Aeroporto),
`docs/design/tema.md` (conceito elétrico, verde = ecológico, mapa, 11 telas).

### Testes (`test/`, `packages/design_system/test/`)

Fakes em `test/fakes.dart`; testes de domínio em `test/shared/`. Cobrem: formatadores e máscara, busca de
lugares, estimador, `DefaultRideService`, VMs e Views de login, cadastro,
abas, Home, confirmação e busca de motorista, `ServerSignUpReal` com
`MockClient`, e os componentes novos do DS. Nunca usar `pumpAndSettle` nas
telas com mapa pulsante ou spinner.

## 5. Próximos passos sugeridos

0. Modo motorista: persistir perfil/pontos (hoje some ao fechar o app),
   viagem do motorista passo a passo (buscar passageiro → em viagem) ligada à
   corrida do passageiro, check-in por GPS real.

Lista completa e priorizada em [docs/roadmap.md](docs/roadmap.md).

1. ~~Apagar o código morto do app antigo~~ (feito: `specs/002-design-system-catalog`).
2. ~~Tela **Em viagem** e **Avaliação**~~ (feito: `specs/001-ride-trip-rating`).
3. **Histórico** e **Perfil** com total de CO₂ evitado (pode reusar
   `StarRating` somente leitura).
4. Localização real (pacote `geolocator`) no lugar de “Meu local”.
5. Busca de endereços com Nominatim (OSM, gratuito; respeitar a política de
   uso) atrás da interface `PlaceSearch`.
6. Rota pelas ruas com OSRM público (gratuito) atrás de uma interface
   `RouteService`, substituindo a linha reta.
7. Recuperação de senha (`POST /auth/forgot`).

## 6. Convenções

- UI e docs em português; código e comentários em inglês.
- Widgets do app não leem `AppColors` direto: `Theme.of(context)` ou
  `context.semanticColors`.
- Laranja = marca/ação; verde (`success`) = elétrico/ecológico.
- Dinheiro em centavos (`int`). Componentes do DS recebem dados prontos.
- Ao entregar: avisar que não foi compilado e listar ressalvas.
