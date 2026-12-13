# H-ECO · Documentação da API REST

Formato Bocoup. Base URL: `/api` (local: `http://localhost:3000/api`). Pedidos com sessão levam `Authorization: Bearer <token>` (token devolvido por `/auth/registo` e `/auth/entrar`, válido 7 dias). Erros: `{"erro": "..."}` (ocorrências: também `{"mensagem": "..."}`).

Versão 1.1 da API (13/12/2026). As respostas das secções novas e do reporte vêm do teste de integração de 13/12/2026 (`npm run testar-api`, 46/46 pedidos certos) com `h_eco-moscavide.sql` em MySQL 8.0.46; as restantes vêm da verificação de 17/11/2026.

## Endpoints

| Método | Endpoint | Acesso | Função |
|---|---|---|---|
| GET | `/health` | Público | Estado do servidor e da ligação à base de dados |
| POST | `/auth/registo` | Público | Criar conta de cidadão e iniciar sessão |
| POST | `/auth/entrar` | Público | Iniciar sessão |
| GET | `/auth/eu` | Sessão | Dados do utilizador da sessão |
| DELETE | `/auth/eu` | Cidadão | Eliminar a própria conta (anonimiza os dados) |
| GET | `/contentores` | Público | Listar; filtros municipio_id, estado e tipo |
| GET | `/contentores/codigo/:codigo` | Público | Contentor pelo código do QR (HECO-0001) |
| GET | `/contentores/:id` | Público | Detalhe de um contentor |
| GET | `/contentores/:id/previsao` | Público | Previsão de enchimento e janela provável |
| POST | `/contentores` | Administrador, gestor | Criar contentor dentro do limite; gera o código |
| PUT | `/contentores/:id` | Administrador, gestor | Editar contentor (verifica o limite) |
| PATCH | `/contentores/:id/estado` | Equipa (inclui operador) | Mudar estado; «vazio» regista a recolha |
| DELETE | `/contentores/:id` | Administrador, gestor | Remover contentor |
| GET | `/municipios` | Público | Listar municípios, com o limite em GeoJSON |
| GET | `/municipios/:id` | Público | Detalhe de um município |
| GET | `/municipios/:id/contentores` | Público | Contentores do município (mapa); filtro tipo |
| GET | `/municipios/:id/tipos` | Público | Tipos de resíduo do município (filtros do mapa) |
| GET | `/utilizadores` | Administrador, gestor | Listar utilizadores |
| GET | `/utilizadores/:id` | Próprio, administrador, gestor | Detalhe de um utilizador |
| POST | `/utilizadores` | Administrador | Criar utilizador de qualquer perfil |
| PUT | `/utilizadores/:id` | Administrador | Editar utilizador |
| PUT | `/utilizadores/:id/palavra-passe` | Próprio ou administrador | Alterar a palavra-passe |
| DELETE | `/utilizadores/:id` | Administrador | Remover utilizador |
| GET | `/historico` | Público | Histórico de todos os contentores |
| GET | `/historico/contentor/:id` | Público | Histórico de um contentor |
| GET | `/ocorrencias` | Sessão | Listar; o cidadão só vê as suas |
| GET | `/ocorrencias/:id` | Autor ou equipa | Detalhe, com distância e fiabilidade do autor |
| GET | `/ocorrencias/:id/foto` | Autor ou equipa | Fotografia do reporte |
| POST | `/ocorrencias` | Sessão | Reportar (multipart: foto, GPS, estado) |
| PATCH | `/ocorrencias/:id/estado` | Equipa (inclui operador) | Aprovar ou rejeitar; avisa o autor |
| DELETE | `/ocorrencias/:id` | Administrador, gestor | Remover ocorrência |
| GET | `/notificacoes` | Sessão | Notificações do utilizador (a equipa vê também as do município) |
| GET | `/notificacoes/:id` | Equipa | Detalhe de uma notificação |
| POST | `/notificacoes` | Equipa (inclui operador) | Criar notificação manual |
| PATCH | `/notificacoes/:id/entrega` | Equipa (inclui operador) | Marcar como entregue |
| DELETE | `/notificacoes/:id` | Equipa (inclui operador) | Remover notificação |
| POST | `/dispositivos` | Sessão | Registar o telemóvel para push |
| DELETE | `/dispositivos` | Sessão | Remover o telemóvel (ao sair) |
| GET | `/indicadores` | Equipa | Indicadores: estados, aprovação, tempos, recolhas |

