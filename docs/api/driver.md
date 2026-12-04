# Área do motorista

Rotas usadas pela conta de motorista (`user.role = "driver"`, ver
[auth.md](auth.md)). Todas exigem `Authorization: Bearer <token>` de um
motorista; uma conta de passageiro recebe `403 not_a_driver`.

No app, tudo passa pela interface `DriverService`. Nesta versão só existe o
servidor simulado (`DefaultDriverService`, em memória); estes contratos são o
que um backend real precisa implementar.

| Ação | Método e rota |
| --- | --- |
| Perfil, nível e números do dia | `GET /driver/profile` |
| Cadastrar ou editar o veículo | `PUT /driver/vehicle` |
| Ficar online / offline | `POST /driver/status` |
| Próxima oferta de corrida (polling) | `GET /driver/offers/next` |
| Aceitar oferta | `POST /driver/offers/{id}/accept` |
| Recusar oferta | `POST /driver/offers/{id}/decline` |
| Listar eletropostos | `GET /charging-stations` |
| Check-in no eletroposto | `POST /charging-stations/{id}/check-in` |
| Recarregar com desconto | `POST /charging-stations/{id}/recharges` |

## Perfil

`GET /driver/profile` → `200 OK`

```json
{
  "vehicle": {
    "model_id": "byd_dolphin_mini",
    "model_name": "BYD Dolphin Mini",
    "battery_kwh": 38,
    "range_km": 280,
    "plate": "RKT2E31",
    "color": "Branco",
    "year": 2024
  },
  "battery_percent": 64,
  "online": false,
  "points": 420,
  "level": { "id": "bronze", "label": "Bronze", "discount_percent": 5, "next_level_points": 500 },
  "today": { "rides": 0, "earnings": 0, "currency": "BRL" },
  "total_rides": 0,
  "co2_avoided_grams": 0,
  "recharges": 0,
  "missions": [
    { "id": "rides_3", "title": "Faça 3 corridas hoje", "target": 3, "current": 0, "bonus_points": 100, "claimed": false }
  ],
  "achievements": [
    { "id": "first_ride", "title": "Primeira corrida", "unlocked": false }
  ],
  "checked_in_station_id": null,
  "location": { "lat": -10.1890, "lng": -48.3305 }
}
```

`vehicle` é `null` até o cadastro. Dinheiro em centavos, CO₂ em gramas.

## Veículo

`PUT /driver/vehicle`

```json
{ "model_id": "byd_seal", "plate": "QXE7B09", "color": "Azul", "year": 2025 }
```

| Campo | Regra |
| --- | --- |
| `model_id` | Um dos modelos 100% elétricos aceitos (`GET /driver/vehicle-models`). |
| `plate` | Maiúsculas, sem hífen. Mercosul `AAA9A99` ou antiga `AAA9999`. |
| `color` | Texto, 2+ letras. |
| `year` | De 2015 até o ano atual + 1. |

Resposta `200 OK` com o perfil. Erros: `422 validation_failed` (com
`error.fields`); `409 plate_taken` (placa em outra conta).

**Validação no app antes de enviar** (`Vehicle.validate`): mesmas regras; o
campo da placa aceita minúsculas e hífen e o app normaliza.

## Online / offline

`POST /driver/status` com `{ "online": true }` → `200 OK` com o perfil.

| Status | `error.code` | Quando | Mensagem no app |
| --- | --- | --- | --- |
| `409` | `vehicle_required` | Sem veículo cadastrado. | "Cadastre seu carro elétrico para ficar online." |
| `409` | `battery_low` | Bateria abaixo de 15%. | "Bateria baixa (X%). Recarregue num eletroposto para ficar online." |

Ficar offline descarta a oferta pendente.

## Ofertas de corrida

`GET /driver/offers/next` — o app consulta a cada 4 s enquanto online e sem
oferta na tela. `204 No Content` quando não há oferta; `200 OK`:

