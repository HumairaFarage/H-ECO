# H-ECO

Reporte cidadão do estado de contentores de lixo. O cidadão escolhe o contentor no mapa ou lê o QR, e reporta «médio» ou «cheio» com fotografia e GPS a menos de 50 m; o operador valida o reporte e regista a recolha. A app mostra também a previsão de enchimento de cada contentor.

**Versão 1.1 (13/12/2026).** API: 15/15 testes unitários e 46/46 pedidos no teste de integração. App testada no navegador e no emulador Android Pixel 8 (Anexo D do relatório). Push programado, mas sem projeto Firebase não é enviado.

**Grupo VIII (g08)** · Humaira Farage Bemat (20250997) · Margarida Patrícia Sumbo (20252385) · Tiago João Hora Inácio (20252137)
IADE · Universidade Europeia · Licenciatura em Engenharia Informática · Projeto Multidisciplinar Mobile · 2026/2027

## Documentos

| Documento | Ficheiro |
|---|---|
| Relatório final (PDF) | [Documentos/g08-relatorio-final.pdf](Documentos/g08-relatorio-final.pdf) |
| Relatório final (Markdown) | [Documentos/g08-relatorio-final.md](Documentos/g08-relatorio-final.md) |
| Documentação da API REST (Bocoup) | [Documentos/api-rest.md](Documentos/api-rest.md) |
| Manual do utilizador | [Documentos/g08-manual-utilizador.pdf](Documentos/g08-manual-utilizador.pdf) |
| Criação da base de dados | [Documentos/create.sql](Documentos/create.sql) |
| Dados de teste | [Documentos/populate.sql](Documentos/populate.sql) |
| Script completo (criação e dados) | [Documentos/h_eco-moscavide.sql](Documentos/h_eco-moscavide.sql) |
| QR dos contentores de teste | [Documentos/g08-qr-contentores.pdf](Documentos/g08-qr-contentores.pdf) |
| Consultas | [Documentos/queries.sql](Documentos/queries.sql) |
| Apresentação final (PowerPoint animado) | [Documentos/g08-apresentacao-final.pptx](Documentos/g08-apresentacao-final.pptx) |
| Apresentação de Matemática Discreta | [Documentos/g08-apresentacao-matematica-discreta.pptx](Documentos/g08-apresentacao-matematica-discreta.pptx) |
| Poster (A2) | [Documentos/g08-poster-A2.pdf](Documentos/g08-poster-A2.pdf) |
| Vídeo dos testes no Android (3 min) | [Documentos/g08-demo-app-android.mp4](Documentos/g08-demo-app-android.mp4) |
| Diagramas (arquitetura, ER, classes, Gantt, fluxo) | [Documentos/img](Documentos/img) |



## Estrutura do código

```
heco/            app Flutter (cidadão e operador)
heco-backend/    API REST Node.js + Express (MVC)
Documentos/      relatórios, SQL, API, manual
```

## Como correr

1. **Base de dados** (MySQL 8.0, cliente em utf8mb4). Com o script completo:
   `mysql --default-character-set=utf8mb4 -u root -p < Documentos/h_eco-moscavide.sql`
   (ou `create.sql` seguido de `populate.sql`). O driver `mysql` da API precisa de um utilizador com `mysql_native_password`:
   `ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY '<palavra-passe>';`
2. **API**: em `heco-backend/`, copiar `.env.example` para `.env` e preencher `DB_USER`, `DB_PASSWORD` e `SEGREDO_TOKEN`; depois `npm install` e `npm start`. Verificar em `http://localhost:3000/api/health`.
   Testes: `npm test` (15 testes unitários) e, com a base acabada de carregar, `npm run testar-api` (46 pedidos). Previsão com dados simulados: `npm run previsao`.
   Push (opcional): `FIREBASE_SERVICE_ACCOUNT=<caminho do JSON da conta de serviço>`.
3. **App**: em `heco/`, `flutter pub get`.
   * Navegador: `flutter run -d chrome` (ou `-d edge`). A API em `localhost:3000` é a predefinida.
   * Emulador Android: `flutter emulators --launch Pixel_8` e depois `flutter run -d emulator-5554 --dart-define=API_URL=http://10.0.2.2:3000/api` (Android Gradle Plugin 9.1.1 ou superior). Localização: Extended Controls > Location.
   * Telemóvel na mesma rede Wi-Fi: `flutter run --dart-define=API_URL=http://<IP do computador>:3000/api`.
   * Chave Google Maps: `MAPS_API_KEY=...` em `android/local.properties` (Android) e `MapsApiKey` em `ios/Runner/Info.plist` (iOS). No Windows, ativar o Modo de programador.
   * Push: `flutterfire configure` gera `lib/firebase_options.dart`; sem isso a app funciona sem push.
4. **QR dos contentores**: `Documentos/g08-qr-contentores.pdf` (HECO-0001 a HECO-0003).

## Contas de teste

| Email | Palavra-passe | Perfil |
|---|---|---|
| ana@heco.pt | ana | cidadão |
| humayra@heco.pt | humayra | operador |
| margarida@heco.pt | margarida | gestor municipal |
| tiago@heco.pt | tiago | administrador |

As palavras-passe estão guardadas em hash scrypt. São só para teste: mudar antes de qualquer uso real. A zona «Lisboa (zona de demonstração)» serve para criar contentores onde a equipa estiver, para demonstrar o reporte com GPS.
