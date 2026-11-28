# Corridas

Todas as rotas exigem `Authorization: Bearer <token>`. A frota da FastMob é
**100% elétrica**: toda categoria é um veículo elétrico, e as respostas trazem
quanto CO₂ a corrida evita em comparação a um veículo a combustão.

No app, este contrato é implementado por `RideEstimator` (estimativa) e
`RideService` (pedido, acompanhamento e cancelamento). Hoje as duas interfaces
usam versões simuladas (`DefaultRideEstimator`, `DefaultRideService`); a versão
real troca só a implementação injetada em `AppServices`.

## Fluxo

```text
POST /rides/estimates   → quanto custa, quanto demora e quanto CO₂ evita
POST /rides             → pede a corrida (status: searching)
GET  /rides/{id}        → o app consulta a cada 2 segundos
POST /rides/{id}/cancel → cancela, se ainda for possível
GET  /rides             → histórico
POST /rides/{id}/rating → avalia o motorista
```

### Status da corrida

```text
searching → driver_assigned → driver_arriving → in_progress → completed
    │              │                 │
    └──────────────┴─────────────────┴──────────→ cancelled
```

| `status` | Significado | Texto no app |
| --- | --- | --- |
| `searching` | Procurando motorista | “Procurando motorista” |
| `driver_assigned` | Motorista aceitou | “Motorista confirmado” |
| `driver_arriving` | Motorista a caminho do embarque | “Motorista a caminho” |
| `in_progress` | Passageiro a bordo | “Em viagem” |
| `completed` | Chegou ao destino | “Concluída” |
| `cancelled` | Cancelada por qualquer parte | “Cancelada” |
| `no_driver` | Ninguém aceitou a tempo | “Sem motoristas” |

### Categorias (`category`)

| Valor | Nome no app | Veículo típico | CO₂ evitado por km* |
| --- | --- | --- | --- |
| `eco` | Eco | Compacto elétrico (BYD Dolphin Mini) | 120 g |
| `comfort` | Eco Conforto | Sedã elétrico (BYD Seal) | 150 g |
| `moto` | Moto Elétrica | Moto elétrica (Voltz EVS) | 60 g |

\* Estimativa ilustrativa do que um veículo a combustão da mesma classe
emitiria. O app calcula `co2_avoided_grams = g/km × distância`.

## Estimativa

Calcula preço, tempo de chegada e CO₂ evitado para cada categoria. Alimenta os
cartões de categoria (`RideOptionCard`) da Home.

| Item | Valor |
| --- | --- |
| Método | `POST` |
| Rota | `/rides/estimates` |

### Request

```json
{
  "origin": { "lat": -10.1890, "lng": -48.3305, "address": "Quadra 104 Sul" },
  "destination": { "lat": -10.2915, "lng": -48.3570, "address": "Aeroporto de Palmas" }
}
```

| Campo | Tipo | Obrigatório | Descrição |
| --- | --- | --- | --- |
| `origin.lat`, `origin.lng` | number | Sim | Ponto de embarque. |
| `origin.address` | string | Não | Texto para exibir. |
| `destination.lat`, `destination.lng` | number | Sim | Ponto de destino. |
| `destination.address` | string | Não | Texto para exibir. |

### Response — `200 OK`

```json
{
  "distance_m": 15306,
  "duration_s": 1701,
  "options": [
    {
      "category": "eco",
      "name": "Eco",
      "description": "Compacto elétrico",
      "price_cents": 3420,
      "currency": "BRL",
      "eta_seconds": 240,
      "co2_avoided_grams": 1837,
      "available": true
    },
    {
      "category": "comfort",
      "name": "Eco Conforto",
      "description": "Sedã elétrico espaçoso",
      "price_cents": 4610,
      "currency": "BRL",
      "eta_seconds": 360,
      "co2_avoided_grams": 2296,
      "available": true
    },
    {
      "category": "moto",
      "name": "Moto Elétrica",
      "description": "Mais ágil no trânsito",
      "price_cents": 2390,
      "currency": "BRL",
      "eta_seconds": 180,
      "co2_avoided_grams": 918,
      "available": true
    }
  ]
}
```

