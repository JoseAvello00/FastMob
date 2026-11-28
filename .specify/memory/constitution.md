<!--
Sync Impact Report
- Version change: (template) → 1.0.0
- Modified principles: n/a (primeira versão)
- Added sections: Core Principles (I–VI), Restrições de Tecnologia e Domínio,
  Fluxo de Desenvolvimento e Qualidade, Governance
- Removed sections: nenhuma
- Templates: plan/spec/tasks leem esta constituição em tempo de execução;
  nenhum template precisou ser alterado
- Follow-up TODOs: nenhum
-->

# FastMob Constitution

## Core Principles

### I. Cena em MVVM + Factory + Coordinator (NÃO NEGOCIÁVEL)

Toda tela nova é uma cena em `lib/scenes/<nome>/` com, no mínimo, estes arquivos:
`<nome>_view.dart`, `<nome>_view_model.dart`, `<nome>_factory.dart` e
`<nome>_coordinator.dart`.

- A **View** é `StatefulWidget`, observa a ViewModel com `ListenableBuilder` e
  descarta a ViewModel no `dispose`. Ela MUST NOT conter regra de negócio nem
  conhecer a próxima tela.
- A **ViewModel** estende `ChangeNotifier with SafeNotifier` e recebe serviços e
  coordinator pelo construtor. Ela MUST NOT instanciar serviços concretos.
- A **Factory** (`abstract final class` com `static Widget make(...)`) é o único
  lugar que monta a cena e liga as dependências vindas de `AppServices`.
- O **Coordinator** é uma `abstract interface class` com uma implementação
  `Default…`; toda navegação passa por ele.

Motivo: é o padrão exigido pela disciplina e mantém cada cena testável com
fakes, sem `BuildContext` na lógica.

### II. Serviços por interface (Strategy) e injeção via AppServices

Todo acesso a dados ou backend fica atrás de uma interface (ex.: `ServerLogin`,
`RideService`, `PlaceSearch`) com uma implementação simulada e, quando houver
API, uma real.

- `AppServices` é criado uma única vez no `main` e é o único ponto onde se troca
  mock por real.
- Serviços MUST NOT lançar exceções para a camada de cena: retornam um resultado
  `sealed` (`…Success` / `…Failure`) tratado com `switch`.
- O app MUST rodar inteiro sem backend (`AppServices.mock()`).

Motivo: permite demonstrar o app offline e trocar a implementação sem tocar nas
cenas.

### III. Testes acompanham cada mudança

Toda cena, ViewModel e serviço novos MUST ter testes em `test/` (ou em
`packages/design_system/test/` para componentes), usando os fakes de
`test/fakes.dart`.

- ViewModels: testes unitários cobrindo sucesso, falha e estado de carregamento.
- Views: testes de widget do fluxo principal, localizando widgets por `Key`.
- MUST NOT usar `pumpAndSettle` em telas com animação contínua (mapa pulsante,
  spinner); use `pump(duração)`. Tamanho de tela via `useScreenSize`.
- `flutter test` MUST passar antes de considerar uma tarefa concluída.

Motivo: o projeto é avaliado também pela qualidade; testes evitam regressões no
fluxo de corrida.

### IV. Design system como fonte única da interface

Componentes reutilizáveis vivem em `packages/design_system` e aparecem na
galeria (`example/`).

- Widgets do app MUST NOT ler `AppColors` direto: usam `Theme.of(context)` ou
  `context.semanticColors`. Espaçamentos via `AppSpacing` / `Gap`.
- Laranja = marca e ação; verde (`success`) = elétrico e ecológico.
- Componentes do DS recebem dados já prontos (texto, centavos, percentuais) e
  não conhecem o domínio do app.
- Componente novo no DS MUST ter teste e entrada na galeria.

Motivo: identidade visual consistente e componentes demonstráveis isoladamente.

### V. Sustentabilidade visível e domínio de Palmas

O diferencial do FastMob é a frota 100% elétrica.

- Toda tela ligada a uma corrida SHOULD mostrar o impacto (CO₂ evitado) quando
  esse dado existir.
- Mapa: `flutter_map` + OpenStreetMap, restrito a Palmas (TO), sem chave de API.
  Serviços externos gratuitos (Nominatim, OSRM) só entram atrás de uma
  interface e respeitando a política de uso.
- Dinheiro em centavos (`int`); CO₂ em gramas (`int`).

Motivo: é o que diferencia o projeto de um clone genérico de app de corrida.

### VI. Simplicidade e código vivo

- Não manter código morto: arquivo que nenhum ponto usa e não compila MUST ser
  removido.
- Sem dependência nova sem necessidade clara; prefira o SDK e os pacotes já
  usados.
- Comportamento novo começa pelo mínimo que atende à spec (YAGNI).

Motivo: projeto acadêmico pequeno; complexidade sem uso só atrapalha a
avaliação e a manutenção.

## Restrições de Tecnologia e Domínio

- Flutter estável com Dart `^3.13`; recursos da linguagem atual são permitidos
  (parâmetros nomeados privados `required this._x`, elementos null-aware,
  `sealed`, pattern matching).
- Idioma: interface do usuário e documentação em **português (pt-BR)**; código,
  identificadores e comentários em **inglês**.
- Contrato de API documentado em `docs/api/`; qualquer mudança de request ou
  response MUST atualizar esses arquivos na mesma entrega.
- Telas e tema documentados em `docs/design/tema.md`; tela nova MUST entrar na
  lista de telas.

## Fluxo de Desenvolvimento e Qualidade

- Features seguem o Spec Kit: `/speckit-specify` → `/speckit-plan` →
  `/speckit-tasks` → `/speckit-implement`, com artefatos em `specs/NNN-nome/`.
- Portões de qualidade antes de concluir uma feature:
  1. `flutter test` passa no app e no `packages/design_system`.
  2. `dart analyze` sem erros (o `flutter analyze` falha neste caminho com
     acento; use `dart analyze`).
  3. README, HANDOFF e docs afetados estão atualizados.
- Commits pequenos e descritivos; nada de segredos ou tokens no repositório.

## Governance

Esta constituição prevalece sobre outras práticas do projeto. Toda spec, plano
e revisão MUST conferir conformidade com os princípios acima; desvios precisam
ser justificados na seção "Complexity Tracking" do plano.

- Emendas: alterar este arquivo, descrever a mudança no Sync Impact Report e
  atualizar o `HANDOFF.md` quando a mudança afetar o fluxo de trabalho.
- Versionamento semântico: MAJOR remove ou redefine princípio; MINOR adiciona
  princípio ou seção; PATCH corrige redação.
- Orientação de contexto para agentes e pessoas: `HANDOFF.md`.

**Version**: 1.0.0 | **Ratified**: 2026-11-27 | **Last Amended**: 2026-11-27
