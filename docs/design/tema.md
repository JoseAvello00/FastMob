# Tema do app FastMob

## Conceito: mobilidade 100% elétrica

FastMob é um app de mobilidade urbana no estilo 99/Uber, para Palmas (TO),
em que **toda a frota é elétrica**. Esse é o diferencial inovador do projeto:

- **Só veículos elétricos.** As três categorias (Eco, Eco Conforto e Moto
  Elétrica) são elétricas; não existe opção a combustão.
- **Impacto visível.** Antes de pedir, o passageiro vê quanto CO₂ a corrida
  evita (Home e tela de confirmação), e o histórico soma o total.
- **Transparência do veículo.** O cartão do motorista mostra modelo, placa e a
  carga da bateria do carro.
- **Mapa livre.** O mapa usa OpenStreetMap (gratuito, sem chave de API) em vez
  do Google Maps, que é pago.

A identidade visual continua **laranja** (energia, velocidade); o **verde** é
reservado ao que é ecológico (selo “Frota 100% elétrica”, CO₂ evitado,
bateria), para que o tema elétrico tenha uma cor própria sem disputar com a
marca.

## Cores

| Token | Claro | Escuro | Uso |
| --- | --- | --- | --- |
| `primary` | `#E85D04` | `#FF8A3D` | Botões, seleção, rota no mapa |
| `onPrimary` | `#FFFFFF` | `#2B1000` | Texto sobre `primary` |
| `primaryContainer` | `#FFE8D6` | `#5A2A0A` | Item selecionado (categoria, pagamento) |
| `brandStart` → `brandEnd` | `#FF7F1F` → `#D94F00` | `#B84300` → `#7A2A00` | Gradiente do topo das telas de entrada |
| `background` | `#FFF8F3` | `#15110E` | Fundo das telas |
| `surface` | `#FFFFFF` | `#1E1915` | Cartões e painéis |
| `onSurface` | `#1F1A17` | `#F3ECE7` | Texto principal |
| `onSurfaceMuted` | `#6F625A` | `#A89A90` | Texto secundário |
| `outline` | `#E6DAD1` | `#3A312B` | Bordas |
| `success` | `#1E8E5A` | `#4FC38A` | **Elétrico/ecológico**: CO₂ evitado, bateria, selo da frota |
| `info` | `#2F6FDE` | `#7AA7FF` | Motorista a caminho |
| `warning` | `#9A5B00` | `#E8B04A` | Atenção |
| `error` | `#C93B2B` | `#F28B7D` | Erros e cancelamento |
| `star` | `#F5A524` | `#F5B94A` | Estrela de avaliação |

**Contraste.** Texto principal e secundário passam de 5,5:1 no claro. O branco
sobre o laranja do botão tem cerca de 3,5:1: aceitável para rótulos grandes e
em negrito (16 sp, peso 700), mas não para texto corrido. Por isso o laranja é
usado em **preenchimentos e ícones**, nunca como cor de parágrafo.

## Tipografia

Fonte da plataforma (sem dependência externa). Escala em `AppTypography`:
`displayLarge` 40 · `headlineMedium` 28 · `titleLarge` 22 · `titleMedium` 17 ·
`titleSmall` 14 · `bodyLarge` 17 · `bodyMedium` 15 · `bodySmall` 13 ·
`labelLarge` 15 · `labelSmall` 11. Preços usam algarismos tabulares.

## Espaçamento e raios

Grade de 4 pt: `xxs` 2 · `xs` 4 · `sm` 8 · `md` 12 · `lg` 16 · `xl` 24 ·
`xxl` 32 · `xxxl` 48. Raios: `sm` 8 · `md` 12 · `lg` 16 · `xl` 28 · `pill`.

## Componentes

| Grupo | Componentes |
| --- | --- |
| Marca | `FastMobLogo`, `BrandHeader` |
| Ações e campos | `AppButton` (primary/secondary/text), `AppTextField`, `PasswordField` (com medidor de força), `AppSegmentedTabs`, `StarRating` |
| Corrida | `RideOptionCard`, `LocationTile`, `DriverCard` (com bateria), `StatusChip`, `PriceText`, `BottomPanel`, `ImpactCard` |
| Motorista | `LevelProgressCard` (nível, pontos verdes, desconto), `ChargingStationTile` (eletroposto com preço e desconto) |
| Estrutura | `AppScaffold`, `AppAvatar`, `SectionHeader`, `Gap`, `StateView` |

