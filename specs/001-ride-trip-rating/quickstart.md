# Quickstart: validar "Em viagem e Avaliação"

## Pré-requisitos

- Flutter estável instalado; na raiz do projeto: `flutter pub get`.
- `lib/main.dart` com `AppServices.mock()` (padrão).

## Testes automatizados

```sh
flutter test                                  # app
cd packages/design_system && flutter test     # design system (StarRating)
dart analyze                                  # flutter analyze falha no caminho com acento
```

Esperado: tudo verde; os testes novos estão em `test/shared/ride_service_test.dart`,
`test/scenes/searching_driver/`, `test/scenes/rate_ride/`,
`test/scenes/home/home_view_test.dart` e
`packages/design_system/test/components/star_rating_test.dart`.

## Roteiro manual (Chrome)

`flutter run -d chrome`, entrar com `ana@fastmob.dev` / `123456`.

1. Escolher um destino e uma categoria → "Continuar" → "Confirmar".
2. Esperar sem tocar: "Procurando motorista" → "Motorista a caminho · N min"
   (botão "Cancelar corrida" visível) → "Em viagem · N min" (sem botão de
   cancelar; voltar não sai da tela). Total ≈ 20 s (SC-001).
3. Ao concluir abre "Avaliar corrida" com motorista, valor, pagamento e CO₂.
   "Enviar avaliação" desabilitado até escolher uma estrela.
4. Tocar 4 estrelas, escrever um comentário (contador N/280), enviar → Home
   com "Corrida concluída · X de CO₂ evitados".
5. Repetir e tocar "Pular" → Home com a mesma mensagem.
6. Cancelar durante "a caminho" → Home **sem** a mensagem.

Contratos: [ride_service.md](contracts/ride_service.md), [ui.md](contracts/ui.md).
Modelo: [data-model.md](data-model.md).
