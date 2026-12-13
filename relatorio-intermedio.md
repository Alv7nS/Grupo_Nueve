# Nuevé ReWare — Relatório Final (3.ª Entrega)

**Plataforma Inteligente de Upcycling Têxtil e Comércio de Moda Sustentável**

## 1. Identificação

| | |
|---|---|
| **Universidade** | Universidade Europeia — IADE |
| **Faculdade** | Faculdade de Design, Tecnologia e Comunicação (IADE) |
| **Curso** | Licenciatura em Engenharia Informática — 3.º Semestre (2026/2027) |
| **Projeto** | Nuevé ReWare — Grupo G03 (Nuevé) |
| **Repositório** | https://github.com/Alv7nS/Grupo_Nueve |
| **Entrega** | 3.ª entrega — 11.12.2026 |

| Elemento do grupo | N.º |
|---|---|
| Alvin Alexandre Sacramento Dias dos Santos | 20251280 |
| Eurica Nelma Brado Costa | 20251534 |
| Cristiane Idalécia Neto Paciência | 20252623 |
| Wesley Tiago Simão Chipango | 20251556 |

**Palavras-chave:** upcycling têxtil, moda sustentável, economia circular, aplicação móvel, Flutter, REST API, MySQL, QR Code.

---

## 2. Contribuição de cada elemento (%)

Cada tarefa soma 100%.

| Tarefa principal | Alvin | Eurica | Cristiane | Wesley |
|---|---|---|---|---|
| Base de dados (ER, create, populate, queries) | 25% | 25% | 25% | 25% |
| Servidor Node.js e documentação REST | 25% | 25% | 25% | 25% |
| App Flutter | 25% | 25% | 25% | 25% |
| Mockups Figma e usabilidade | 25% | 25% | 25% | 25% |
| Método numérico e estatística (Matemática Discreta) | 25% | 25% | 25% | 25% |
| Relatórios e memória descritiva | 25% | 25% | 25% | 25% |
| Testes | 25% | 25% | 25% | 25% |
| Poster, vídeo e apresentação | 25% | 25% | 25% | 25% |
| Gestão do projeto (GitHub e GitHub Projects) | 25% | 25% | 25% | 25% |

---

## 3. Descrição da app e problema

O Nuevé ReWare é uma aplicação móvel de economia circular no setor têxtil. O doador submete fotografias e detalhes de uma peça sem uso. A equipa avalia-a, o doador entrega-a num ponto de recolha (ou por correio) e os tecidos recuperados dão origem a peças novas e exclusivas, vendidas no catálogo da app.

**Problema a resolver:**
1. **Desperdício têxtil:** muita roupa em bom estado ou com tecido aproveitável acaba em aterro por falta de canais simples de reaproveitamento.
2. **Custo das matérias-primas sustentáveis:** as marcas ecológicas pagam caro por tecidos reciclados ou orgânicos.
3. **Falta de peças exclusivas e sustentáveis a preços acessíveis:** os consumidores conscientes encontram pouca oferta transparente.

---

## 4. Objetivos e motivação

**Objetivos:**
- Desenvolver uma app móvel multiplataforma (Flutter/Dart) para doar e comprar vestuário sustentável.
- Implementar um servidor Node.js com arquitetura REST para gerir utilizadores, doações e catálogo.
- Modelar uma base de dados relacional em MySQL com artigos, estados das doações e histórico de pontos.
- Reduzir o custo de matéria-prima através do reaproveitamento de tecidos doados.
- Cumprir o RGPD no tratamento de dados pessoais.

**Motivação:** aplicar de forma integrada o que aprendemos em Programação de Dispositivos Móveis, Bases de Dados, Redes e Comunicação de Dados, Interfaces e Usabilidade e Matemática Discreta, num produto que promove o consumo sustentável.

---

## 5. Público-alvo

1. **Doadores:** pessoas de todas as idades com roupa sem uso em casa que procuram uma solução ecológica e conveniente.
2. **Compradores de moda sustentável:** adultos (18–45 anos) que valorizam design único, produção ética e menor impacto ambiental.
3. **Gestores e artesãos da marca:** equipa que avalia as doações, gere os tecidos recebidos e publica as novas peças.

---

