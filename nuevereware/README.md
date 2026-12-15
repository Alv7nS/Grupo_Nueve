# Nuevé ReWare — Aplicação (Flutter) · Versão beta 0.9

**Programação de Dispositivos Móveis · 2026/27 · Grupo G03 (Nuevé)**
Licenciatura em Engenharia Informática — IADE / Universidade Europeia

## Elementos do grupo

| Nome | N.º |
|---|---|
| Alvin Alexandre Sacramento Dias dos Santos | 20251280 |
| Eurica Nelma Brado Costa | 20251534 |
| Cristiane Idalécia Neto Paciência | 20252623 |
| Wesley Tiago Simão Chipango | 20251556 |

Repositório: https://github.com/Alv7nS/Grupo_Nueve

## Tema do projeto

A **Nuevé ReWare** é uma aplicação de economia circular para o setor têxtil. O utilizador
**doa** roupa sem uso (com fotografias e detalhes do tecido), a equipa **avalia** o potencial
de reaproveitamento, a entrega é **validada por QR Code** num ponto de recolha e o tecido é
**transformado** em peças novas e exclusivas, vendidas no **catálogo** da própria aplicação.
Cada doação validada dá **pontos/descontos** ao doador, que pode acompanhar o percurso do
tecido até à nova peça.

O protótipo segue os mockups do Figma do grupo e as cores do Style Guide
(verde `#1F4D3A`, terracota `#A8441F`, creme `#F6F3EC`).

## O que mudou na versão beta

| Antes (protótipo / alfa) | Agora (beta) |
|---|---|
| Qualquer e-mail entrava; sessão só em memória | Login e registo reais no servidor, com **token JWT** guardado no telemóvel (a sessão mantém-se ao reabrir a app) |
| Se o servidor falhasse, entrava sozinha em modo demo | Mostra o erro e deixa **escolher o servidor** ou entrar, de propósito, em **modo de demonstração** |
| Câmara simulada com fotografias de exemplo | **Câmara e galeria do telemóvel** (`image_picker`); as fotos são enviadas para o servidor (`/uploads`) |
| QR Code desenhado, não legível | **QR Code real** (`qr_flutter`) com um código único (UUID) gerado pelo servidor quando a doação é aprovada |
| Leitura do QR simulada | **Leitor real** com a câmara (`mobile_scanner`) na área do gestor, ou código escrito à mão |
| «Entrar como gestor (demo)» para qualquer pessoa | A área do gestor só abre para contas `tipo = gestor`; o servidor recusa (403) pedidos de gestor feitos por doadores |
| Aprovação / entrega com botões «(demo)» | O gestor aprova ou recusa no servidor; o doador vê o novo estado com «Atualizar estado» |
| Pontos em memória | Pontos e histórico lidos da base de dados (`GET /utilizadores/me/pontos`) |
| Lista fixa de pontos de recolha | **GPS**: pontos ordenados pela distância, pesquisa, mapa e «Como chegar» no Google Maps |

## Como executar

### 1. Servidor (no computador)
Ver `../Servidor/README.md`. Resumo:
```bash
cd Servidor
npm install
cp .env.example .env      # preencher a password do MySQL e um JWT_SECRET
npm run seed              # só na 1.ª vez: passwords dos utilizadores de exemplo
npm start                 # API em http://0.0.0.0:3000
```

### 2. App (Flutter 3.22+ / Dart 3)
```bash
cd nuevereware
flutter create . --project-name nueve_reware   # só na 1.ª vez: cria android/, ios/...
dart run tool/configurar_permissoes.dart       # só na 1.ª vez: câmara, galeria, internet
flutter pub get
flutter run
```

### 3. Ligar o telemóvel ao servidor
1. Telemóvel e computador na **mesma rede Wi-Fi**.
2. Descobrir o IP do computador (Mac: `ipconfig getifaddr en0` · Windows: `ipconfig` → «Endereço IPv4»).
3. Na app, no ecrã de entrada, tocar em **«Servidor: …»** e escrever `http://<IP>:3000`
   (ex.: `http://192.168.1.20:3000`). Fica guardado no telemóvel.
4. Se não ligar: confirmar que o servidor está a correr e que a firewall do computador deixa
   entrar ligações na porta 3000. Testar no browser do telemóvel: `http://<IP>:3000/produtos`.

No emulador Android o endereço por defeito (`http://10.0.2.2:3000`) já funciona.

### Contas de teste (depois de `npm run seed`, password `password123`)
- Doador: `helio.jose@exemplo.pt`
- Gestor: `gestor@exemplo.pt` → abre logo a área do gestor

## Percorrer o fluxo completo (dois telemóveis, ou terminar sessão a meio)

1. **Doador** → *Doar roupa* → tirar/escolher fotografias → *Continuar para revisão* →
   aceitar termos → *Confirmar submissão* (as fotos vão para o servidor).
