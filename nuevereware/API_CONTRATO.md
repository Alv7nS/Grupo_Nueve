# Contrato da API REST — Nuevé ReWare (versão beta)

Combinado entre a app (Flutter) e o servidor (Node.js + Express + MySQL).
**Se mudarem um nome de campo ou de rota, avisem a pessoa da app** — os nomes abaixo
estão escritos no código (`lib/models/*.dart` → `fromJson`, `lib/services/*.dart`).

- Base: `http://IP-do-computador:3000` (no emulador Android: `http://10.0.2.2:3000`).
  Na app muda-se no ecrã de entrada → «Servidor: …».
- Tudo em JSON, UTF-8, campos em `snake_case` português (exceto o envio de fotografias, que é `multipart/form-data`).
- Erros: código HTTP adequado + `{ "erro": "mensagem para o utilizador" }`.
- CORS ativo (`app.use(cors())`) para a versão web.

## Autenticação (novo na beta)

O login e o registo devolvem um **token JWT** (válido 7 dias). Nas rotas protegidas a app envia:

```
Authorization: Bearer <token>
```

| Situação | Resposta |
|---|---|
| Sem token / token inválido ou expirado | `401 { "erro": "..." }` |
| Token válido mas a rota é só para gestores | `403 { "erro": "..." }` |

O utilizador é sempre identificado **pelo token** (já não se envia `utilizador_id`).
A chave de assinatura está em `JWT_SECRET` no ficheiro `.env` do servidor.

## Resumo das rotas

| Método | Rota | Acesso | Para quê |
|---|---|---|---|
| POST | `/auth/login` | público | Iniciar sessão → utilizador + token |
| POST | `/utilizadores` | público | Criar conta → utilizador + token |
| GET | `/produtos` | público | Catálogo |
| GET | `/pontos-recolha` | público | Pontos de recolha |
| GET | `/utilizadores/me` | sessão | Dados e pontos do utilizador |
| GET | `/utilizadores/me/pontos` | sessão | Saldo e histórico de pontos |
| GET | `/doacoes` | sessão | Doador: as suas · Gestor: todas (`?estado=`) |
| GET | `/doacoes/:id` | sessão | Uma doação (só o dono ou um gestor) |
| POST | `/doacoes/fotografias` | sessão | Enviar até 4 fotografias (multipart) |
| POST | `/doacoes` | sessão | Submeter doação |
| PATCH | `/doacoes/:id/ponto-recolha` | sessão | Doador escolhe onde vai entregar (GPS) |
| PATCH | `/doacoes/:id/estado` | gestor | Aprovar / recusar / entregue |
| GET | `/entregas/:codigo` | gestor | Ver a doação de um QR Code |
| POST | `/entregas/validar` | gestor | Validar a entrega (QR Code) → +120 pontos |
| GET | `/uploads/<ficheiro>` | público | Ficheiros das fotografias enviadas |

---

## 1. Iniciar sessão
`POST /auth/login`

```json
{ "email": "helio.jose@exemplo.pt", "password": "password123" }
```
Resposta `200`:
```json
{
  "utilizador": {
    "id": 1, "nome": "Hélio José", "email": "helio.jose@exemplo.pt",
    "tipo": "doador", "pontos": 320, "total_doacoes": 4, "kg_recuperados": 2.6
  },
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```
Erros: `401` e-mail/palavra-passe errados · `400` campos em falta.
`tipo` é `"doador"` ou `"gestor"` — a app abre a área do gestor quando é `"gestor"`.

## 2. Criar conta
`POST /utilizadores`

```json
{ "nome": "Maria Silva", "email": "maria@exemplo.pt", "password": "password123", "consentimento_rgpd": true }
```
Resposta `201`: igual à do login (utilizador com `pontos: 0` + `token`).
Erros: `409` e-mail já registado · `400` dados inválidos (password com menos de 8 caracteres, sem consentimento…).

## 3. Utilizador com sessão iniciada
`GET /utilizadores/me` → `200 { "utilizador": { ...mesmo formato do login... } }`

`GET /utilizadores/me/pontos` → `200`:
```json
{
  "pontos": 440,
  "movimentos": [
    { "id": 7, "doacao_id": 11, "descricao": "Entrega validada · D-011", "quantidade": 120, "data": "2026-12-10T15:02:11.000Z" }
  ]
}
```

## 4. Formato de uma doação
Usado em todas as respostas com `doacao` / `doacoes`:
```json
{
  "id": 24,
  "utilizador_id": 1,
  "nome_peca": "Camisa de algodão",
  "categoria": "Camisa",
  "estado_peca": "Danificada, com tecido aproveitável",
  "tecido": "Algodão",
  "composicao": "100% algodão",
  "observacoes": "Rasgo na manga direita.",
  "estado": "aprovada",
  "mensagem_estado": "Consulte as instruções de entrega.",
  "codigo_qr": "3f1c2a9e-6a7b-11ef-9b1d-0242ac120002",
  "data_submissao": "2026-09-12T14:20:00.000Z",
  "doador_nome": "Hélio José",
  "doador_email": "helio.jose@exemplo.pt",
  "ponto_recolha": "Ponto de recolha · Alcântara",
  "por_correio": false,
  "fotografias": ["/uploads/1797014786885-637e12869e43.jpg"]
}
```
- `estado`: `em_avaliacao` | `aprovada` | `recusada` | `entregue`
- `codigo_qr`: `null` até a doação ser aprovada; nessa altura o servidor gera um UUID único.
  O QR Code mostrado na app contém o texto `NUEVE:<codigo_qr>`.
- `fotografias`: caminhos `/uploads/...` (fotografias reais) ou `assets/...` (dados de exemplo do populate).