## 6. Pesquisa de mercado

| Aplicação | Pontos fortes | Limitações | Diferencial do Nuevé ReWare |
|---|---|---|---|
| Vinted / OLX | Muitos utilizadores; venda direta fácil | Não resolve a roupa estragada nem tem transformação | Aceita peças para desconstrução e cria peças novas |
| Too Good To Go | Bom modelo de economia circular | Só no setor alimentar | Aplica a lógica de resgate à moda |
| Humana / contentores têxteis | Recolha em pontos físicos | O doador não sabe o destino da peça | Rastreabilidade: a app mostra as peças criadas com o tecido doado |

---

## 7. Solução implementada

### i. Descrição genérica

A app Flutter comunica por HTTP/JSON com um servidor Node.js/Express, que acede a uma base de dados MySQL. O doador submete peças, acompanha o estado e acumula pontos; o gestor avalia as doações e valida entregas; o catálogo mostra as peças novas e a história do lote de que vieram.

**Funcionalidades:** login e registo, doação de peças, acompanhamento de estados, mapa de pontos de recolha, catálogo com filtros, carrinho, pontos e área de gestão. O QR Code está em simulação e a câmara não foi implementada.

### ii. Enquadramento nas unidades curriculares

| UC | O que foi feito |
|---|---|
| Programação de Dispositivos Móveis | App Flutter/Dart com navegação, estado e consumo da API; servidor Node.js em MVC; mapa com pontos de recolha (OpenStreetMap); Git. |
| Bases de Dados | Modelo ER; `create.sql` (10 tabelas, 3 views, 1 stored procedure, índices); `populate.sql`; `queries.sql` (19 consultas) |
| Redes e Comunicação de Dados | Arquitetura cliente-servidor; API REST com JSON sobre HTTP. Em paralelo, projeto da rede da empresa Nuevé no Cisco Packet Tracer (relatório próprio da UC). |
| Interfaces e Usabilidade | Personas, mockups e design system no Figma. |
| Matemática Discreta | [PREENCHER: método numérico escolhido, onde é usado na app e análise estatística] |

### iii. Requisitos técnicos finais

| ID | Requisito | Estado final |
|---|---|---|
| RF01 | Registo e autenticação | Parcial: registo e login com bcrypt; sem token JWT |
| RF02 | Captura e envio de imagens pela câmara | Não feito: a app usa imagens de exemplo |
| RF03 | Catálogo com filtros | Feito (pesquisa e filtros na app) |
| RF04 | Gerar e ler QR Codes | Parcial: QR e leitura simulados |
| RF05 | Pontos por doação | Feito (120 pontos ao passar a `entregue`) |
| RNF01 | API com resposta inferior a 2 s | [PREENCHER: resultado das medições] |
| RNF02 | RGPD e hash de passwords | Feito (consentimento obrigatório; bcrypt) |
| RNF03 | Material Design | Feito |
| RNF04 | Android e iOS | [PREENCHER: dispositivos testados] |

### iv. Arquitetura da solução

```
App Flutter (Dart)  ──HTTP/JSON──►  Servidor Node.js + Express  ──mysql2──►  MySQL
 models / services / screens         routes / controllers / models           nuevereware
```

Arquitetura MVC e REST nos dois lados: no servidor, `routes/` (rotas), `controllers/` (validação e resposta) e `models/` (acesso à BD); na app, `models/`, `services/` (cliente da API) e `screens/` (interface).

### v. Tecnologias utilizadas

Figma (design); Flutter/Dart, `http`, `flutter_map` com OpenStreetMap (app); Node.js, Express, mysql2, bcrypt (servidor); MySQL 8 (BD); Git, GitHub e GitHub Projects (gestão).

### vi a xi. Documentação técnica

| Item | Onde está |
|---|---|
| Casos de utilização | Anexo B |
| Diagrama de classes | Anexo C |
| Modelo ER | Anexo D |
| Dicionário de Dados | Anexo E |
| Guia de Dados | Anexo F |
| Documentação REST | Anexo G e https://github.com/Alv7nS/Grupo_Nueve/blob/main/nuevereware/API_CONTRATO.md |
| Manual do utilizador | https://github.com/Alv7nS/Grupo_Nueve/blob/main/Documentos/manual-utilizador.md |

