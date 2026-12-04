# Feature Specification: Modo motorista (contas separadas, carro, eletropostos e gamificação)

**Feature Branch**: `003-driver-mode`

**Created**: 2026-12-04

**Status**: Draft

**Input**: User description: "Criar uma aba de motorista no aplicativo e separar
duas contas, uma de pessoa normal (passageiro) e outra de motorista. A de
motorista tem novas funções: cadastrar carro, gamificação (por exemplo desconto
em postes de energia) e postes de energia fictícios no mapa onde ele pode
passar e ter desconto."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Dois tipos de conta (Priority: P1)

Ao criar a conta, a pessoa escolhe se quer **viajar** (passageiro) ou
**dirigir** (motorista). Ao entrar, o app abre a área certa: passageiro vai para
a Home de pedir corrida; motorista vai para a área do motorista. Há uma conta de
demonstração de cada tipo.

**Why this priority**: sem separar as contas, não existe área do motorista.

**Independent Test**: entrar com a conta de passageiro e ver a Home; sair,
entrar com a conta de motorista e ver a área do motorista.

**Acceptance Scenarios**:

1. **Given** a aba "Criar conta", **When** a pessoa escolhe "Motorista" e
   conclui o cadastro, **Then** o app abre a área do motorista.
2. **Given** a aba "Criar conta", **When** não muda a escolha, **Then** a conta
   é de passageiro (padrão) e abre a Home.
3. **Given** a conta de demonstração do motorista, **When** entra, **Then** vê a
   área do motorista; com a conta da passageira, vê a Home.
4. **Given** qualquer área, **When** toca em "Sair", **Then** volta à tela de
   entrada.

---

### User Story 2 - Cadastrar o carro elétrico (Priority: P1)

O motorista cadastra o veículo: modelo elétrico (de uma lista, que já traz
bateria e autonomia), placa, cor e ano. Sem veículo cadastrado, não consegue
ficar online.

**Why this priority**: todo motorista precisa de um veículo para trabalhar.

**Independent Test**: com a conta nova de motorista, tentar ficar online
(bloqueado), cadastrar o carro e ficar online.

**Acceptance Scenarios**:

1. **Given** a área do motorista sem veículo, **When** tenta ficar online,
   **Then** o app pede para cadastrar o carro.
2. **Given** o formulário, **When** envia com placa inválida, ano fora do
   intervalo ou campos vazios, **Then** vê a mensagem em cada campo.
3. **Given** dados válidos (placa no padrão Mercosul ou antigo), **When**
   salva, **Then** o veículo aparece no perfil com bateria e autonomia.
4. **Given** um veículo cadastrado, **When** edita e salva, **Then** os dados
   novos aparecem.

---

### User Story 3 - Dirigir e receber corridas (Priority: P2)

Online, o motorista recebe ofertas de corrida (passageiro, destino, valor
líquido, distância, CO₂ evitado) e aceita ou recusa. Cada corrida aceita soma
ganhos do dia, pontos verdes e CO₂ evitado, e gasta bateria.

**Why this priority**: é o que gera pontos para a gamificação.

**Independent Test**: ficar online, esperar uma oferta, aceitar e ver ganhos,
pontos e bateria mudarem.

**Acceptance Scenarios**:

1. **Given** online, **When** chega uma oferta, **Then** o app mostra os dados
   e os botões "Aceitar" e "Recusar".
2. **Given** uma oferta, **When** aceita, **Then** os ganhos do dia, as
   corridas do dia, os pontos e o CO₂ sobem, e a bateria cai.
3. **Given** uma oferta, **When** recusa, **Then** ela some e outra pode vir.
4. **Given** bateria abaixo de 15%, **When** tenta ficar online ou aceitar,
   **Then** o app pede para recarregar num eletroposto.
5. **Given** online, **When** fica offline, **Then** para de receber ofertas.

---

### User Story 4 - Eletropostos no mapa com desconto (Priority: P2)

O mapa do motorista mostra **eletropostos fictícios** de Palmas. Cada um tem
preço por kWh e pode ter bônus de parceiro. O motorista abre um eletroposto,
"chega" nele (check-in simulado), vê o desconto do seu nível e recarrega
escolhendo quantos kWh, pagando menos e ganhando pontos.

**Why this priority**: é o benefício concreto da gamificação pedido pelo
usuário.

**Independent Test**: abrir um eletroposto, fazer check-in, recarregar 20 kWh e
ver o preço com desconto, a bateria subir e os pontos aumentarem.

**Acceptance Scenarios**:

1. **Given** a área do motorista, **When** abre o mapa ou a lista de
   eletropostos, **Then** vê todos os postos com nome, distância, preço e
   desconto.
2. **Given** um eletroposto, **When** ainda não fez check-in, **Then** não pode
   recarregar e vê o botão "Cheguei ao eletroposto".
3. **Given** o check-in feito, **When** escolhe os kWh, **Then** vê preço cheio,
   desconto e preço final.
