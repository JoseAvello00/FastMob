# Feature Specification: Em viagem e Avaliação

**Feature Branch**: `001-ride-trip-rating`

**Created**: 2026-11-27

**Status**: Draft

**Input**: User description: "Completar o fluxo da corrida: depois que o motorista
é encontrado, o passageiro acompanha o motorista chegando, a viagem em andamento
até o destino e, ao chegar, avalia o motorista e vê o CO₂ que evitou (próximo
passo 2 do HANDOFF: status in_progress → completed)."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Acompanhar a viagem até o destino (Priority: P1)

Depois que o motorista aceita, o passageiro vê o motorista a caminho. Quando o
motorista chega e a viagem começa, a tela passa a mostrar "Em viagem": destino,
tempo restante até chegar, dados do motorista e do veículo elétrico e o CO₂ que
a corrida está evitando. Quando o carro chega ao destino, o app avisa que a
corrida foi concluída.

**Why this priority**: hoje o fluxo termina em "Motorista a caminho" e nunca
avança. Sem esta etapa a corrida não tem fim, e nenhuma das outras histórias
existe.

**Independent Test**: pedir uma corrida no app sem backend e, sem tocar em nada,
ver a tela mudar de "Motorista a caminho" para "Em viagem" e depois para
"Concluída".

**Acceptance Scenarios**:

1. **Given** um motorista foi encontrado e está a caminho, **When** ele chega
   ao local de partida e a viagem começa, **Then** o app mostra a tela
   "Em viagem" com destino, tempo restante, motorista, veículo e CO₂ evitado.
2. **Given** a viagem está em andamento, **When** o tempo restante muda,
   **Then** o app mostra o novo tempo restante.
3. **Given** a viagem está em andamento, **When** o veículo chega ao destino,
   **Then** o app sai da tela "Em viagem" e abre a tela de avaliação.
4. **Given** a viagem está em andamento, **When** o passageiro tenta voltar,
   **Then** o app não sai da tela (a corrida não pode ficar sem
   acompanhamento) e não oferece cancelar.

---

### User Story 2 - Avaliar o motorista (Priority: P2)

Ao fim da corrida, o passageiro vê um resumo (valor pago, forma de pagamento,
CO₂ evitado) e dá de 1 a 5 estrelas ao motorista, com um comentário opcional.
Ele também pode pular a avaliação. Nos dois casos, volta à Home.

**Why this priority**: fecha o ciclo da corrida e coleta a nota do motorista,
mas a corrida já termina corretamente sem ela (História 1).

**Independent Test**: com uma corrida concluída, escolher 4 estrelas, escrever
um comentário, enviar e ver a Home; repetir pulando a avaliação.

**Acceptance Scenarios**:

1. **Given** a corrida foi concluída, **When** a tela de avaliação abre,
   **Then** ela mostra o nome do motorista, o valor pago, a forma de pagamento
   e o CO₂ evitado.
2. **Given** nenhuma estrela foi escolhida, **When** o passageiro olha o botão
   "Enviar avaliação", **Then** o botão está desabilitado.
3. **Given** o passageiro escolheu de 1 a 5 estrelas (com ou sem comentário),
   **When** toca em "Enviar avaliação", **Then** a avaliação é enviada e o app
   volta à Home.
4. **Given** o envio falhou, **When** o erro chega, **Then** o app mostra a
   mensagem de erro, mantém as estrelas e o comentário e permite tentar de
   novo.
5. **Given** a tela de avaliação está aberta, **When** o passageiro toca em
   "Pular", **Then** o app volta à Home sem enviar avaliação.

---

### User Story 3 - Ver o impacto na volta à Home (Priority: P3)