---

## 8. Planeamento e calendarização final

**Gantt (semanas 1 a 14):** [PREENCHER: Gantt final, com o que foi feito em cada semana.]

**Distribuição de tarefas:** ver o quadro da secção 2.

---

## 9. Auto-avaliação

Comparação com a proposta inicial.

| Previsto na proposta | Resultado | Motivo / comentário |
|---|---|---|
| App Flutter para doar e comprar | Feito | Ecrãs de login, doações, catálogo com filtros, carrinho, perfil, pontos e área de gestão, ligados à API |
| Servidor Node.js com REST | Feito | 7 endpoints em arquitetura MVC. Sem token JWT nem proteção das rotas de gestor |
| Base de dados MySQL | Feito | Mais completa do que o previsto: views, stored procedure, lotes e envio por correio |
| Câmara para fotografar as peças | Não feito | A app usa imagens de exemplo. Demos prioridade ao fluxo principal de doação e catálogo |
| QR Code para validar entregas | Parcial | Os ecrãs existem, mas o QR e a leitura são simulados |
| Mapas e localização | Feito, com OpenStreetMap | Alterámos de Google Maps para OpenStreetMap por ser gratuito e não exigir chave de API |
| Notificações push | Não feito | Existe o ecrã de notificações na app, sem envio real |
| Pedidos de compra na BD | Não feito | O carrinho existe só na app. O foco foi a doação e a rastreabilidade das peças |
| Método numérico (Matemática Discreta) | [PREENCHER: qual método e onde é usado] | |
| Testes de usabilidade | [PREENCHER: quantos utilizadores e resultados] | |

**Trabalho feito a mais ou alterado:** Acrescentámos funcionalidades que não estavam na proposta: lotes de produção com a história de cada peça (rastreabilidade do tecido ao produto), envio de doações por correio, histórico de pontos e views na base de dados. Alterámos os mapas de Google Maps para OpenStreetMap.

**Lições aprendidas:** Aprendemos a organizar o trabalho em módulos (MVC) e a ligar app, servidor e base de dados. Percebemos que é melhor fechar primeiro o fluxo principal e só depois acrescentar funcionalidades extra. Também vimos a importância de definir cedo o contrato da API entre quem faz a app e quem faz o servidor.

---

## 10. Bibliografia

- BOCOUP. *Documenting Your API*. https://bocoup.com/blog/documenting-your-api
- FLUTTER DOCS. *Flutter Documentation*. https://docs.flutter.dev/
- MYSQL. *MySQL 8.0 Reference Manual*. Oracle, 2026. https://dev.mysql.com/doc/
- PRESSMAN, Roger S. *Engenharia de Software: Uma Abordagem Profissional*. 8.ª ed. McGraw-Hill, 2016.

---

## Anexo A — Personas

### Persona 1 — Doador: Marta Oliveira

| | |
|---|---|
| **Idade / Profissão** | 34 anos, gestora de projeto |
| **Contexto** | Vive em Lisboa, tem roupa em bom estado que já não usa e não gosta de a deitar fora |
| **Utilização do telemóvel** | Android, usa a app no dia a dia, tira muitas fotografias |
| **Objetivos** | Dar utilidade à roupa de forma simples; saber o destino final das peças; ganhar pontos |
| **Frustrações** | Contentores sem transparência; o Vinted exige tempo e peças "vendáveis" |
| **Citação** | "Quero que a minha roupa tenha uma segunda vida, mas sem perder tempo." |

### Persona 2 — Comprador: Rui Santos

| | |
|---|---|
| **Idade / Profissão** | 26 anos, designer gráfico |
| **Contexto** | Compra online, valoriza peças únicas e produção ética |
| **Utilização do telemóvel** | iPhone, compra várias vezes por mês por app |
| **Objetivos** | Encontrar peças exclusivas e sustentáveis a preço acessível; filtrar por tamanho, categoria e preço |
| **Frustrações** | Pouca oferta transparente; "greenwashing" |
| **Citação** | "Quero vestir algo que ninguém tem e que tenha uma história." |

### Persona 3 — Gestor/Artesão: Inês Carvalho

