# FastMob

Aplicativo Flutter de mobilidade urbana **100% elétrica** para Palmas (TO), no
estilo 99/Uber: crie sua conta, escolha o destino no mapa, veja o preço e o
CO₂ que a corrida evita, confirme e acompanhe o motorista elétrico chegando.

## Fluxo

```text
Entrar | Criar conta  →  Home (mapa + destino + categoria)
                      →  Confirmar corrida  →  Procurando motorista
                                            →  Motorista a caminho
                                            →  Em viagem
                                            →  Avaliação  →  Home (aviso do CO₂ evitado)
```

## Estrutura

```text
lib/
  main.dart                 # cria AppServices e abre a AuthScene
  shared/
    app_services.dart       # serviços injetados nas factories (mock ou real)
    api_config.dart         # URL base e timeout da API
    format.dart             # tempo, CO₂, distância, máscara de celular
    map/city_map.dart       # mapa gratuito (OpenStreetMap + flutter_map)
    places/                 # Place, lugares de Palmas, busca
    rides/                  # categorias elétricas, estimativa, corrida,
                            # RideResult e RideService
    session/                # UserSession (token + nome)
    safe_notifier.dart
  scenes/
    auth/                   # tela com as abas Entrar | Criar conta
    login/                  # LoginScene   (MVVM + Factory + Coordinator + ServerLogin)
    sign_up/                # SignUpScene  (MVVM + Factory + Coordinator + ServerSignUp)
    home/                   # HomeScene
    confirm_ride/           # ConfirmRideScene
    searching_driver/       # SearchingDriverScene (procurando, a caminho, em viagem)
    rate_ride/              # RateRideScene (estrelas + comentário, ou pular)
packages/design_system/     # SUBMÓDULO git: design system + catálogo (example/)
                            # repositório: JoseAvello00/fastmob-design-system
docs/
  api/                      # contrato da API: requests e responses
  design/tema.md            # tema, cores, componentes e lista de telas
test/                       # fakes.dart, shared/ e scenes/
```

## Padrões de projeto aplicados

| Padrão | Onde |
| --- | --- |
| MVVM | Cada View observa sua ViewModel (`ChangeNotifier`) com `ListenableBuilder` |
| Factory | `LoginFactory`, `SignUpFactory`, `HomeFactory`, `ConfirmRideFactory`, `SearchingDriverFactory`, `AuthFactory` montam as cenas |
| Injeção de dependências | ViewModels recebem serviço + coordinator pelo construtor; `AppServices` é criado uma vez no `main` |
| Coordinator | Cada cena tem um `…Coordinator`; a View nunca conhece a próxima tela |
| Strategy | `ServerLogin`, `ServerSignUp`, `PlaceSearch`, `RideEstimator`, `RideService`: interface + versão simulada (e real, no login e cadastro) |
| Result (sealed class) | `LoginResult`, `SignUpResult`, `RideResult` |
| Observer | ViewModels notificam as Views; a busca de motorista usa polling com `Timer` |
| Composite | `AuthView` compõe as cenas de login e cadastro em abas |
| Theme Extension | `AppSemanticColors` (`context.semanticColors`) |

## Design system como biblioteca (submódulo)

O design system tem repositório próprio,
[fastmob-design-system](https://github.com/JoseAvello00/fastmob-design-system),
e entra no FastMob como **submódulo git** em `packages/design_system`. O app o
consome como pacote local (`path: packages/design_system` no `pubspec.yaml`).

```sh
# clonar o FastMob já com o design system
git clone --recurse-submodules https://github.com/JoseAvello00/Mobile-2.git

# num clone que já existe (pasta packages/design_system vazia)
git submodule update --init

# trazer a versão mais nova do design system para o app
git submodule update --remote packages/design_system
git add packages/design_system && git commit -m "Update design system"
```

Para mudar um componente: edite dentro de `packages/design_system`, faça
commit e push **lá dentro** (vai para o repositório do design system) e depois,
na raiz, commite a nova versão do submódulo (`git add packages/design_system`).

## Executar

No VS Code, abra a pasta e use **Run and Debug** → “FastMob (Chrome)” ou
“Catálogo do design system (Chrome)”. Pelo terminal:

```sh
git submodule update --init   # só na primeira vez
flutter pub get
flutter test
flutter run
cd packages/design_system/example && flutter run -d chrome   # catálogo do design system
```

O app roda sem backend (servidores simulados). Conta de demonstração:
`ana@fastmob.dev` / `123456`. Na aba **Criar conta**, qualquer e-mail novo
funciona; `ana@fastmob.dev` mostra o erro de e-mail já cadastrado.

Para usar a API real no login e no cadastro, troque `AppServices.mock()` por
`AppServices.realAuth()` em `lib/main.dart`. O contrato está em
[docs/api](docs/api/README.md).

## Mapa gratuito

O mapa usa [flutter_map](https://pub.dev/packages/flutter_map) com os tiles do
OpenStreetMap: sem chave de API e sem custo. Precisa de internet para baixar
os tiles.

- **Android:** a permissão `INTERNET` já está no
  `android/app/src/main/AndroidManifest.xml`.
- **macOS:** habilite “Outgoing Connections (Client)” no Xcode, ou adicione
  `com.apple.security.network.client` aos entitlements.
- A política de uso dos tiles do OpenStreetMap permite uso leve, como um
  projeto acadêmico. Para produção, troque `MapTiles.urlTemplate` por um
  provedor de tiles próprio.

## Documentação

- [API: requests e responses](docs/api/README.md)
- [Tema do app e lista de telas](docs/design/tema.md)
- [Design system](packages/design_system/README.md) e seu
  [catálogo para desenvolvedores](packages/design_system/example/README.md)
- [Roadmap: próximas ideias](docs/roadmap.md)

## Desenvolvimento com Spec Kit

O projeto usa o [Spec Kit](https://github.com/github/spec-kit) do GitHub
(Spec-Driven Development). As regras do projeto ficam em
[.specify/memory/constitution.md](.specify/memory/constitution.md) e cada feature
tem spec, plano e tarefas em `specs/NNN-nome/`. No Claude Code:

```text
/speckit-specify <descrição da feature>   →  specs/NNN-nome/spec.md
/speckit-clarify                           (opcional) tira ambiguidades
/speckit-plan                              →  plan.md, research.md, data-model.md, contracts/
/speckit-tasks                             →  tasks.md
/speckit-implement                         executa as tarefas
```

Features entregues com esse fluxo: [001 Em viagem e Avaliação](specs/001-ride-trip-rating/spec.md) e [002 Design system separado + catálogo](specs/002-design-system-catalog/spec.md).