4. **Given** a recarga confirmada, **When** termina, **Then** vê o recibo
   (kWh, valor economizado, pontos ganhos) e a bateria sobe (no máximo 100%).
5. **Given** a bateria cheia, **When** tenta recarregar, **Then** o app avisa.

---

### User Story 5 - Gamificação: nível, missões e conquistas (Priority: P3)

O motorista acumula **pontos verdes** e sobe de nível (Bronze, Prata, Ouro,
Diamante). Quanto maior o nível, maior o desconto nos eletropostos. Há missões
com recompensa e conquistas (selos).

**Why this priority**: dá motivação contínua; depende das histórias 3 e 4.

**Independent Test**: completar a missão "Faça 3 corridas" e ver o bônus e a
barra do nível subirem.

**Acceptance Scenarios**:

1. **Given** a aba "Conquistas", **When** abre, **Then** vê nível, pontos,
   quanto falta para o próximo nível e o desconto atual.
2. **Given** uma missão, **When** atinge a meta, **Then** recebe o bônus uma
   única vez e a missão aparece como concluída.
3. **Given** um nível novo, **When** os pontos passam o limite, **Then** o
   desconto nos eletropostos aumenta.
4. **Given** as conquistas, **When** a condição é atingida, **Then** o selo
   aparece desbloqueado.

### Edge Cases

- Ficar online sem veículo ou com bateria baixa: bloqueado com mensagem.
- Recarregar sem check-in, com 0 kWh ou com a bateria cheia: bloqueado.
- Recarga maior que o espaço livre na bateria: o app limita ao que cabe.
- Bônus de missão nunca é pago duas vezes.
- Desconto total nunca passa de 40%.
- E-mail já usado no cadastro (qualquer tipo de conta): erro no campo e-mail.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: O cadastro MUST permitir escolher o tipo de conta: Passageiro
  (padrão) ou Motorista.
- **FR-002**: Após entrar ou criar conta, o app MUST abrir a área do tipo da
  conta.
- **FR-003**: MUST existir uma conta de demonstração de passageiro e outra de
  motorista.
- **FR-004**: A área do motorista MUST ter as abas Dirigir, Eletropostos,
  Conquistas e Veículo, e a opção de sair.
- **FR-005**: O motorista MUST poder cadastrar e editar o veículo (modelo
  elétrico de uma lista, placa, cor, ano) com validação por campo.
- **FR-006**: Ficar online MUST exigir veículo cadastrado e bateria ≥ 15%.
- **FR-007**: Online, o app MUST apresentar ofertas de corrida para aceitar ou
  recusar.
- **FR-008**: Aceitar MUST somar ganhos (parte do motorista), corridas, pontos e
  CO₂, e descontar bateria.
- **FR-009**: O mapa MUST mostrar eletropostos fictícios de Palmas; a lista MUST
  ordenar por distância.
- **FR-010**: Recarregar MUST exigir check-in no eletroposto, quantidade > 0 e
  espaço na bateria.
- **FR-011**: O preço da recarga MUST aplicar o desconto do nível somado ao
  bônus do posto, limitado a 40%.
- **FR-012**: A recarga MUST mostrar recibo, subir a bateria e dar pontos.
- **FR-013**: O app MUST mostrar nível, progresso, missões (com bônus pago uma
  vez) e conquistas.
- **FR-014**: Tudo MUST funcionar sem backend (simulado), com o contrato da API
  documentado.

### Key Entities

- **Conta**: nome, token e **tipo** (passageiro ou motorista).
- **Veículo**: modelo elétrico (bateria em kWh, autonomia), placa, cor, ano.
- **Perfil do motorista**: veículo, bateria, online, pontos, ganhos e corridas
  do dia, total de corridas, recargas, CO₂ evitado, missões pagas, check-in.
- **Oferta de corrida**: passageiro, destino, valor líquido, distância, CO₂.
- **Eletroposto**: nome, endereço, posição, preço por kWh, bônus de parceiro,
  conector.
- **Nível**: nome, pontos mínimos, desconto.
- **Missão** e **Conquista**: meta, progresso, recompensa / selo.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Com a conta de demonstração do motorista, chega-se à área do
  motorista em até 2 toques após digitar e-mail e senha.
- **SC-002**: Cadastrar o carro leva menos de 1 minuto.
- **SC-003**: Uma recarga com desconto (abrir posto, check-in, escolher kWh,
  confirmar) leva no máximo 4 toques.
- **SC-004**: 100% das recargas mostram o valor economizado.
- **SC-005**: Nenhum bônus de missão é pago duas vezes.

## Assumptions

- Contas, ofertas, eletropostos e recargas são simulados; não há pagamento real.
- A posição do motorista começa em "Meu local" (104 Sul); o check-in simula a
  chegada ao posto.
- O motorista fica com 80% do valor da corrida.
- O passageiro não vê os eletropostos; eles são do modo motorista.
- Pontos e níveis valem só nesta sessão do app (sem persistência).