Todos aparecem na galeria: `packages/design_system/example`.

## Mapa

`CityMap` (`lib/shared/map/city_map.dart`) usa o pacote `flutter_map` com os
tiles do OpenStreetMap:

- centrado em Palmas e preso à área de atendimento (a câmera não sai da
  cidade);
- origem em laranja (com anel pulsante enquanto procura motorista), destino
  com bandeira e linha reta entre os dois (a rota pelas ruas fica para uma
  próxima versão);
- atribuição “© OpenStreetMap” sempre visível, como pede a licença dos dados.

Os lugares de Palmas (`lib/shared/places/palmas_places.dart`) têm coordenadas
aproximadas; confira em openstreetmap.org antes de apresentar.

## Telas

| # | Tela | Estado | Componentes principais |
| --- | --- | --- | --- |
| 1 | Entrar (aba) | **Implementada** | `BrandHeader`, `AppSegmentedTabs`, `AppTextField`, `PasswordField`, `AppButton` |
| 2 | Criar conta (aba) | **Implementada** | Escolha "Quero viajar / Quero dirigir" (`SegmentedButton`), `AppTextField` (com máscara de celular), `PasswordField` com força, aceite dos termos |
| 3 | Home: destino | **Implementada** | `CityMap`, `BottomPanel`, `AppTextField`, `LocationTile`, `StatusChip` |
| 4 | Home: escolher categoria | **Implementada** | `RideOptionCard`, CO₂ evitado, `AppButton` |
| 5 | Confirmar corrida | **Implementada** | `CityMap`, `LocationTile`, `PriceText`, `ImpactCard`, `SegmentedButton` (pagamento) |
| 6 | Procurando motorista | **Implementada** | `CityMap` pulsante, `StatusChip`, barra de progresso |
| 7 | Motorista a caminho | **Implementada** (painel da tela 6) | `DriverCard` com bateria, `ImpactCard` |
| 8 | Em viagem | **Implementada** (painel da tela 6, sem cancelar) | `StatusChip` com tempo restante, `LocationTile`, `DriverCard`, `ImpactCard` |
| 9 | Avaliação | **Implementada** | `AppAvatar`, `StarRating`, `AppTextField` (comentário até 280), `PriceText`, `ImpactCard`, `AppButton`; volta à Home com aviso do CO₂ evitado |
| 10 | Histórico | Prototipar | `LocationTile`, `PriceText`, total de CO₂ |
| 11 | Perfil | Prototipar | `AppAvatar`, `ImpactCard` com o total evitado |
| 12 | Motorista: Dirigir | **Implementada** | `CityMap` com eletropostos (pinos verdes), `StatusChip` online/offline, bateria, ganhos do dia, oferta com `LocationTile` e Aceitar/Recusar |
| 13 | Motorista: Eletropostos | **Implementada** | `CityMap`, `ChargingStationTile` por distância, desconto do nível |
| 14 | Eletroposto | **Implementada** | Mapa do posto, desconto (nível + parceiro), check-in, `Slider` de kWh, total com desconto, recibo (`ImpactCard`) |
| 15 | Motorista: Conquistas | **Implementada** | `LevelProgressCard`, missões com barra de progresso, selos, regras dos pontos, tabela de níveis |
| 16 | Motorista: Veículo | **Implementada** | `AppAvatar`, cartão do carro (placa, bateria, autonomia), números, Sair |
| 17 | Cadastrar carro | **Implementada** | `DropdownButtonFormField` de modelos elétricos, placa Mercosul, cor, ano, `StatusChip` de bateria/autonomia |

Cada cena segue o mesmo molde: `<cena>_view.dart`, `<cena>_view_model.dart`,
`<cena>_factory.dart`, `<cena>_coordinator.dart` e um serviço injetado por
interface (como `ServerLogin`).