## Criar conta

**POST** `/auth/registo`

* **URL Params**  
  nenhum

* **Data Params**  
  `{"nome": [string], "email": [string], "palavra_passe": [string, mín. 8]}`

* **Success Response**  
  * **Code:** 201  
  **Content:**

  ```json
  {"token": "eyJpZCI6NS…", "utilizador": {"id": 5, "municipio_id": null, "nome": "Rita Matos", "email": "rita.matos@heco.test", "tipo": "cidadão", "ativo": 1, "criado_em": "2026-12-13T15:39:58.000Z", "atualizado_em": "2026-12-13T15:39:58.000Z", "municipio": null}}
  ```

* **Error Response**  
  400 dados inválidos; 409 «Este email já está registado.»

* **Sample Call**

  ```bash
  curl -X POST "$API/auth/registo" -H "Content-Type: application/json" -d '{"nome": "Rita Matos", "email": "rita.matos@heco.test", "palavra_passe": "Teste123!"}'
  ```

* **Notes**  
  Cria sempre um cidadão. Devolve logo o token, com validade de 7 dias.

## Iniciar sessão

**POST** `/auth/entrar`

* **URL Params**  
  nenhum

* **Data Params**  
  `{"email": [string], "palavra_passe": [string]}`

* **Success Response**  
  * **Code:** 200  
  **Content:**

  ```json
  {"token": "eyJpZCI6NS…", "utilizador": {"id": 5, "municipio_id": null, "nome": "Rita Matos", "email": "rita.matos@heco.test", "tipo": "cidadão", "ativo": 1, "criado_em": "2026-12-13T15:39:58.000Z", "atualizado_em": "2026-12-13T15:39:58.000Z", "municipio": null}}
  ```

* **Error Response**  
  400 campos em falta; 401 «Email ou palavra-passe incorretos.»

* **Sample Call**

  ```bash
  curl -X POST "$API/auth/entrar" -H "Content-Type: application/json" -d '{"email": "rita.matos@heco.test", "palavra_passe": "Teste123!"}'
  ```

* **Notes**  
  Compara a palavra-passe com o hash scrypt (aceita texto nos dados de teste).

## Contentores do município

**GET** `/municipios/:id/contentores`

* **URL Params**  
  id=[inteiro]

* **Data Params**  
  nenhum

* **Success Response**  
  * **Code:** 200  
  **Content:**

  ```json
  [{"id": 1, "municipio_id": 1, "tipo": "Indiferenciado", "estado_atual": "vazio", "latitude": 38.778, "longitude": -9.102, "verificado": 1, "criado_em": "2026-12-13T15:39:58.000Z", "atualizado_em": "2026-12-13T15:39:58.000Z", "municipio": "Moscavide"}, "…"]
  ```

* **Error Response**  
  400 ID inválido; 404 município inexistente

* **Sample Call**

  ```bash
  curl -X GET "$API/municipios/1/contentores"
  ```

* **Notes**  
  Usado pelo mapa da app.

## Reportar ocorrência

**POST** `/ocorrencias`

* **URL Params**  
  nenhum

* **Data Params**  
  `multipart/form-data`: `contentor_id` [inteiro], `estado_reportado` ["médio"\|"cheio"], `latitude` e `longitude` [número], `foto` [ficheiro jpeg, png, heic ou webp, máx. 8 MB], `foto_capturada_em` [ISO 8601, opcional], `descricao` [string, opcional]

