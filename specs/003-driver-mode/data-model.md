# Data Model: Modo motorista

## UserRole / UserSession

| Campo | Tipo | Regra |
| --- | --- | --- |
| `UserSession.role` | `UserRole` | `passenger` (padrão) ou `driver`; API: `user.role` |

Contas de demonstração (`DefaultServerLogin`, senha `123456`):
`ana@fastmob.dev` → passageira · `carlos@fastmob.dev` → motorista.

## EvModel (catálogo)

| Campo | Tipo | Exemplo |
| --- | --- | --- |
| `id` | `String` | `byd_dolphin_mini` |
| `name` | `String` | `BYD Dolphin Mini` |
| `batteryKwh` | `int` | `38` |
| `rangeKm` | `int` | `280` |
| `isMotorcycle` | `bool` | `false` |

## Vehicle

| Campo | Tipo | Regra |
| --- | --- | --- |
| `model` | `EvModel` | obrigatório, da lista |
| `plate` | `String` | normalizada (maiúsculas, sem hífen); Mercosul `AAA9A99` ou antiga `AAA9999` |
| `color` | `String` | obrigatório, 2+ letras |
| `year` | `int` | `2015` a ano atual + 1 |

## DriverProfile

| Campo | Tipo | Regra |
| --- | --- | --- |
| `vehicle` | `Vehicle?` | null até cadastrar |
| `batteryPercent` | `int` | 0–100; começa em 64 |
| `isOnline` | `bool` | exige `vehicle != null` e `batteryPercent >= 15` |
| `points` | `int` | pontos verdes, ≥ 0 |
| `ridesToday`, `totalRides` | `int` | |
| `earningsTodayCents` | `int` | centavos |
| `co2AvoidedGrams` | `int` | |
| `recharges` | `int` | recargas feitas |
| `claimedMissions` | `Set<String>` | ids de missões já pagas |
| `checkedInStationId` | `String?` | posto onde está (check-in) |

## RideOffer

`id`, `passengerName`, `destination` (Place), `distanceMeters`,
`driverEarningsCents` (80% do preço), `co2AvoidedGrams`, `batteryCostPercent`.

## ChargingStation (fictícios, `ChargingStations.all`)

| Campo | Tipo | Regra |
| --- | --- | --- |
| `id`, `name`, `address` | `String` | |
| `location` | `LatLng` | perto de lugares conhecidos de Palmas |
| `pricePerKwhCents` | `int` | 189–239 |
| `partnerBonusPercent` | `int` | 0, 5 ou 10 |
| `connector` | `String` | ex.: `CCS2 · 60 kW` |

## Gamificação (regras puras, `gamification.dart`)

### Níveis

| Nível | Pontos mínimos | Desconto |
| --- | --- | --- |
| Bronze | 0 | 5% |
| Prata | 500 | 10% |
| Ouro | 1500 | 15% |
| Diamante | 3000 | 20% |

Desconto no posto = nível + bônus do posto, **máximo 40%**.
Preço = `kWh × preço/kWh × (100 − desconto) / 100`, arredondado ao centavo.

### Pontos

| Ação | Pontos |
| --- | --- |
| Corrida concluída | 40 + 1 a cada 50 g de CO₂ evitado |
| Recarga em eletroposto | 30 + 5 por kWh / 10 (arredondado para baixo) |
| Missão concluída | bônus da missão (uma vez) |

### Missões

| id | Missão | Meta | Bônus |
| --- | --- | --- | --- |
| `rides_3` | Faça 3 corridas hoje | `ridesToday ≥ 3` | 100 |
| `recharge_1` | Recarregue em um eletroposto | `recharges ≥ 1` | 80 |
| `co2_2kg` | Evite 2 kg de CO₂ | `co2AvoidedGrams ≥ 2000` | 120 |

### Conquistas

| id | Selo | Condição |
| --- | --- | --- |
| `first_ride` | Primeira corrida | `totalRides ≥ 1` |
| `eco_10kg` | Eco 10 kg | `co2AvoidedGrams ≥ 10000` |
| `recharge_5` | Rei da recarga | `recharges ≥ 5` |
| `gold` | Nível Ouro | `points ≥ 1500` |

### Bateria

Corrida gasta `batteryCostPercent` (2–6%). Recarga sobe
`kWh / bateria do modelo × 100`, limitada a 100%; o app limita os kWh ao
espaço livre.
