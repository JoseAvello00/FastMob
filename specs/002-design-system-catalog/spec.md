# Feature Specification: Design system separado e catálogo para desenvolvedores

**Feature Branch**: `002-design-system-catalog`

**Created**: 2026-11-27

**Status**: Draft

**Input**: User description: "Outra atividade pede um design system separado:
faça um lugar para desenvolvedores mostrando todo o design system."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Design system independente (Priority: P1)

Um desenvolvedor abre só a pasta do design system, baixa as dependências e roda
os testes, sem precisar do app FastMob. Tudo compila e não há código de outro
projeto misturado.

**Why this priority**: a atividade exige o design system separado; sem isso o
catálogo não tem base confiável.

**Independent Test**: na pasta do design system, rodar a análise e os testes:
zero erros e todos os testes passam.

**Acceptance Scenarios**:

1. **Given** apenas a pasta do design system, **When** o desenvolvedor roda a
   análise, **Then** não há erros.
2. **Given** a mesma pasta, **When** roda os testes, **Then** todos passam.
3. **Given** o código do design system, **When** alguém procura restos do app
   antigo ("carteira"), **Then** não encontra nada.

---

### User Story 2 - Catálogo navegável para desenvolvedores (Priority: P1)

O desenvolvedor abre o catálogo no navegador e encontra, em um só lugar:
como começar a usar o design system, os fundamentos (cores, tipografia,
espaçamento, raios, movimento) e uma página para cada componente, com exemplo
ao vivo, variações, tabela de propriedades, código pronto para copiar e
orientações de uso (quando usar e quando não usar).

**Why this priority**: é o "lugar para desenvolvedores" pedido; sem ele o design
system não é consultável.

**Independent Test**: abrir o catálogo, navegar por todas as seções pelo menu
e copiar o código de um componente.

**Acceptance Scenarios**:

1. **Given** o catálogo aberto, **When** o desenvolvedor olha o menu, **Then**
   vê as seções Começar, Fundamentos, Componentes e Padrões, e cada componente
   público aparece listado.
2. **Given** a página de um componente, **When** ela abre, **Then** mostra
   descrição, exemplo ao vivo, propriedades (nome, tipo, padrão, descrição) e
   um trecho de código.
3. **Given** um trecho de código, **When** o desenvolvedor toca em "Copiar",
   **Then** o código vai para a área de transferência e aparece uma confirmação.
4. **Given** a página de cores, **When** ela abre, **Then** mostra cada token
   com nome e valor hexadecimal nos temas claro e escuro.
5. **Given** qualquer página, **When** o desenvolvedor troca o tema
   (claro/escuro), **Then** os exemplos se atualizam.

---

### User Story 3 - Experimentar variações (Priority: P2)

Nos componentes com variações (botão, chip de status, estrelas, campo de
texto, cartão de categoria), o desenvolvedor liga e desliga opções
(variante, carregando, desabilitado, ícone, tom) e vê o resultado na hora.

**Why this priority**: acelera a escolha da variação certa, mas o catálogo já
é útil sem isso.

**Independent Test**: na página do botão, ligar "carregando" e ver o spinner;
trocar para "secundário" e ver o contorno.

**Acceptance Scenarios**:

1. **Given** a página do botão, **When** o desenvolvedor escolhe outra variante
   ou liga "carregando", **Then** o exemplo muda na hora.

---

### User Story 4 - Padrões de composição (Priority: P3)

O desenvolvedor vê exemplos de telas montadas só com componentes do design
system (formulário de entrada, escolha de corrida, avaliação), para reproduzir
o padrão do app.

**Why this priority**: complementa a documentação dos componentes isolados.

**Independent Test**: abrir "Padrões" e ver as três composições.

### Edge Cases

- Tela estreita (celular): o menu vira gaveta lateral; em tela larga fica fixo.
- Busca no menu sem resultado: mostra "Nenhum item encontrado".
- Um componente novo no design system sem página no catálogo deve ser
  percebido por um teste.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: O design system MUST compilar e passar nos testes de forma
  independente do app.
- **FR-002**: Todo código morto do projeto antigo MUST ser removido do design
  system e do app.
- **FR-003**: O catálogo MUST rodar no navegador e em celular.
- **FR-004**: O catálogo MUST ter as seções Começar, Fundamentos, Componentes
  e Padrões.
- **FR-005**: Cada componente público MUST ter uma página com descrição,
  exemplo ao vivo, propriedades, código copiável e orientações de uso.
- **FR-006**: A página de cores MUST mostrar todos os tokens das duas paletas
  com nome e valor.
- **FR-007**: O catálogo MUST permitir alternar tema claro, escuro e do sistema.
- **FR-008**: O menu MUST permitir buscar por nome.
- **FR-009**: Um teste MUST abrir todas as páginas do catálogo sem erro.
- **FR-010**: A documentação escrita do pacote MUST explicar instalação, uso do
  tema, regras e lista de componentes.

### Key Entities

- **Token**: valor nomeado (cor, tamanho, raio, duração) usado pelos
  componentes.
- **Componente**: peça de interface pública do design system, com propriedades.
- **Página do catálogo**: documentação navegável de um token, componente ou
  padrão.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 100% dos componentes públicos têm página no catálogo.
- **SC-002**: Um desenvolvedor novo encontra o código de qualquer componente
  em até 3 toques ou cliques a partir da abertura.
- **SC-003**: A pasta do design system tem 0 erros de análise e 100% dos testes
  passando.
- **SC-004**: Todas as páginas funcionam em tela de celular (360 px de largura)
  e de computador.

## Assumptions

- O catálogo substitui a galeria atual (mesma pasta de exemplo do pacote).
- O idioma do catálogo é português; código e nomes de API ficam em inglês.
- Publicar o catálogo na internet (ex.: GitHub Pages) fica fora desta entrega.