Ao voltar à Home depois de uma corrida concluída, o passageiro vê por alguns
segundos uma confirmação com o CO₂ que acabou de evitar (ex.: "Corrida
concluída · 1,2 kg de CO₂ evitados").

**Why this priority**: reforça o diferencial sustentável, mas é só um
complemento visual.

**Independent Test**: concluir uma corrida (avaliando ou pulando) e ver a
mensagem com o CO₂ evitado na Home.

**Acceptance Scenarios**:

1. **Given** a corrida foi concluída, **When** o passageiro volta à Home,
   **Then** aparece uma mensagem com o CO₂ evitado nessa corrida.
2. **Given** o passageiro abriu a Home por outro caminho (login, cancelamento),
   **When** a Home aparece, **Then** essa mensagem não aparece.

---

### Edge Cases

- A consulta do status falha durante a viagem: o app mantém a última
  informação, mostra um aviso discreto e continua tentando.
- A viagem termina enquanto o passageiro está na tela do motorista a caminho
  (pula direto de "a caminho" para "concluída"): o app abre a avaliação.
- O passageiro toca em "Enviar avaliação" duas vezes seguidas: só uma avaliação
  é enviada.
- Comentário muito longo: limitado a 280 caracteres, com contador.
- O servidor responde que a corrida ainda não foi concluída ao avaliar: o app
  mostra o erro e permite pular.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: O app MUST continuar acompanhando o status da corrida depois que
  o motorista é encontrado, até a corrida ser concluída ou cancelada.
- **FR-002**: Com o motorista a caminho, o app MUST mostrar o tempo para ele
  chegar e MUST manter a opção de cancelar a corrida.
- **FR-003**: Quando a viagem começa, o app MUST mostrar a tela "Em viagem" com
  destino, tempo restante até o destino, motorista, veículo, bateria e CO₂
  evitado.
- **FR-004**: Durante a viagem, o app MUST NOT permitir cancelar a corrida nem
  sair da tela pelo botão voltar.
- **FR-005**: Quando a corrida é concluída, o app MUST abrir a tela de
  avaliação, sem permitir voltar para a viagem.
- **FR-006**: A tela de avaliação MUST mostrar o nome do motorista, o valor
  pago, a forma de pagamento e o CO₂ evitado.
- **FR-007**: O passageiro MUST poder escolher de 1 a 5 estrelas e escrever um
  comentário opcional de até 280 caracteres.
- **FR-008**: O envio MUST ficar desabilitado até uma nota ser escolhida e MUST
  impedir envio duplicado enquanto um envio está em andamento.
- **FR-009**: Se o envio falhar, o app MUST mostrar a mensagem de erro e
  preservar a nota e o comentário.
- **FR-010**: O passageiro MUST poder pular a avaliação.
- **FR-011**: Ao sair da avaliação (enviando ou pulando), o app MUST voltar à
  Home, sem telas anteriores da corrida na pilha.
- **FR-012**: Na volta à Home após uma corrida concluída, o app MUST mostrar
  uma mensagem com o CO₂ evitado nessa corrida.
- **FR-013**: Todo o fluxo MUST funcionar sem backend, com a viagem simulada
  avançando sozinha de "a caminho" para "em viagem" e depois "concluída".
- **FR-014**: A avaliação enviada MUST seguir o contrato já documentado
  (nota obrigatória de 1 a 5 e comentário opcional) e só valer para corridas
  concluídas.

### Key Entities

- **Corrida**: já existe; passa pelos estados procurando → motorista a caminho
  → em viagem → concluída (ou cancelada). Guarda motorista, valor, forma de
  pagamento, CO₂ evitado e tempo restante.
- **Avaliação**: nota de 1 a 5 e comentário opcional (até 280 caracteres),
  ligada a uma corrida concluída.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: No modo sem backend, uma corrida vai do pedido até a tela de
  avaliação sem nenhuma ação do passageiro além de pedir, em menos de 1 minuto.
- **SC-002**: O passageiro avalia o motorista em no máximo 2 toques (estrela +
  enviar) e em menos de 15 segundos.
- **SC-003**: 100% das corridas concluídas terminam na Home com a mensagem de
  CO₂ evitado, avaliando ou pulando.
- **SC-004**: Em nenhum momento da viagem o passageiro consegue sair do
  acompanhamento sem a corrida estar concluída ou cancelada.
- **SC-005**: Nenhuma avaliação é enviada duas vezes para a mesma corrida.

## Assumptions

- "Procurando motorista", "Motorista a caminho" e "Em viagem" são etapas de um
  mesmo acompanhamento: o passageiro fica na mesma tela e o conteúdo muda
  conforme a etapa. A avaliação é uma tela própria.
- Na simulação, o motorista chega e a viagem termina após algumas consultas de
  status (tempos curtos, adequados a uma demonstração).
- O tempo restante vem do próprio status da corrida; não há rastreamento do
  veículo no mapa nesta feature (o mapa continua mostrando origem e destino).
- Pagamento não é processado no app: a tela só mostra o valor e a forma
  escolhida.
- Histórico de corridas e perfil com CO₂ total ficam para uma feature futura.
- A nota do motorista mostrada nas telas não muda após a avaliação.