| | |
|---|---|
| **Idade / Profissão** | 41 anos, costureira e responsável de produção da marca |
| **Contexto** | Avalia as doações, gere os tecidos recebidos e publica novas peças |
| **Utilização do telemóvel** | Alterna entre telemóvel e computador |
| **Objetivos** | Triar rapidamente as doações; ver fotografias com qualidade; manter o catálogo organizado |
| **Frustrações** | Fotografias pouco claras; pedidos sem informação sobre o tecido |
| **Citação** | "Preciso de ver depressa se o tecido serve e dar uma resposta clara ao doador." |

> Os nomes são fictícios. Os dados do projeto não são reais, conforme o briefing.

---

## Anexo B — Casos de utilização e guiões de teste (versão final)

### Caso 1 (core): Doar uma peça

- **Ator:** Doador. **Pré-condição:** sessão iniciada.
- **Guião:**
  1. No ecrã inicial, o doador seleciona "Doar peça".
  2. Escolhe a categoria, o tecido, o estado da peça e acrescenta fotografias e observações.
  3. Revê o resumo da doação e confirma.
  4. A app envia `POST /doacoes`; a API grava a doação com o estado `em_avaliacao`.
  5. A doação aparece em "As minhas doações" com a mensagem "A equipa está a analisar as fotografias."
- **Fluxo alternativo:** se faltarem categoria, estado da peça ou tecido, a API responde 400 e a app mostra o erro.

### Caso 2: Triagem e aprovação (Gestor)

- **Ator:** Gestor.
- **Guião:**
  1. O gestor inicia sessão e abre a área de gestão.
  2. Consulta as doações em `em_avaliacao` e analisa fotografias e detalhes.
  3. Se o tecido for adequado, aprova e define a forma de entrega (ponto de recolha ou correio).
  4. A app envia `PATCH /doacoes/:id/estado` com `aprovada`.
  5. O doador vê o novo estado e as instruções de entrega (mapa com o ponto de recolha).
- **Fluxo alternativo:** se o tecido não servir, o gestor recusa e a mensagem de estado explica o motivo.

### Caso 3: Validação da entrega por QR Code

- **Atores:** Doador e Gestor/operador do ponto de recolha.
- **Guião:**
  1. O doador entrega a peça no ponto de recolha e abre o QR Code da doação aprovada.
  2. O gestor lê o código no scanner da app.
  3. A app envia `PATCH /doacoes/:id/estado` com `entregue`.
  4. A stored procedure `sp_alterar_estado_doacao` regista a entrega e soma 120 pontos ao doador, numa transação.
  5. O doador vê a doação como entregue e os pontos no perfil.
- **Estado:** na versão alfa, o QR e a leitura são simulados (ver secção 1).

### Caso 4: Comprar uma peça do catálogo

- **Ator:** Utilizador.
- **Guião:** abrir o catálogo → pesquisar e filtrar → abrir o detalhe (com a história do lote) → adicionar ao carrinho → confirmar o pedido.

---

## Anexo C — Diagrama de classes (versão atualizada)

Diagrama conceptual simplificado, com foco nas entidades principais e nas relações entre elas. O detalhe completo está no modelo ER e no dicionário de dados. O diagrama das classes Dart da app (modelos e serviços) está em `nuevereware/docs/diagrama_classes.md`.

```mermaid
classDiagram
    class Utilizador {
        nome
        email
        tipo
        pontos
    }
    class Doacao {
        categoria
        tecido
        estado
    }
    class PontoRecolha {
        nome
        morada
    }
    class Produto {
        nome
        preco
    }

    Utilizador "1" --> "0..*" Doacao : submete
    Doacao "0..*" --> "0..1" PontoRecolha : entregue em
    Produto "0..*" --> "0..*" Doacao : feito com tecido de
```

**Estados de uma doação:** `em_avaliacao` → `aprovada` → `entregue`; ou `em_avaliacao` → `recusada`.

---

## Anexo D — Modelo Entidade-Relação