```json
{
  "id": "offer_1",
  "passenger_name": "Ana Ribeiro",
  "pickup": { "name": "Praça dos Girassóis", "address": "Centro, Palmas", "location": { "lat": -10.1844, "lng": -48.3336 } },
  "destination": { "name": "Parque Cesamar", "address": "Quadra 506 Sul, Palmas", "location": { "lat": -10.2040, "lng": -48.3215 } },
  "distance_meters": 3400,
  "driver_earnings": 957,
  "currency": "BRL",
  "co2_avoided_grams": 408,
  "battery_cost_percent": 2
}
```

`driver_earnings` é a parte do motorista: **80%** do valor da corrida.

### Aceitar

`POST /driver/offers/{id}/accept` → `200 OK`

```json
{
  "profile": { "...": "perfil atualizado" },
  "summary": {
    "earnings": 957,
    "points": 48,
    "bonus_points": 0,
    "co2_avoided_grams": 408,
    "went_offline": false
  }
}
```

Nesta versão a corrida aceita já termina concluída (a viagem do lado do
motorista não é simulada passo a passo). `went_offline` é `true` quando a
bateria caiu abaixo de 15%.

| Status | `error.code` | Quando |
| --- | --- | --- |
| `409` | `offer_gone` | Oferta expirada ou de outro motorista: "Esta oferta não está mais disponível." |
| `409` | `battery_low` | Bateria insuficiente: "Bateria insuficiente para esta corrida. Recarregue num eletroposto." |

### Recusar

`POST /driver/offers/{id}/decline` → `200 OK` com o perfil.

## Eletropostos

`GET /charging-stations` → `200 OK`

```json
{
  "items": [
    {
      "id": "girassois",
      "name": "Eletroposto Girassóis",
      "address": "Av. Teotônio Segurado, Centro",
      "location": { "lat": -10.1830, "lng": -48.3360 },
      "price_per_kwh": 219,
      "currency": "BRL",
      "partner_bonus_percent": 10,
      "connector": "CCS2 · 60 kW"
    }
  ]
}
```

Os 6 eletropostos do app são **fictícios** (`ChargingStations.all`), perto de
lugares conhecidos de Palmas.

### Check-in

`POST /charging-stations/{id}/check-in` → `200 OK` com o perfil
(`checked_in_station_id` e `location` = posto). Num backend real o servidor
confere a distância do GPS (≤ 150 m); no protótipo o botão "Cheguei ao
eletroposto" simula a chegada.

### Recarga com desconto

`POST /charging-stations/{id}/recharges` com `{ "kwh": 20 }` → `201 Created`

```json
{
  "profile": { "...": "perfil atualizado" },
  "receipt": {
    "kwh": 20,
    "full_price": 4380,
    "discount_percent": 20,
    "final_price": 3504,
    "saved": 876,
    "currency": "BRL",
    "points": 40,
    "bonus_points": 80,
    "battery_before": 40,
    "battery_after": 93
  }
}
```

| Status | `error.code` | Quando | Mensagem no app |
| --- | --- | --- | --- |
| `409` | `check_in_required` | Sem check-in neste posto. | "Faça o check-in no eletroposto primeiro." |
| `409` | `battery_full` | Bateria em 100%. | "A bateria já está cheia." |
| `422` | `validation_failed` | `kwh` ≤ 0. | "Escolha quantos kWh." |

Se `kwh` passa do espaço livre na bateria, o servidor cobra só o que cabe.

## Regras da gamificação

As regras são as mesmas do app (`lib/shared/driver/gamification.dart`):

| Nível | Pontos | Desconto em todo eletroposto |
| --- | --- | --- |
| Bronze | 0+ | 5% |
| Prata | 500+ | 10% |
| Ouro | 1500+ | 15% |
| Diamante | 3000+ | 20% |

- **Desconto da recarga** = desconto do nível + bônus do posto parceiro,
  **no máximo 40%**. Preço = kWh × preço/kWh × (100 − desconto) / 100.
- **Pontos**: corrida = 40 + 1 a cada 50 g de CO₂ evitado; recarga =
  30 + 1 a cada 2 kWh; missão = bônus da missão, pago **uma vez**.
- **Missões**: 3 corridas no dia (+100), 1 recarga (+80), 2 kg de CO₂ (+120).
- **Selos**: primeira corrida, 10 kg de CO₂, 5 recargas, nível Ouro.