* **Success Response**  
  * **Code:** 201  
  **Content:**

  ```json
  {"id": 19, "utilizador_id": 5, "utilizador": "Rita Matos", "contentor_id": 1, "contentor": "Indiferenciado", "estado_reportado": "cheio", "prioridade": "alta", "descricao": "Sacos no chão.", "chave_armazenamento": "0d7c646b59c31b4d971b33e82014b28d.jpg", "tem_foto": 1, "latitude_reporte": 38.77801, "longitude_reporte": -9.10201, "distancia_m": 1.4, "foto_capturada_em": "2026-12-13T22:15:18.000Z", "estado_validacao": "pendente", "validada_em": null, "criado_em": "2026-12-13T22:15:18.000Z", "fiabilidade_autor": null}
  ```

* **Error Response**  
  400 sem fotografia, estado inválido ou coordenadas inválidas; 401 sem sessão; 409 reporte igual pendente; 422 a mais de 50 m do contentor ou fotografia com mais de 120 min; 429 o mesmo cidadão reportou o contentor há menos de 30 min

* **Sample Call**

  ```bash
  curl -X POST "$API/ocorrencias" -H "Authorization: Bearer <token>" -F contentor_id=1 -F estado_reportado=cheio -F latitude=38.77801 -F longitude=-9.10201 -F foto=@contentor.jpg -F "descricao=Sacos no chão."
  ```

* **Notes**  
  A API calcula a distância (haversine) entre o cidadão e o contentor e guarda-a com a posição. Transação: grava a ocorrência, marca o contentor como não verificado e cria a notificação para a equipa, que recebe também push se o Firebase estiver configurado. Limites configuráveis no `.env`: `DISTANCIA_MAXIMA_M`, `IDADE_MAXIMA_FOTO_MIN`, `INTERVALO_MINIMO_MIN`.

## Validar ocorrência

**PATCH** `/ocorrencias/:id/estado`

* **URL Params**  
  id=[inteiro]

* **Data Params**  
  `{"estado_validacao": ["aprovada"|"rejeitada"]}`

* **Success Response**  
  * **Code:** 200  
  **Content:**

  ```json
  {"id": 1, "utilizador_id": 5, "utilizador": "Rita Matos", "contentor_id": 1, "contentor": "Indiferenciado", "estado_reportado": "cheio", "prioridade": "média", "descricao": "Saco ao lado do contentor.", "chave_armazenamento": "padrao_chave", "estado_validacao": "aprovada", "criado_em": "2026-12-13T15:39:58.000Z"}
  ```

* **Error Response**  
  401; 403 perfil cidadão; 404 inexistente

* **Sample Call**

  ```bash
  curl -X PATCH "$API/ocorrencias/1/estado" -H "Authorization: Bearer <token>" -H "Content-Type: application/json" -d '{"estado_validacao": "aprovada"}'
  ```

* **Notes**  
  Ao aprovar, o contentor passa ao estado reportado e a mudança fica no histórico.

## Registar recolha

**PATCH** `/contentores/:id/estado`

* **URL Params**  
  id=[inteiro]

* **Data Params**  
  `{"estado": ["vazio"|"médio"|"cheio"]}`

* **Success Response**  
  * **Code:** 200  
  **Content:**

  ```json
  {"id": 1, "municipio_id": 1, "tipo": "Indiferenciado", "estado_atual": "vazio", "latitude": 38.778, "longitude": -9.102, "verificado": 1, "criado_em": "2026-12-13T15:39:58.000Z", "atualizado_em": "2026-12-13T15:39:58.000Z", "municipio": "Moscavide"}
  ```

* **Error Response**  
  400 estado inválido; 401; 403; 404

* **Sample Call**

  ```bash
  curl -X PATCH "$API/contentores/1/estado" -H "Authorization: Bearer <token>" -H "Content-Type: application/json" -d '{"estado": "vazio"}'
  ```

* **Notes**  
  A app envia «vazio» quando o operador toca em «Recolhido».

## Histórico de um contentor

**GET** `/historico/contentor/:id`

* **URL Params**  
  id=[inteiro]

* **Data Params**  
  nenhum

* **Success Response**  
  * **Code:** 200  
  **Content:**

  ```json
  [{"id": 4, "contentor_id": 1, "estado": "cheio", "criado_em": "2026-12-13T15:39:58.000Z", "tipo": "Indiferenciado", "municipio": "Moscavide"}, "…"]
  ```