```mermaid
erDiagram
    UTILIZADOR ||--o{ DOACAO : "submete"
    UTILIZADOR ||--o{ ENTRADA_PONTOS : "acumula"
    PONTO_RECOLHA |o--o{ DOACAO : "recebe"
    DOACAO ||--o{ FOTOGRAFIA : "tem"
    DOACAO ||--o| ENVIO_CORREIO : "enviada por"
    DOACAO |o--o{ ENTRADA_PONTOS : "origina"
    LOTE ||--|{ LOTE_ETAPA : "tem"
    LOTE ||--o{ PRODUTO : "agrupa"
    PRODUTO ||--o{ PRODUTO_DOACAO : "usa"
    DOACAO ||--o{ PRODUTO_DOACAO : "origina"
```

---

## Anexo E — Dicionário de Dados (versão atualizada)

Base de dados `nuevereware` (MySQL 8, utf8mb4). Restrições: PRIMARY KEY (chave primária), FOREIGN KEY (chave estrangeira), UNIQUE (valor único) e NOT NULL (coluna obrigatória).

### `utilizador`

| Atributo | Tipo | Restrições | Descrição |
|---|---|---|---|
| id | INT AUTO_INCREMENT | PRIMARY KEY | Identificador |
| nome | VARCHAR(100) | NOT NULL | Nome |
| email | VARCHAR(150) | NOT NULL, UNIQUE | E-mail de acesso |
| password_hash | VARCHAR(255) | NOT NULL | Hash bcrypt da palavra-passe |
| tipo | ENUM('doador','gestor') | NOT NULL, default 'doador' | Perfil |
| pontos | INT | NOT NULL, default 0, ≥ 0 | Pontos acumulados |
| consentimento_rgpd | BOOLEAN | NOT NULL, default FALSE | Consentimento RGPD |
| criado_em | TIMESTAMP | NOT NULL, default agora | Data de registo |

### `ponto_recolha`

| Atributo | Tipo | Restrições | Descrição |
|---|---|---|---|
| id | INT AUTO_INCREMENT | PRIMARY KEY | Identificador |
| nome | VARCHAR(100) | NOT NULL | Nome do ponto |
| morada | VARCHAR(200) | NOT NULL | Morada |
| codigo_postal | VARCHAR(20) | NOT NULL | Código postal e localidade |
| horario | VARCHAR(100) | | Horário |
| latitude / longitude | DECIMAL(9,6) | NOT NULL | Coordenadas para o mapa |
| como_chegar | VARCHAR(255) | | Indicações de acesso |
| contacto | VARCHAR(30) | | Telefone |

### `doacao`

| Atributo | Tipo | Restrições | Descrição |
|---|---|---|---|
| id | INT AUTO_INCREMENT | PRIMARY KEY | Identificador |
| utilizador_id | INT | NOT NULL, FOREIGN KEY → utilizador (CASCADE) | Doador |
| ponto_recolha_id | INT | FOREIGN KEY → ponto_recolha (SET NULL) | Ponto de entrega, se escolhido |
| categoria | VARCHAR(50) | NOT NULL | Ex.: Camisa, Calças |
| estado_peca | VARCHAR(100) | NOT NULL | Estado declarado da peça |
| tecido | VARCHAR(50) | NOT NULL | Ex.: Algodão, Ganga |
| composicao | VARCHAR(100) | | Ex.: 100% algodão |
| observacoes | TEXT | | Notas do doador |
| peso_kg | DECIMAL(5,2) | NOT NULL, default 0.50, > 0 | Peso estimado |
| estado | ENUM('em_avaliacao','aprovada','recusada','entregue') | NOT NULL, default 'em_avaliacao' | Estado da doação |
| mensagem_estado | VARCHAR(255) | | Mensagem mostrada ao doador |
| data_submissao | DATETIME | NOT NULL, default agora | Data de submissão |
| nome_peca | VARCHAR(150) | Coluna gerada | `categoria` + " de " + `tecido` em minúsculas |

### `fotografia`

| Atributo | Tipo | Restrições | Descrição |
|---|---|---|---|
| id | INT AUTO_INCREMENT | PRIMARY KEY | Identificador |
| doacao_id | INT | NOT NULL, FOREIGN KEY → doacao (CASCADE) | Doação |
| url | VARCHAR(255) | NOT NULL | Caminho ou URL da imagem |

### `envio_correio`

