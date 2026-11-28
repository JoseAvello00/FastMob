# Data Model: Em viagem e Avaliação

## Ride (existente, `lib/shared/rides/ride.dart`)

Sem campos novos. O que muda é o uso de `status` e `etaSeconds`:

| Campo | Uso nesta feature |
| --- | --- |
| `status` | Avança `searching → driverArriving → inProgress → completed` (ou `cancelled`) |
| `etaSeconds` | Em `driverArriving`: tempo para o motorista chegar. Em `inProgress`: tempo até o destino. Em `completed`: `0` |
| `driver` | Preenchido a partir de `driverArriving` |
| `priceCents`, `paymentMethod`, `co2AvoidedGrams` | Mostrados no resumo da avaliação |

### Transições de estado

```text
searching ──(motorista aceita)──▶ driverArriving ──(chegou à origem)──▶ inProgress ──(chegou ao destino)──▶ completed
    │                                  │
    └──────────(cancelar)──────────────┴──▶ cancelled
```

- Cancelar só é permitido em `searching`, `driverAssigned` e `driverArriving`
  (FR-002, FR-004). O serviço já recusa cancelar em `inProgress`/`completed`.
- Estados terminais (param o polling): `completed`, `cancelled`, `noDriver`.

## RideRating (novo, `lib/shared/rides/ride_rating.dart`)

| Campo | Tipo | Regra |
| --- | --- | --- |
| `stars` | `int` | Obrigatório, 1 a 5 |
| `comment` | `String?` | Opcional; espaços nas pontas removidos; vazio → `null`; até 280 caracteres (`RideRating.maxCommentLength`) |

Relação: pertence a uma `Ride` com `status == completed`; no máximo uma por
corrida.

## RatingResult (novo, sealed)

| Variante | Campos | Quando |
| --- | --- | --- |
| `RatingSent` | — | Avaliação aceita |
| `RatingFailure` | `message: String` | Corrida inexistente, não concluída, já avaliada ou erro de rede |

## Estado das ViewModels

### SearchingDriverViewModel (estendida)

| Getter | Verdadeiro quando |
| --- | --- |
| `isSearching` | `status == searching` |
| `hasDriver` | `status.hasDriver && driver != null` (a caminho ou em viagem) |
| `isInProgress` | `status == inProgress` |
| `isCompleted` | `status == completed` |
| `canCancel` | `searching`, `driverAssigned` ou `driverArriving` |

Polling continua até um estado terminal.

### RateRideViewModel (nova)

| Estado | Tipo | Inicial |
| --- | --- | --- |
| `ride` | `Ride` | recebido da factory |
| `stars` | `int` | `0` (nenhuma) |
| `comment` | `String` | `''` |
| `isSending` | `bool` | `false` |
| `errorMessage` | `String?` | `null` |
| `canSubmit` | `bool` (derivado) | `stars > 0 && !isSending` |

### HomeViewModel (estendida)

| Estado | Tipo | Regra |
| --- | --- | --- |
| `notice` | `String?` | Recebido da factory; `takeNotice()` devolve uma vez e limpa |
