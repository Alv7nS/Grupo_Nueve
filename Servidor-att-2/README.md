# Nuevé ReWare — API REST (versão beta)

Node.js + Express 5 + MySQL 8. Rotas e formatos: [`../nuevereware/API_CONTRATO.md`](../nuevereware/API_CONTRATO.md).

## Primeira vez

1. **Base de dados** (MySQL Workbench ou terminal), pela ordem:
   - `SQL/create.sql` → cria a base `nuevereware`, tabelas, views e o procedimento
   - `SQL/populate.sql` → dados de exemplo
   - Se a base já existia da 2.ª entrega e não a querem recriar: correr só `SQL/alteracoes_beta.sql`.
2. **Configuração**: copiar `.env.example` para `.env` e preencher
   - `DB_PASSWORD` → a password do vosso MySQL
   - `JWT_SECRET` → um texto longo e aleatório (assina os tokens de sessão)
3. **Instalar e preparar**:
   ```bash
   npm install
   npm run seed      # põe a password "password123" nos utilizadores de exemplo
   ```

## Arrancar

```bash
npm start           # ou: npm run dev (reinicia sozinho ao gravar)
```
Aparece `API a correr em http://localhost:3000`. O servidor escuta em todas as interfaces
(`0.0.0.0`), por isso o telemóvel chega lá com `http://<IP-do-computador>:3000`.

Teste rápido no browser: `http://localhost:3000/produtos`.

## Estrutura

```
server.js                     # Express, CORS, /uploads estático, erros 400/404/500
src/db.js                     # ligação MySQL (pool) com os dados do .env
src/routes/index.js           # todas as rotas (públicas, com sessão, só gestor)
src/middleware/auth.js        # gerarToken / autenticar (Bearer JWT) / soGestor
src/middleware/upload.js      # multer: até 4 imagens de 6 MB para uploads/
src/controllers/              # lógica de cada pedido (validações e respostas)
src/models/                   # consultas SQL (views, procedimento, transações)
uploads/                      # fotografias enviadas pela app (criada sozinha)
```

## Segurança

- Passwords guardadas com **bcrypt**; nunca são devolvidas pela API.
- Sessões com **JWT** (7 dias). O utilizador é identificado pelo token, não por um id enviado pela app.
- Rotas de gestor (`PATCH /doacoes/:id/estado`, `/entregas/...`) devolvem `403` a doadores.
- Um doador só vê as suas doações (`404` para as dos outros).
- Uploads: só imagens, máx. 4 × 6 MB, nomes de ficheiro aleatórios.
- **Não enviar para o GitHub**: `.env` (tem a password do MySQL), `node_modules/` e `uploads/`
  — já estão no `.gitignore`.
