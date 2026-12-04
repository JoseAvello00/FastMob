# Roadmap: ideias para deixar o FastMob mais completo

Ideias ordenadas por impacto na experiência e na avaliação. Cada uma vira uma
feature do Spec Kit (`/speckit-specify <ideia>`). Esforço: P (até 1 dia),
M (2–3 dias), G (uma semana ou mais).

## Feito

| # | Feature | Spec |
| --- | --- | --- |
| 001 | Em viagem e Avaliação | [specs/001-ride-trip-rating](../specs/001-ride-trip-rating/spec.md) |
| 002 | Design system separado + catálogo para desenvolvedores | [specs/002-design-system-catalog](../specs/002-design-system-catalog/spec.md) |
| 003 | Modo motorista: contas separadas, cadastro do carro, eletropostos com desconto e gamificação | [specs/003-driver-mode](../specs/003-driver-mode/spec.md) |

## 1. Essenciais (o app parece "de verdade")

| Ideia | Por quê | Esforço |
| --- | --- | --- |
| **Sessão salva + splash** | Hoje é preciso entrar toda vez. Guardar o token (`flutter_secure_storage`) e abrir direto na Home. | P |
| **Histórico de corridas** | A API já prevê `GET /rides?status=completed`. Lista com data, destino, preço, CO₂ e a nota dada (`StarRating` somente leitura). | M |
| **Perfil "Meu impacto"** | Total de CO₂ evitado (`total_co2_avoided_grams`), corridas, km elétricos; sair da conta. | M |
| **Lugares salvos** | Casa, Faculdade, Trabalho como atalhos na Home: menos digitação, mais rápido pedir. | P |
| **Localização real** | `geolocator` no lugar de "Meu local" fixo, com tela de permissão bem explicada. | M |
| **Busca de endereços real** | Nominatim (OSM, gratuito) atrás da interface `PlaceSearch` que já existe. | M |
| **Rota pelas ruas + carro andando no mapa** | OSRM público atrás de um `RouteService`; o marcador do motorista anda pela rota durante "a caminho" e "em viagem". | G |
| **Sem internet / erros** | Banner "Sem conexão" e `StateView.error` com "Tentar novamente" em todas as telas que buscam dados. | P |
| **Recuperar senha** | `POST /auth/forgot` já documentado; tela de e-mail + confirmação. | P |

## 2. Diferenciais sustentáveis (o que destaca o FastMob)

| Ideia | Por quê | Esforço |
| --- | --- | --- |
| **Comparativo elétrico × combustão** | Na confirmação: "Você economiza 1,2 kg de CO₂ e o equivalente a X árvores/dia". Torna o CO₂ concreto. | P |
| **Metas e conquistas** | Selos ("10 kg evitados", "1ª corrida de moto elétrica"), meta mensal com barra de progresso. Gamificação leve. | M |
| **EcoPontos** | Pontos por kg de CO₂ evitado, trocáveis por desconto na próxima corrida. | M |
| **Bateria e recarga** | Mostrar a carga do carro no mapa e pontos de recarga de Palmas como camada opcional. | M |
| **Relatório mensal** | Card compartilhável ("Em novembro evitei 6 kg de CO₂ com o FastMob") para redes sociais. | P |

## 3. Experiência e segurança

| Ideia | Por quê | Esforço |
| --- | --- | --- |
| **Compartilhar viagem** | Link com a corrida em andamento para um contato; botão de emergência. | M |
| **Tags rápidas e gorjeta na avaliação** | "Carro limpo", "Direção tranquila", "Silencioso"; gorjeta opcional. Avaliar fica ainda mais rápido. | P |
| **Recibo da corrida** | Tela de recibo e compartilhar como imagem/PDF. | P |
| **Cupom promocional** | Campo na confirmação, com desconto refletido no preço. | P |
| **Agendar corrida** | Escolher data e hora; lembrete local. | M |
| **Notificações** | "Seu motorista chegou", "Corrida concluída" (`flutter_local_notifications`). | M |
| **Onboarding** | 3 telas: frota elétrica, CO₂ visível, como pedir. Só na 1ª abertura. | P |
| **Acessibilidade** | Teste de semântica em todas as telas, fonte grande sem quebrar layout, contraste AA. | P |

## 4. Engenharia e entrega

| Ideia | Por quê | Esforço |
| --- | --- | --- |
| **CI no GitHub Actions** | `dart analyze` + `flutter test` (app, design system, catálogo) a cada push. | P |
| **Catálogo no GitHub Pages** | `flutter build web` do catálogo publicado automaticamente: link fixo para professor e colegas. | P |
| **Ícone, splash e nome do app** | `flutter_launcher_icons` com o raio laranja; nome "FastMob" no Android. | P |
| **Backend simulado de verdade** | `json-server` ou Firebase para corridas, trocando só o `AppServices`. | G |
| **Teste de integração do fluxo** | `integration_test`: login → pedir → em viagem → avaliar, rodando no emulador. | M |
| **Internacionalização** | `intl` + ARB (pt-BR e en) separando todos os textos das telas. | M |

## Sugestão de ordem para a próxima sprint

1. Sessão salva + splash (P)
2. Histórico + Perfil "Meu impacto" (M) — fecha o ciclo do CO₂
3. Lugares salvos + comparativo elétrico × combustão (P + P)
4. CI + catálogo no GitHub Pages (P) — entrega visível para a avaliação
