# Contract: RideService (avaliação)

Acréscimo à interface `RideService` em `lib/shared/rides/ride_service.dart`.

```dart
abstract interface class RideService {
  Future<RideResult> requestRide(RideDraft draft, PaymentMethod payment);
  Future<RideResult> fetchRide(String id);
  Future<RideResult> cancelRide(String id);

  /// Rates the driver of a completed ride. Never throws.
  Future<RatingResult> rateRide(String id, RideRating rating); // NOVO
}
```

## Mapeamento para a API (`docs/api/rides.md` → "Avaliar motorista")

| App | HTTP |
| --- | --- |
| `rateRide(id, RideRating(stars: 5, comment: 'x'))` | `POST /rides/{id}/rating` com `{ "stars": 5, "comment": "x" }` |
| `comment == null` | campo `comment` omitido |
| `RatingSent` | `204 No Content` |
| `RatingFailure('A corrida ainda não terminou.')` | `409 ride_not_completed` |
| `RatingFailure('Corrida não encontrada.')` | `404` |
| `RatingFailure('Sem conexão. Tente de novo.')` | falha de rede / timeout |

## Comportamento do `DefaultRideService` (simulado)

| Situação | Resultado |
| --- | --- |
| id desconhecido | `RatingFailure('Corrida não encontrada.')` |
| corrida não `completed` | `RatingFailure('A corrida ainda não terminou.')` |
| corrida já avaliada | `RatingFailure('Você já avaliou esta corrida.')` |
| caso normal | `RatingSent` (avaliação guardada em memória) |

Parâmetros de simulação do construtor: `assignAfterPolls` (3),
`arriveAfterPolls` (3), `tripPolls` (4).