| Campo | Tipo | Descrição |
| --- | --- | --- |
| `distance_m` | integer | Distância da rota, em metros. |
| `duration_s` | integer | Duração da viagem, em segundos. |
| `options[].category` | string | Ver tabela de categorias. |
| `options[].price_cents` | integer | Preço estimado, em centavos. |
| `options[].eta_seconds` | integer | Tempo até o motorista chegar. O app exibe “4 min”. |
| `options[].co2_avoided_grams` | integer | CO₂ que a corrida evita, em gramas. O app exibe “1,8 kg”. |
| `options[].available` | boolean | `false` desativa a opção no app. |

**Fórmula da versão simulada** (`DefaultRideEstimator`): distância em linha
reta × 1,3 (fator de ruas); duração a 9 m/s (~32 km/h); preço =
máx(mínimo, base + km × preço/km + min × preço/min), arredondado a 10 centavos.

| Categoria | Base | Por km | Por minuto | Mínimo |
| --- | --- | --- | --- | --- |
| `eco` | R$ 4,00 | R$ 1,60 | R$ 0,20 | R$ 8,00 |
| `comfort` | R$ 5,40 | R$ 2,16 | R$ 0,27 | R$ 10,80 |
| `moto` | R$ 2,80 | R$ 1,12 | R$ 0,14 | R$ 5,60 |

### Erros

| Status | `error.code` | Quando ocorre |
| --- | --- | --- |
| `422` | `validation_failed` | Coordenadas ausentes ou inválidas. |
| `422` | `out_of_service_area` | Origem ou destino fora de Palmas. |

## Pedir corrida

| Item | Valor |
| --- | --- |
| Método | `POST` |
| Rota | `/rides` |
| Headers extras | `Idempotency-Key: <uuid>` (recomendado) |

### Request

```json
{
  "category": "eco",
  "origin": { "lat": -10.1890, "lng": -48.3305, "address": "Quadra 104 Sul" },
  "destination": { "lat": -10.2915, "lng": -48.3570, "address": "Aeroporto de Palmas" },
  "price_cents": 3420,
  "payment_method": "pix"
}
```

| Campo | Tipo | Obrigatório | Descrição |
| --- | --- | --- | --- |
| `category` | string | Sim | Categoria escolhida. |
| `origin` / `destination` | object | Sim | Como na estimativa. |
| `price_cents` | integer | Sim | Preço que o passageiro viu. Se mudou, a API responde `409 price_changed`. |
| `payment_method` | string | Sim | `pix`, `card` ou `cash`. |

### Response — `201 Created`

```json
{
  "id": "ride_8f3k2",
  "status": "searching",
  "category": "eco",
  "origin": { "lat": -10.1890, "lng": -48.3305, "address": "Quadra 104 Sul" },
  "destination": { "lat": -10.2915, "lng": -48.3570, "address": "Aeroporto de Palmas" },
  "price_cents": 3420,
  "currency": "BRL",
  "payment_method": "pix",
  "co2_avoided_grams": 1837,
  "driver": null,
  "created_at": "2026-11-23T22:15:00Z"
}
```

### Erros

| Status | `error.code` | Quando ocorre | Tratamento no app |
| --- | --- | --- | --- |
| `409` | `price_changed` | O preço mudou desde a estimativa. | Refaz a estimativa. |
| `409` | `ride_in_progress` | Já existe uma corrida ativa. | “Você já tem uma corrida em andamento.” |
| `422` | `validation_failed` | Campo ausente ou inválido. | Mensagem genérica. |

## Acompanhar corrida

| Item | Valor |
| --- | --- |
| Método | `GET` |
| Rota | `/rides/{id}` |

O app consulta esta rota a cada 2 segundos enquanto o status é `searching`
(`SearchingDriverViewModel`) e para quando um motorista aceita.

