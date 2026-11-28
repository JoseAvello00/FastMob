# Catálogo do FastMob Design System

Documentação viva do pacote `fastmob_design_system`, para desenvolvedores.
Tudo o que aparece é o componente real, rodando.

```sh
flutter run -d chrome      # navegador (recomendado)
flutter run                # celular ou emulador
flutter test               # abre todas as páginas e confere a cobertura
flutter build web          # site estático em build/web
```

## O que tem

- **Começar**: instalação, tema, regras de ouro, estrutura do pacote e como
  criar um componente.
- **Fundamentos**: cores das duas paletas com nome, hexadecimal (toque para
  copiar) e onde ler no código; tipografia; espaçamento e raios; movimento.
- **Componentes**: uma página por componente com exemplo ao vivo, playground,
  propriedades, código para copiar, orientações e acessibilidade.
- **Padrões**: telas de entrada, escolha da corrida e avaliação montadas só
  com peças do design system.

Menu fixo em telas largas (≥ 900 px) e gaveta no celular, com busca. Botão no
topo alterna tema do sistema, claro e escuro.

## Estrutura

```text
lib/
  main.dart                    CatalogApp
  catalog/
    shell.dart                 layout responsivo, menu e busca
    registry.dart              todas as entradas do menu
    component_doc.dart         modelo ComponentDoc / PropDoc
    component_page.dart        página padrão de componente
    doc_widgets.dart           DocPage, DemoBox, CodeBlock, PropsTable, Guidelines
    theme_mode.dart            troca de tema
  pages/
    getting_started_page.dart
    foundations/               colors, typography, spacing, motion
    components/                actions, inputs, ride, brand, structure (ComponentDoc)
    patterns_page.dart
test/catalog_test.dart
```

## Documentar um componente novo

Adicione um `ComponentDoc` na lista do grupo certo em `lib/pages/components/`.
O registro monta o menu e a página sozinho. O teste
`every exported component has a catalog page` compara os exports de
`../lib/fastmob_design_system.dart` com os `ComponentDoc.source` e falha se
algum faltar.
