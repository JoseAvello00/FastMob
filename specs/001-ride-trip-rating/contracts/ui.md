# Contract: telas, Keys e navegação

## Navegação

```text
Home ─push─▶ ConfirmRide ─pushReplacement─▶ SearchingDriver (procurando → a caminho → em viagem)
                                              │ cancelar ─pushAndRemoveUntil─▶ Home
                                              └ concluída ─pushAndRemoveUntil─▶ RateRide
RateRide ─(enviar | pular) pushAndRemoveUntil─▶ Home(notice: "Corrida concluída · X de CO₂ evitados")
```

| Coordinator | Método novo |
| --- | --- |
| `SearchingDriverCoordinator` | `void showRating(BuildContext context, Ride ride)` |
| `RateRideCoordinator` (novo) | `void backToHome(BuildContext context, Ride ride)` |

`SearchingDriver` e `RateRide` usam `PopScope(canPop: false)`.

## Keys (para testes)

| Tela | Key | Widget |
| --- | --- | --- |
| SearchingDriver | `searching_panel` | painel "procurando" (existente) |
| SearchingDriver | `driver_found_panel` | painel "a caminho" (existente) |
| SearchingDriver | `in_trip_panel` | painel "Em viagem" (novo) |
| SearchingDriver | `searching_cancel` | botão cancelar (só em procurando/a caminho) |
| SearchingDriver | `searching_error` | erro (existente) |
| RateRide | `rate_summary` | resumo valor + pagamento |
| RateRide | `rate_impact` | `ImpactCard` |
| RateRide | `rate_stars` | `StarRating` |
| RateRide | `rate_comment` | campo de comentário |
| RateRide | `rate_submit` | "Enviar avaliação" |
| RateRide | `rate_skip` | "Pular" |
| RateRide | `rate_error` | mensagem de erro |
| StarRating (DS) | `star_1` … `star_5` | cada estrela |

## Componente `StarRating` (design system)

```dart
const StarRating({
  required int value,              // 0 = nenhuma, 1..5
  ValueChanged<int>? onChanged,    // null = somente leitura
  double size = 40,
});
```

- Estrela preenchida usa `semanticColors.star` (a mesma do `DriverCard`);
  vazia usa `semanticColors.muted`.
- Cada estrela tem `Semantics(label: 'N estrela(s)', selected: N <= value)`.