* **Error Response**  
  nenhum específico

* **Sample Call**

  ```bash
  curl -X GET "$API/historico/contentor/1"
  ```

* **Notes**  
  Do mais recente para o mais antigo.

## As minhas ocorrências

**GET** `/ocorrencias?utilizador_id=:id`

* **URL Params**  
  utilizador_id, estado_validacao, prioridade (opcionais)

* **Data Params**  
  nenhum

* **Success Response**  
  * **Code:** 200  
  **Content:**

  ```json
  [{"id": 1, "utilizador_id": 5, "utilizador": "Rita Matos", "contentor_id": 1, "contentor": "Indiferenciado", "estado_reportado": "cheio", "prioridade": "média", "descricao": "Saco ao lado do contentor.", "chave_armazenamento": "padrao_chave", "estado_validacao": "aprovada", "criado_em": "2026-12-13T15:39:58.000Z"}]
  ```

* **Error Response**  
  nenhum específico

* **Sample Call**

  ```bash
  curl -X GET "$API/ocorrencias?utilizador_id=5"
  ```

* **Notes**  
  Usado no separador Histórico do cidadão.

## Notificações

**GET** `/notificacoes`

* **URL Params**  
  nenhum

* **Data Params**  
  nenhum

* **Success Response**  
  * **Code:** 200  
  **Content:**

  ```json
  [{"id": 1, "contentor_id": 1, "mensagem": "Contentor cheio. É necessária recolha.", "entregue_em": null, "criado_em": "2026-12-13T15:39:58.000Z", "contentor": "Indiferenciado", "municipio": "Moscavide"}]
  ```

* **Error Response**  
  nenhum específico

* **Sample Call**

  ```bash
  curl -X GET "$API/notificacoes"
  ```

* **Notes**  
  Ordenadas da mais recente para a mais antiga.

## Criar contentor

**POST** `/contentores`

* **URL Params**  
  nenhum

* **Data Params**  
  `{"municipio_id": [inteiro], "tipo": [string], "estado_atual": [estado], "latitude": [número], "longitude": [número]}`

* **Success Response**  
  * **Code:** 201  
  **Content:**

  ```json
  {"id": 4, "municipio_id": 1, "tipo": "Vidro", "estado_atual": "vazio", "latitude": 38.779, "longitude": -9.102, "verificado": 1, "criado_em": "2026-12-13T15:39:58.000Z", "atualizado_em": "2026-12-13T15:39:58.000Z", "municipio": "Moscavide"}
  ```

* **Error Response**  
  400 dados inválidos; 401; 403 perfil sem permissão

* **Sample Call**

  ```bash
  curl -X POST "$API/contentores" -H "Authorization: Bearer <token>" -H "Content-Type: application/json" -d '{"municipio_id": 1, "tipo": "Vidro", "estado_atual": "vazio", "latitude": 38.779, "longitude": -9.102}'
  ```

* **Notes**  
  Grava também o estado inicial no histórico.

## Contentor pelo código do QR

**GET** `/contentores/codigo/:codigo`

* **URL Params**  
  `codigo=[HECO-0001]`

* **Data Params**  
  nenhum

* **Success Response**  
  * **Code:** 200  
  **Content:**

  ```json
  {"id": 1, "municipio_id": 1, "codigo": "HECO-0001", "tipo": "Indiferenciado", "estado_atual": "vazio", "latitude": 38.778, "longitude": -9.102, "verificado": 1, "criado_em": "2026-12-13T22:15:15.000Z", "atualizado_em": "2026-12-13T22:15:15.000Z", "municipio": "Moscavide"}
  ```

* **Error Response**  
  404 «Não existe nenhum contentor com este código.»

* **Sample Call**

  ```bash
  curl "$API/contentores/codigo/HECO-0001"
  ```

* **Notes**  
  Usado pelo leitor de QR e pela introdução manual do código. O código é gerado ao criar o contentor (HECO- e o id com 4 dígitos).

## Previsão de enchimento

**GET** `/contentores/:id/previsao`