### Response — `200 OK`

Mesmo objeto do pedido, com `driver` e `eta_seconds` preenchidos a partir de
`driver_assigned`:

```json
{
  "id": "ride_8f3k2",
  "status": "driver_arriving",
  "category": "eco",
  "origin": { "lat": -10.1890, "lng": -48.3305, "address": "Quadra 104 Sul" },
  "destination": { "lat": -10.2915, "lng": -48.3570, "address": "Aeroporto de Palmas" },
  "price_cents": 3420,
  "currency": "BRL",
  "payment_method": "pix",
  "co2_avoided_grams": 1837,
  "eta_seconds": 240,
  "driver": {
    "id": "drv_77c1",
    "name": "Carlos Souza",
    "rating": 4.9,
    "photo_url": null,
    "phone": "+5563988880000",
    "vehicle": {
      "model": "BYD Dolphin Mini",
      "color": "branco",
      "plate": "RKT-2E31",
      "electric": true,
      "battery_percent": 82
    },
    "location": { "lat": -10.1901, "lng": -48.3302, "heading": 212 }
  },
  "created_at": "2026-11-23T22:15:00Z"
}
```

| Campo | Tipo | Descrição |
| --- | --- | --- |
| `eta_seconds` | integer | Quanto falta para o motorista chegar (ou para o destino, se `in_progress`). |
| `driver.rating` | number | Nota de 0 a 5. O `DriverCard` exibe “4,9”. |
| `driver.photo_url` | string \| null | Foto; sem ela o app mostra as iniciais. |
| `driver.vehicle.electric` | boolean | Sempre `true` na FastMob. |
| `driver.vehicle.battery_percent` | integer | Carga da bateria (0–100), exibida no `DriverCard`. |
| `driver.location` | object | Posição atual e direção (`heading`, em graus). |

### Erros

| Status | `error.code` | Quando ocorre |
| --- | --- | --- |
| `404` | `ride_not_found` | A corrida não existe ou é de outra pessoa. |

## Cancelar corrida

| Item | Valor |
| --- | --- |
| Método | `POST` |
| Rota | `/rides/{id}/cancel` |

### Request

```json
{ "reason": "changed_mind" }
```

`reason` (opcional): `changed_mind`, `driver_too_far`, `wrong_address`, `other`.

### Response — `200 OK`

```json
{
  "id": "ride_8f3k2",
  "status": "cancelled",
  "cancellation_fee_cents": 0,
  "currency": "BRL"
}
```

### Erros

| Status | `error.code` | Quando ocorre | Tratamento no app |
| --- | --- | --- | --- |
| `409` | `ride_not_cancellable` | A corrida já está em andamento ou concluída. | Mensagem sob o botão, continua na tela. |

## Histórico

| Item | Valor |
| --- | --- |
| Método | `GET` |
| Rota | `/rides?limit=20&cursor=<cursor>&status=completed` |

### Response — `200 OK`

```json
{
  "items": [
    {
      "id": "ride_8f3k2",
      "status": "completed",
      "category": "eco",
      "origin": { "address": "Quadra 104 Sul" },
      "destination": { "address": "Aeroporto de Palmas" },
      "price_cents": 3420,
      "currency": "BRL",
      "co2_avoided_grams": 1837,
      "completed_at": "2026-11-23T22:41:00Z"
    }
  ],
  "total_co2_avoided_grams": 48210,
  "next_cursor": null
}
```

`total_co2_avoided_grams` soma todas as corridas concluídas da pessoa, para a
futura tela de perfil (“Você já evitou 48 kg de CO₂”).

## Avaliar motorista

| Item | Valor |
| --- | --- |
| Método | `POST` |
| Rota | `/rides/{id}/rating` |

```json
{ "stars": 5, "comment": "Carro silencioso e direção tranquila." }
```

`stars` é obrigatório (1 a 5); `comment` é opcional. Resposta `204 No Content`.
Só vale para corridas `completed` (senão `409 ride_not_completed`).