| Atributo | Tipo | Restrições | Descrição |
|---|---|---|---|
| id | INT AUTO_INCREMENT | PRIMARY KEY | Identificador |
| doacao_id | INT | NOT NULL, UNIQUE, FOREIGN KEY → doacao (CASCADE) | Doação enviada por correio |
| morada | VARCHAR(200) | NOT NULL | Morada de recolha |
| codigo_postal | VARCHAR(20) | NOT NULL | Código postal |
| valor_orcamento | DECIMAL(8,2) | NOT NULL, ≥ 0 | Custo estimado do envio |

### `entrada_pontos`

| Atributo | Tipo | Restrições | Descrição |
|---|---|---|---|
| id | INT AUTO_INCREMENT | PRIMARY KEY | Identificador |
| utilizador_id | INT | NOT NULL, FOREIGN KEY → utilizador (CASCADE) | Titular |
| doacao_id | INT | FOREIGN KEY → doacao (SET NULL) | Doação que originou os pontos |
| descricao | VARCHAR(200) | NOT NULL | Ex.: "Doação entregue" |
| quantidade | INT | NOT NULL | Pontos do movimento |
| criado_em | TIMESTAMP | NOT NULL, default agora | Data |

### `lote` e `lote_etapa`

| Tabela | Atributo | Tipo | Restrições | Descrição |
|---|---|---|---|---|
| lote | id | INT AUTO_INCREMENT | PRIMARY KEY | Identificador |
| lote | nome | VARCHAR(100) | NOT NULL | Ex.: "Lote Ganga" |
| lote | criado_em | TIMESTAMP | NOT NULL | Data de criação |
| lote_etapa | id | INT AUTO_INCREMENT | PRIMARY KEY | Identificador |
| lote_etapa | lote_id | INT | NOT NULL, FOREIGN KEY → lote (CASCADE), UNIQUE com `ordem` | Lote |
| lote_etapa | ordem | INT | NOT NULL | Posição na história |
| lote_etapa | descricao | VARCHAR(200) | NOT NULL | Ex.: "Desconstrução e higienização" |

### `produto`

| Atributo | Tipo | Restrições | Descrição |
|---|---|---|---|
| id | INT AUTO_INCREMENT | PRIMARY KEY | Identificador |
| lote_id | INT | NOT NULL, FOREIGN KEY → lote | Lote de origem |
| nome | VARCHAR(100) | NOT NULL | Nome |
| genero | VARCHAR(20) | NOT NULL | Feminino, Masculino ou Unissexo |
| categoria | VARCHAR(50) | NOT NULL | Ex.: Camisas, Acessórios |
| tecido | VARCHAR(50) | NOT NULL | Tecido principal |
| tamanho | VARCHAR(10) | NOT NULL | Tamanho (U = único) |
| preco | DECIMAL(8,2) | NOT NULL, ≥ 0 | Preço |
| descricao | TEXT | | Descrição |
| composicao | VARCHAR(100) | | Composição |
| imagem | VARCHAR(255) | | Caminho ou URL da imagem |

### `produto_doacao` (rastreabilidade)

| Atributo | Tipo | Restrições | Descrição |
|---|---|---|---|
| produto_id | INT | PRIMARY KEY, FOREIGN KEY → produto (CASCADE) | Produto novo |
| doacao_id | INT | PRIMARY KEY, FOREIGN KEY → doacao (CASCADE) | Doação de onde veio o tecido |

### Objetos adicionais

| Objeto | Tipo | Função |
|---|---|---|
| `vw_utilizador_resumo` | View | Utilizador com total de doações e kg recuperados (resposta do login) |
| `vw_doacoes_detalhe` | View | Doações com dados do doador, ponto de recolha e se foi por correio |
| `vw_ranking_pontos` | View | Ranking de doadores por pontos |
| `sp_alterar_estado_doacao` | Stored procedure | Altera o estado da doação; ao passar a `entregue`, regista 120 pontos e atualiza o saldo, numa transação |
| `idx_doacao_estado`, `idx_doacao_utilizador`, `idx_pontos_utilizador` | Índices | Acelerar listagens por estado e por utilizador |

---

## Anexo F — Guia de Dados (versão atualizada)

Dados fictícios, em `SQL/populate.sql`. Palavra-passe de exemplo de todos os utilizadores: `password123`.