2. **Gestor** → Triagem → abrir o pedido → *Aprovar e enviar instruções* (o servidor gera o QR Code).
3. **Doador** → abrir a doação → *Atualizar estado* → escolher ponto de recolha →
   *Apresentar QR Code de entrega*.
4. **Gestor** → *Ler QR* → apontar a câmara ao QR do doador → *Confirmar receção da peça*
   (estado «Entregue», +120 pontos).
5. **Doador** → *Já entreguei · Atualizar estado* → Entrega confirmada; pontos atualizados no Perfil.

## GPS — pontos de recolha perto de si

- **Onde:** Doação aprovada → *Procurar pontos perto de mim*, ou Perfil → *Pontos de recolha perto de mim*.
- A app pede autorização de localização (`geolocator`), ordena os 14 pontos da base de dados pela
  distância e mostra-os num mapa (OpenStreetMap) com a posição atual (ponto azul).
- Pesquisa por nome, rua, cidade ou código postal (sem acentos: «belem» encontra «Belém»).
- Tocar num ponto (lista ou mapa) seleciona-o; *Como chegar* abre o Google Maps com o caminho (`url_launcher`).
- *Entregar em …* guarda a escolha no servidor (`PATCH /doacoes/:id/ponto-recolha`): o gestor vê
  em que ponto a peça vai chegar.
- Sem autorização ou com o GPS desligado, a pesquisa continua a funcionar (sem distâncias).
- A localização fica só no telemóvel; não é enviada para o servidor.

**No emulador Android** a localização por defeito é na Califórnia. Para testar em Lisboa:
botão **⋯** (Extended controls) ao lado do emulador → **Location** → pesquisar «Lumiar, Lisboa»
→ **Set location**. Depois, na app, *Atualizar*.

**Primeira vez depois de atualizar o código:** `flutter pub get` e
`dart run tool/configurar_permissoes.dart` (acrescenta as permissões de localização).

## Modo de demonstração

Para apresentar sem servidor: ecrã de entrada → **«Experimentar sem servidor (modo demonstração)»**.
Usa os dados de exemplo de `lib/data/mock_data.dart`, mostra os botões «(demo)» e nada é guardado.
Com um e-mail que contenha «gestor» abre a área do gestor.

## Ainda simulado na beta

- Pagamento, encomendas e troca de pontos por cupões (o carrinho funciona só na app).
- Área «Tecidos» do gestor (lotes) — dados de exemplo.
- Notificações push (as notificações da app são geradas a partir do estado das doações).
- Recuperação de palavra-passe, edição de perfil, exportação/eliminação de dados (RGPD).
- Guia de envio por correio.
- Pontos de recolha e moradas são locais de teste.

## Organização do código

```
lib/
├── main.dart              # arranque (MaterialApp + rotas)
├── routes/app_routes.dart # rotas nomeadas e onGenerateRoute (com argumentos)
├── theme/                 # cores, tipografia e tema (Style Guide)
├── models/                # Donation, Product, AppUser, notificações, lotes...
├── data/mock_data.dart    # cache em memória + dados do modo de demonstração
├── services/              # ApiClient, AuthService, DonationService, PointsService, SessionStore...
├── utils/                 # SnackBars e conversões de JSON
├── widgets/               # componentes reutilizáveis
└── screens/               # auth, shell, home, donations, catalog, profile, admin
```

**Widgets reutilizáveis:** `AppButton` (primário/secundário/destaque/texto), `AppCard`,
`StatusBadge`, `DonationCard`, `ProductCard`, `SectionHeader`, `InfoRow`, `TimelineStep` /
`TimelineList`, `AddressShippingForm` (morada + cálculo de portes, usado no carrinho e na doação), `AppTextField`, `AppDropdown`, `SegmentedTabs`, `UnderlineTabs`, `NoticeBox`,
`PageAppBar`, `GarmentPlaceholder`, `StatTile`, `SelectableCard`, `MenuTile`, `ChecklistItem`,
`FlowStepLabel`, `FakeQrCode` (só no modo de demonstração).

**Coleções dinâmicas:** `ListView.builder/separated` (doações, notificações, pontos de recolha,
carrinho, recompensas, histórico, triagem, lotes), `ListView` horizontal (novidades) e
`GridView.builder` (catálogo, fotografias da doação).

**Navegação:** rotas nomeadas com `Navigator.pushNamed / pushReplacementNamed /
pushNamedAndRemoveUntil / pop`, `NavigationBar` com `IndexedStack` (utilizador e gestor).

## Documentação

- Contrato da API REST: [`API_CONTRATO.md`](API_CONTRATO.md)
- Diagrama de classes: [`docs/diagrama_classes.md`](docs/diagrama_classes.md)