* **URL Params**  
  `id=[inteiro]`

* **Data Params**  
  nenhum

* **Success Response**  
  * **Code:** 200  
  **Content:**

  ```json
  {"contentor_id": 1, "metodo": "regra dos trapézios + método da bisseção", "estado": "previsto", "ciclos": 6, "k": 0.02440455549222472, "previsto_em": "2026-12-15T06:17:17.659Z", "janela_inicio": "2026-12-15T03:54:33.596Z", "janela_fim": "2026-12-15T08:35:06.409Z", "iteracoes": 12}
  ```

* **Error Response**  
  404 contentor inexistente; sem ciclos suficientes devolve 200 com `"estado": "sem dados"`

* **Sample Call**

  ```bash
  curl "$API/contentores/1/previsao"
  ```

* **Notes**  
  Ciclos vazio a cheio do histórico; perfil horário dos reportes do município nos últimos 120 dias; carga pela regra dos trapézios (nós de 15 min) e instante de enchimento pelo método da bisseção (tolerância 5 min). Estados: previsto, cheio, sem dados, pode estar cheio, sem previsão.

## Indicadores

**GET** `/indicadores?municipio_id=:id&dias=:n`

* **URL Params**  
  `municipio_id` e `dias` (opcionais, 30 por omissão)

* **Data Params**  
  nenhum

* **Success Response**  
  * **Code:** 200  
  **Content:**

  ```json
  {"periodo_dias": 30, "contentores_por_estado": {"vazio": 4}, "ocorrencias_por_validacao": {"aprovada": 19}, "taxa_aprovacao": 100, "minutos_medios_ate_validar": 0, "horas_cheio_ate_recolha": {"recolhas": 19, "media": 4, "mediana": 4}, "mais_vezes_cheios": [{"contentor_id": 1, "codigo": "HECO-0001", "tipo": "Indiferenciado", "vezes": 7}, {"contentor_id": 2, "codigo": "HECO-0002", "tipo": "Papel e Cartão", "vezes": 6}, {"contentor_id": 3, "codigo": "HECO-0003", "tipo": "Embalagens", "vezes": 6}]}
  ```

* **Error Response**  
  401 sem sessão; 403 cidadão

* **Sample Call**

  ```bash
  curl "$API/indicadores?municipio_id=1" -H "Authorization: Bearer <token>"
  ```

* **Notes**  
  Contentores por estado, ocorrências por validação, taxa de aprovação, minutos médios até validar, horas entre cheio e recolha (média e mediana) e contentores mais vezes cheios.

## Registar telemóvel para push

**POST** `/dispositivos`

* **URL Params**  
  nenhum

* **Data Params**  
  `{"token": [string FCM], "plataforma": ["android"|"ios"|"web"]}`

* **Success Response**  
  * **Code:** 204  
  **Content:**

  ```json
  (sem conteúdo)
  ```

* **Error Response**  
  400 token em falta; 401 sem sessão

* **Sample Call**

  ```bash
  curl -X POST "$API/dispositivos" -H "Authorization: Bearer <token>" -H "Content-Type: application/json" -d '{"token": "<token FCM>", "plataforma": "android"}'
  ```

* **Notes**  
  A app regista o telemóvel depois do login. O envio usa a conta de serviço indicada em `FIREBASE_SERVICE_ACCOUNT`; tokens inválidos são apagados. Sem Firebase configurado, o push não é enviado.

## Eliminar a própria conta

**DELETE** `/auth/eu`

* **URL Params**  
  nenhum

* **Data Params**  
  nenhum

* **Success Response**  
  * **Code:** 204  
  **Content:**

  ```json
  (sem conteúdo)
  ```

* **Error Response**  
  401 sem sessão; 403 contas da equipa (eliminadas pelo administrador)

* **Sample Call**

  ```bash
  curl -X DELETE "$API/auth/eu" -H "Authorization: Bearer <token>"
  ```

* **Notes**  
  Transação: anonimiza nome e email, apaga a palavra-passe e os telemóveis registados e desativa a conta. Os reportes ficam, sem autor identificável. O token deixa de valer.
