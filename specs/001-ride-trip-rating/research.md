# Research: Em viagem e Avaliação

Nenhum item ficou como NEEDS CLARIFICATION no Technical Context. As decisões
abaixo resolvem as escolhas de design.

## R1. Onde mostrar "Motorista a caminho" e "Em viagem"

- **Decision**: estender a cena `searching_driver` (mesma tela, painel muda por
  status) e manter o nome da pasta.
- **Rationale**: o mapa, o polling e o `PopScope` já existem ali; a spec trata
  as etapas como um só acompanhamento. Renomear a cena mexeria em 8 arquivos e
  nos testes sem ganho funcional (princípio VI).
- **Alternatives considered**: cena `in_trip` separada (duplicaria mapa e
  polling e criaria uma troca de tela no meio da corrida); renomear para
  `ride_tracking` (custo sem benefício nesta entrega).

## R2. Como a ViewModel dispara a navegação vinda do timer

- **Decision**: a ViewModel expõe `isCompleted` e `openRating(context)`; a View
  registra um listener no `initState` e chama `openRating` quando a corrida é
  concluída. Um flag garante navegação única.
- **Rationale**: a ViewModel não guarda `BuildContext` (princípio I) e o
  padrão é o mesmo de `ConfirmRideView` (`submit` → `openSearching(context)`).
- **Alternatives considered**: guardar o `context` na ViewModel (frágil após
  `dispose`); `Navigator` global por chave (foge do padrão Coordinator).

## R3. Simulação das etapas no `DefaultRideService`

- **Decision**: contar consultas por corrida. Após `assignAfterPolls` (3) →
  `driver_arriving` com ETA da categoria; após mais `arriveAfterPolls` (3) →
  `in_progress` com ETA = duração estimada da rota; após mais `tripPolls` (4) →
  `completed`. O ETA cai proporcionalmente a cada consulta.
- **Rationale**: com polling de 2 s, o fluxo completo leva ~20 s (SC-001) e
  continua determinístico para testes (`delay: Duration.zero`).
- **Alternatives considered**: tempo real com `Timer` no serviço (testes
  dependeriam de relógio); avançar uma etapa por consulta (rápido demais para
  demonstrar).

## R4. Resultado da avaliação

- **Decision**: `sealed class RatingResult` com `RatingSent` e
  `RatingFailure(message)`; `RideRating(stars, comment)` valida 1–5 e até 280
  caracteres.
- **Rationale**: a API responde `204 No Content` (não há corrida para devolver
  em `RideSuccess`); seguir o padrão de resultado `sealed` (princípio II).
- **Alternatives considered**: reaproveitar `RideResult` (forçaria inventar uma
  corrida no sucesso); `Future<String?>` (foge do padrão).

## R5. Mensagem de CO₂ na Home

- **Decision**: `HomeFactory.make(..., notice:)` repassa um texto opcional à
  `HomeViewModel`; a `HomeView` mostra um `SnackBar` no primeiro frame via
  `takeNotice()` (consumido uma vez). O texto é montado pelo
  `RateRideCoordinator` com `formatCo2`.
- **Rationale**: a Home continua sem conhecer corridas; os demais caminhos
  (login, cancelamento) não passam `notice` (História 3, cenário 2).
- **Alternatives considered**: mostrar o `SnackBar` no coordinator antes de
  navegar (funciona, mas é difícil de testar e mistura navegação com UI).

## R6. Estrelas e comentário

- **Decision**: novo componente `StarRating` no design system (value 0–5,
  `onChanged`, `Semantics` "N estrelas"); comentário com `AppTextField`
  (`maxLines: 3`) + `LengthLimitingTextInputFormatter(280)` e `helperText`
  "N/280".
- **Rationale**: estrelas serão reusadas (histórico, perfil) e o DS é a fonte
  única de UI (princípio IV); o limite não exige mudar a API do `AppTextField`.
- **Alternatives considered**: `Row` de `IconButton` direto na View (não
  reutilizável); adicionar `maxLength` ao `AppTextField` (mudança de API
  desnecessária agora).