| Tabela | Registos | Conteúdo |
|---|---|---|
| utilizador | 5 | 4 doadores (Hélio José, Maria Silva, Rui Santos, Inês Carvalho) e 1 gestor |
| ponto_recolha | 4 | Alcântara, Queluz, Sintra e Oeiras, com coordenadas e horários |
| doacao | 10 | 3 `em_avaliacao`, 2 `aprovada`, 1 `recusada`, 4 `entregue` |
| fotografia | 13 | 1 a 2 fotografias por doação |
| envio_correio | 1 | Doação 7, enviada por correio (3,95 €) |
| entrada_pontos | 9 | Bónus de boas-vindas, 4 doações entregues (120 pontos cada) e 1 desafio mensal |
| lote / lote_etapa | 4 / 12 | Camisas, Ganga, Linho e Lã, com 3 etapas cada |
| produto | 6 | Camisa, tote bag, bolsa, camisola, gorro e casaco |
| produto_doacao | 5 | Liga produtos às doações de origem |

**Situações simuladas:** doador com várias doações em estados diferentes; doação recusada com motivo; entrega por correio; produto feito com tecido de uma doação concreta; pontos coerentes com o histórico de movimentos.

**Queries** (`SQL/queries.sql`, 19 consultas): distribuição por estado com percentagem, ranking de doadores, `HAVING`, subqueries (incluindo correlacionadas e `NOT EXISTS`), `LEFT JOIN ... IS NULL`, `GROUP_CONCAT` para a história do lote, `CASE`, `UNION ALL`, evolução mensal, verificação de integridade dos pontos e uso das views.

---

## Anexo G — Documentação REST (versão atualizada)

Formato baseado em https://bocoup.com/blog/documenting-your-api.
**URL base:** `http://localhost:3000` (emulador Android: `http://10.0.2.2:3000`). **Formato:** JSON, UTF-8. **Erros:** código HTTP adequado e `{ "erro": "mensagem" }`.

| Método | URL | Descrição |
|---|---|---|
| POST | `/auth/login` | Iniciar sessão |
| POST | `/utilizadores` | Criar conta |
| GET | `/doacoes?utilizador=:id` | Listar doações de um utilizador |
| POST | `/doacoes` | Submeter doação |
| PATCH | `/doacoes/:id/estado` | Alterar estado da doação |
| GET | `/produtos` | Catálogo |
| GET | `/pontos-recolha` | Pontos de recolha |

### 8.1 Iniciar sessão

**POST** `/auth/login`

* **Data Params:** `email` (obrigatório), `password` (obrigatório)
* **Success Response:** Code 200
  ```json
  { "utilizador": { "id": 1, "nome": "Hélio José", "email": "helio.jose@exemplo.pt",
                    "tipo": "doador", "pontos": 320, "total_doacoes": 4, "kg_recuperados": 2.6 } }
  ```
* **Error Response:** 401 `{ "erro": "E-mail ou palavra-passe incorretos." }` · 400 `{ "erro": "Preencha o e-mail e a palavra-passe." }`
* **Sample Call:**
  ```bash
  curl -X POST http://localhost:3000/auth/login -H "Content-Type: application/json" \
       -d '{"email":"helio.jose@exemplo.pt","password":"password123"}'
  ```
* **Notes:** a palavra-passe é verificada com bcrypt; nunca se devolve a password nem o hash.

### 8.2 Criar conta

**POST** `/utilizadores`

* **Data Params:** `nome`, `email` (válido), `password` (mínimo 6 caracteres), `consentimento_rgpd` (tem de ser `true`)
* **Success Response:** Code 201, mesmo formato do login (com `pontos: 0`)
* **Error Response:** 409 e-mail já registado · 400 dados inválidos ou sem consentimento RGPD
* **Sample Call:**
  ```bash
  curl -X POST http://localhost:3000/utilizadores -H "Content-Type: application/json" \
       -d '{"nome":"Maria Silva","email":"maria@exemplo.pt","password":"password123","consentimento_rgpd":true}'
  ```

### 8.3 Listar doações de um utilizador

**GET** `/doacoes?utilizador=:id`