## 5. Listar doações
`GET /doacoes` (sessão)
- **Doador:** só as suas, da mais recente para a mais antiga.
- **Gestor:** todas; filtrar com `?estado=em_avaliacao` (a mais antiga primeiro, para a triagem).

Resposta `200`: `{ "doacoes": [ ... ] }`

`GET /doacoes/:id` → `200 { "doacao": { ... } }` · `404` se não existir **ou** se for de outro utilizador.

## 6. Enviar fotografias
`POST /doacoes/fotografias` (sessão) — `multipart/form-data`, campo **`fotos`** (1 a 4 ficheiros).
- Aceita JPG, PNG, WEBP e HEIC, até 6 MB cada.
- Resposta `201`:
```json
{ "fotografias": ["/uploads/1797014786885-637e12869e43.jpg"] }
```
- Erros: `400` sem ficheiros, ficheiro que não é imagem ou demasiado grande.

## 7. Submeter doação
`POST /doacoes` (sessão)
```json
{
  "categoria": "Camisa",
  "estado_peca": "Danificada, com tecido aproveitável",
  "tecido": "Algodão",
  "composicao": "100% algodão",
  "observacoes": "Rasgo na manga esquerda.",
  "fotografias": ["/uploads/1797014786885-637e12869e43.jpg"]
}
```
- Pelo menos 1 fotografia. Só são aceites caminhos devolvidos pelo ponto 6 (`/uploads/...`) ou `assets/...`;
  URLs externos são ignorados.
- Resposta `201`: `{ "doacao": { ... } }` com `estado: "em_avaliacao"`.

## 7b. Escolher o ponto de recolha (doador)
`PATCH /doacoes/:id/ponto-recolha` (sessão) — enviado quando o doador escolhe o ponto no ecrã com GPS.
```json
{ "ponto_recolha_id": 7 }
```
- Resposta `200`: `{ "doacao": { ... "ponto_recolha": "Ponto de recolha · Saldanha" ... } }`
- Erros: `400` id inválido · `404` doação de outro utilizador ou ponto inexistente · `409` a doação não está `aprovada`.
- A app calcula as distâncias no telemóvel (GPS + `latitude`/`longitude` de `GET /pontos-recolha`);
  o servidor não recebe a localização do utilizador.

## 8. Alterar estado (gestor)
`PATCH /doacoes/:id/estado`
```json
{ "estado": "aprovada", "mensagem_estado": "Embale a peça e apresente o QR Code no ponto de recolha." }
```
- Resposta `200`: `{ "doacao": { ... } }`. Ao aprovar, o servidor gera o `codigo_qr`.
- Erros: `400` estado inválido · `404` não existe · `409` a doação já foi entregue · `403` não é gestor.
- Quando passa a `entregue`, o procedimento `sp_alterar_estado_doacao` soma **120 pontos** ao doador
  e regista o movimento em `entrada_pontos`.

## 9. Consultar um QR Code (gestor)
`GET /entregas/:codigo` — `:codigo` pode ser `NUEVE:<uuid>` (codificado no URL) ou só o UUID.
Resposta `200 { "doacao": { ... } }` · `404` código desconhecido. Não altera nada.

## 10. Validar entrega (gestor)
`POST /entregas/validar`
```json
{ "codigo": "NUEVE:3f1c2a9e-6a7b-11ef-9b1d-0242ac120002" }
```
Resposta `200`:
```json
{ "doacao": { "estado": "entregue", "...": "..." }, "pontos_atribuidos": 120 }
```
Erros: `404` QR Code desconhecido · `409` já entregue ou ainda não aprovada · `403` não é gestor.

## 11. Catálogo (público)
`GET /produtos`

Resposta `200`:
```json
{
  "produtos": [
    {
      "id": 8,
      "nome": "Camisa reconstruída",
      "genero": "Feminino",
      "categoria": "Camisas",
      "tecido": "Algodão",
      "tamanho": "M",
      "preco": 42.00,
      "descricao": "Camisa de corte descontraído...",
      "composicao": "100% algodão recuperado",
      "lote_id": 8,
      "imagem": "assets/images/products/camisa_reconstruida.jpg",
      "historia": ["Doação de uma camisa de algodão", "Desconstrução e higienização", "Nova peça criada pelos artesãos"]
    }
  ]
}
```
- `preco` pode vir como número ou texto (o MySQL devolve DECIMAL como texto — a app aceita os dois).
- `imagem` pode ser um caminho `assets/...` ou um URL `http...`.
- `historia` é opcional (lista de etapas do lote).

## 12. Pontos de recolha (público)
`GET /pontos-recolha`

Resposta `200`:
```json
{
  "pontos_recolha": [
    {
      "id": 1,
      "nome": "Ponto de recolha · Alcântara",
      "morada": "Rua de Exemplo, 10",
      "codigo_postal": "1300-001 Lisboa",
      "horario": "Segunda a sexta, 10:00–18:00",
      "latitude": 38.7046,
      "longitude": -9.1772,
      "como_chegar": "Comboio: estação de Alcântara-Mar (5 min a pé).",
      "contacto": "210 000 001"
    }
  ]
}
```

---

### Teste rápido com curl
```bash
# 1) login (copiar o token da resposta)
curl -X POST http://localhost:3000/auth/login -H "Content-Type: application/json" \
     -d '{"email":"helio.jose@exemplo.pt","password":"password123"}'

# 2) rotas protegidas
TOKEN="cole-aqui-o-token"
curl http://localhost:3000/doacoes -H "Authorization: Bearer $TOKEN"
curl http://localhost:3000/utilizadores/me/pontos -H "Authorization: Bearer $TOKEN"

# 3) enviar uma fotografia
curl -X POST http://localhost:3000/doacoes/fotografias -H "Authorization: Bearer $TOKEN" \
     -F "fotos=@camisa.jpg"
```