* **URL Params:** `utilizador` (inteiro positivo, obrigatório)
* **Success Response:** Code 200
  ```json
  { "doacoes": [ { "id": 1, "nome_peca": "Camisa de algodão", "categoria": "Camisa",
                   "estado_peca": "Danificada, com tecido aproveitável", "tecido": "Algodão",
                   "composicao": "100% algodão", "observacoes": "Rasgo na manga direita.",
                   "estado": "em_avaliacao", "mensagem_estado": "A equipa está a analisar as fotografias.",
                   "data_submissao": "2026-09-12T14:20:00.000Z",
                   "doador_nome": "Hélio José", "doador_email": "helio.jose@exemplo.pt",
                   "fotografias": ["assets/images/donations/camisa_rasgo.jpg"] } ] }
  ```
* **Error Response:** 400 `{ "erro": "Indique o utilizador (ex.: /doacoes?utilizador=1)." }`
* **Sample Call:** `curl "http://localhost:3000/doacoes?utilizador=1"`
* **Notes:** ordenadas da mais recente para a mais antiga.

### 8.4 Submeter doação

**POST** `/doacoes`

* **Data Params:** `utilizador_id`, `categoria`, `estado_peca`, `tecido` (obrigatórios); `composicao`, `observacoes`, `fotografias` (lista de caminhos/URLs) opcionais
* **Success Response:** Code 201 `{ "doacao": { ... } }` com `estado: "em_avaliacao"`
* **Error Response:** 400 dados inválidos ou utilizador inexistente
* **Sample Call:**
  ```bash
  curl -X POST http://localhost:3000/doacoes -H "Content-Type: application/json" \
       -d '{"utilizador_id":1,"categoria":"Camisa","estado_peca":"Bom estado","tecido":"Algodão"}'
  ```

### 8.5 Alterar estado de uma doação

**PATCH** `/doacoes/:id/estado`

* **URL Params:** `id` (inteiro positivo)
* **Data Params:** `estado` (`em_avaliacao`, `aprovada`, `recusada` ou `entregue`); `mensagem_estado` opcional (há mensagem por defeito para cada estado)
* **Success Response:** Code 200 `{ "doacao": { ... } }`
* **Error Response:** 404 doação não encontrada · 400 identificador ou estado inválido
* **Sample Call:**
  ```bash
  curl -X PATCH http://localhost:3000/doacoes/1/estado -H "Content-Type: application/json" \
       -d '{"estado":"aprovada","mensagem_estado":"Consulte as instruções de entrega."}'
  ```
* **Notes:** executa `sp_alterar_estado_doacao`. Ao passar a `entregue`, soma 120 pontos ao doador e regista o movimento. Ainda não exige autenticação de gestor.

### 8.6 Catálogo

**GET** `/produtos`

* **Success Response:** Code 200
  ```json
  { "produtos": [ { "id": 1, "nome": "Camisa reconstruída", "genero": "Feminino",
                    "categoria": "Camisas", "tecido": "Algodão", "tamanho": "M", "preco": 42.00,
                    "composicao": "100% algodão recuperado", "lote_id": 1,
                    "imagem": "assets/images/products/camisa_reconstruida.jpg",
                    "historia": ["Doação de uma camisa de algodão", "Desconstrução e higienização",
                                 "Nova peça criada pelos artesãos"] } ] }
  ```
* **Sample Call:** `curl http://localhost:3000/produtos`
* **Notes:** a pesquisa e os filtros do catálogo são aplicados na app. `historia` vem das etapas do lote.

### 8.7 Pontos de recolha

**GET** `/pontos-recolha`

* **Success Response:** Code 200
  ```json
  { "pontos_recolha": [ { "id": 1, "nome": "Ponto de recolha · Alcântara", "morada": "Rua de Exemplo, 10",
                          "codigo_postal": "1300-001 Lisboa", "horario": "Segunda a sexta, 10:00–18:00",
                          "latitude": 38.7046, "longitude": -9.1772,
                          "como_chegar": "Comboio: estação de Alcântara-Mar (5 min a pé).",
                          "contacto": "210 000 001" } ] }
  ```
* **Sample Call:** `curl http://localhost:3000/pontos-recolha`

> Versão completa do contrato em `nuevereware/API_CONTRATO.md`.
