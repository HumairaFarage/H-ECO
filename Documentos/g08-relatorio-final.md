# H-ECO · Relatório final (3.ª entrega)

**IADE · Faculdade de Design, Tecnologia e Comunicação · Universidade Europeia**
Projeto Multidisciplinar Mobile · Licenciatura em Engenharia Informática · 2026/2027 · 3.º semestre

**Grupo VIII (g08):** Humaira Farage Bemat (20250997) · Margarida Patrícia Sumbo (20252385) · Tiago João Hora Inácio (20252137)

**Docentes:** Fábio Guilherme · João Pedro Monge · Miguel Boavida · Paula Neves · Nathan Campos e Pedro Rosa · André Torcato e Ricardo Sousa

**Repositório:** https://github.com/humayrafarage786-ship-it/github-projects · Versão PDF: [g08-relatorio-final.pdf](g08-relatorio-final.pdf)

## Índice

1. [Contribuição de cada elemento](#1-contribuição-de-cada-elemento)
2. [A app e o problema](#2-a-app-e-o-problema)
3. [Objetivos e motivação](#3-objetivos-e-motivação)
4. [Público-alvo](#4-público-alvo)
5. [Pesquisa de mercado](#5-pesquisa-de-mercado)
6. [Solução implementada](#6-solução-implementada)
7. [Planeamento e calendarização final](#7-planeamento-e-calendarização-final)
8. [Autoavaliação](#8-autoavaliação)
9. [Bibliografia](#9-bibliografia)

Anexos: A Dicionário de dados · B Guia de dados · C Documentação REST ([api-rest.md](api-rest.md)) · D Testes realizados. Manual do utilizador: [g08-manual-utilizador.pdf](g08-manual-utilizador.pdf).

**Sobre este relatório.** Segue a estrutura do ponto 9.4 do briefing. Descreve a solução tal como está no código final (versão 1.1 de 13/12/2026: app Flutter, API Node.js e base de dados MySQL, com o módulo de previsão). A versão 1.1 foi testada no dia 13/12/2026 com o teste automático da API e com a app a correr no navegador e no emulador Android Pixel 8 (Anexo D). Em cada ponto distingue o que está feito, o que está parcial e o que ficou por fazer. A autoavaliação está no capítulo 8.

| 31 endpoints REST | 7 tabelas MySQL | 9 ecrãs Flutter | SUS 95 (protótipo) |
|---|---|---|---|

## 1. Contribuição de cada elemento

Percentagem de cada elemento em cada tarefa principal. Cada linha soma 100 %.

**Distribuição confirmada pelo grupo.** Cada área teve um responsável (60 %), um elemento de apoio (30 %) e o terceiro elemento (10 %), como definido no relatório intermédio (secção 16.4); a gestão, a análise e as apresentações foram partilhadas por igual.

| Tarefa                                                       | Humaira | Margarida | Tiago | Total |
|--------------------------------------------------------------|---------|-----------|-------|-------|
| Gestão, relatórios e GitHub Projects (rotativo)              | 34 %    | 33 %      | 33 %  | 100 % |
| Análise: contexto, mercado, requisitos e casos de utilização | 34 %    | 33 %      | 33 %  | 100 % |
| UI/UX: pesquisa, Figma e testes de usabilidade               | 30 %    | 60 %      | 10 %  | 100 % |
| Base de dados (modelo ER, scripts SQL)                       | 10 %    | 30 %      | 60 %  | 100 % |
| API REST (Node.js)                                           | 10 %    | 30 %      | 60 %  | 100 % |
| App Flutter                                                  | 60 %    | 10 %      | 30 %  | 100 % |
| Previsão de enchimento (modelo, implementação e testes)      | 0 %     | 70 %      | 30 %  | 100 % |
| Apresentações, vídeo e poster                                | 34 %    | 33 %      | 33 %  | 100 % |

## 2. A app e o problema

O H-ECO liga quem encontra um contentor cheio a quem o recolhe. O cidadão escolhe o contentor no mapa e indica o estado; o operador valida o reporte e regista a recolha.

O problema é o intervalo entre o momento em que um contentor fica cheio e o momento em que a equipa municipal recebe informação concreta sobre esse contentor. Os números públicos mostram que o tema é percebido e recorrente:

+10,5 %

reclamações sobre lixo urbano no Portal da Queixa até 30/07/2026, face ao mesmo período de 2025 (Castro, 2026)

75,4 %

das ocorrências da app Na Minha Rua LX entre 2017 e 2023 são de higiene urbana (Barbedo, 2024)

13 em 15

participantes do nosso questionário nunca avisaram a câmara ou a junta de um contentor cheio

Estes números medem queixas, não contentores cheios. Os canais existentes recebem a queixa, mas não identificam o contentor nem guardam o seu estado; os sistemas com sensores fazem-no, mas exigem hardware em cada contentor. O H-ECO situa-se entre os dois: cada reporte fica ligado a um contentor concreto e é validado por um operador.

**Palavras-chave:** higiene urbana; resíduos urbanos; participação cívica; geolocalização; Flutter; API REST; MySQL.

## 3. Objetivos e motivação

A pergunta do projeto: o reporte cidadão, validado por quem recolhe, dá informação útil ao nível do contentor, sem custo de hardware? A tabela mostra os objetivos da proposta e o que foi possível medir.

| ID     | Objetivo e critério da proposta                           | Resultado                                                                                                                                                                                                                | Estado              |
|--------|-----------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|---------------------|
| **O1** | Reporte rápido: mediana ≤ 30 s                            | Medido no protótipo Figma com 3 cidadãos: 45 s, 24 s e 46 s (mediana 45 s). Não medido na app.                                                                                                                           | não cumprido        |
| **O2** | Notificação push ≤ 60 s                                   | Cada reporte médio ou cheio cria uma notificação, que a app lista, e o envio push por Firebase Cloud Messaging está programado na API e na app. O push não foi testado: falta criar o projeto Firebase.                  | parcial             |
| **O3** | Medir o tempo cheio até à recolha                         | Cada mudança de estado fica no histórico com data e hora; a consulta Q5 de `queries.sql` calcula o tempo até à recolha. Falta histórico real para o medir.                                                               | parcial             |
| **O4** | Previsão melhor do que a baseline                         | Implementado, ligado à API e mostrado no detalhe do contentor. Com dados simulados, o modelo erra menos do que a baseline em 72 % de 200 cidades simuladas, com um ganho médio de 0,26 h. Falta validar com dados reais. | parcial             |
| **O5** | 100 % dos reportes fora do raio ou em cooldown rejeitados | A API rejeita reportes a mais de 50 m (422), com foto com mais de 120 min (422), em cooldown de 30 min (429) e repetidos pendentes (409). Todos os casos testados foram rejeitados (Anexo D).                            | cumprido nos testes |
| **O6** | Encontrar alternativa ≤ 45 s                              | No protótipo: 8 s e 27 s, mas os participantes chegaram a um contentor de outro tipo de resíduo.                                                                                                                         | parcial             |

A motivação mantém-se: dar ao cidadão uma forma rápida de avisar e à equipa de recolha uma lista de contentores verificados. A versão 1.1 prova o circuito completo, reporte com foto e GPS, validação, recolha e histórico, entre a app, a API e a base de dados; as medições de tempo com utilizadores ficaram no protótipo.

## 4. Público-alvo

Dois perfis usam a app no dia a dia; dois perfis municipais gerem os dados através da API.

#### Cidadão

Residente ou trabalhador em zona urbana. Reporta pontualmente, muitas vezes com um saco na mão, e precisa de um fluxo curto. Persona: **Rita Matos**, 34 anos, Arroios. No questionário (15 pessoas), 14 tinham encontrado um contentor cheio nos últimos 3 meses e 10 avisariam mais se soubessem que alguém vai recolher.

#### Operador de recolha

Trabalhador de campo, com telemóvel de serviço, por vezes com luvas. Precisa de saber que contentores estão mesmo cheios. Persona: **Joaquim Ferreira**, 52 anos, Almada. Na app, o perfil operador tem o separador «Recolha» em vez do histórico.

#### Gestor municipal e administrador

Gerem contentores, utilizadores e notificações através da API, com permissões por perfil (secção 6.6). Não têm ecrãs próprios na app.

#### Cidadão sénior

Persona **António Lopes**, 69 anos, Benfica: vê mal letra pequena. Ficou por validar, porque nenhum participante dos testes tinha 60 ou mais anos.

## 5. Pesquisa de mercado

Nenhuma solução analisada liga o reporte cidadão a um contentor identificado e validado na recolha, sem sensores.

| Solução                       | Origem do estado                    | Reporte cidadão     | Identifica o contentor | Verificação                         |
|-------------------------------|-------------------------------------|---------------------|------------------------|-------------------------------------|
| **Sensoneo Citizen App**      | Sensores                            | Sim, com fotografia | Sim                    | Medição por sensor                  |
| **Piloto de Portimão (2020)** | Sensores na frota e nos contentores | Não referido        | Sim                    | Rotas por capacidade                |
| **Na Minha Rua LX**           | Ocorrência                          | Sim, genérico       | Não                    | Encaminhamento municipal            |
| **A Minha Rua**               | Ocorrência                          | Sim, genérico       | Não                    | Depende da adesão local             |
| **FixMyStreet**               | Ocorrência                          | Sim, genérico       | Não                    | Encaminhamento à autarquia          |
| **H-ECO**                     | Reporte cidadão validado            | Sim, por contentor  | Sim, no mapa           | Aprovação pelo operador e histórico |

O H-ECO não substitui sensores: depende da participação, por isso a app mostra sempre há quanto tempo foi atualizado cada contentor.

## 6. Solução implementada

Uma app Flutter para cidadão e operador, uma API REST em Node.js/Express e uma base de dados MySQL 8, com arquitetura MVC no servidor e camadas separadas na app.

### 6.1 Descrição genérica

O cidadão cria conta e inicia sessão. No mapa (Google Maps) vê os contentores do município com a cor e o ícone do estado. Ao tocar num contentor abre o detalhe, com o tipo, o estado e há quanto tempo foi atualizado, e pode reportar em 3 passos: estado, observação opcional e revisão. A ocorrência fica **pendente** e, se o estado for médio ou cheio, a API cria uma notificação para a equipa.

O operador vê no separador «Recolha» as ocorrências pendentes, que aprova ou rejeita, e os contentores médios e cheios, por esta ordem. Ao aprovar, o contentor passa ao estado reportado; ao tocar em «Recolhido», volta a «Disponível». Cada mudança fica no histórico.

![](img/ciclo.svg)

Figura 1. Circuito implementado: reporte, validação, mudança de estado e recolha.

### 6.2 Enquadramento nas unidades curriculares

| Unidade curricular                 | Contributo realizado                                                                                                                                                                                                       |
|------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Programação de Dispositivos Móveis | App Flutter/Dart (9 ecrãs, 6 modelos, serviço de API); API REST em Node.js/Express com 31 endpoints; testes unitários da API                                                                                               |
| Bases de Dados                     | Modelo ER e base `heco` com 7 tabelas, chaves estrangeiras, ENUM e limite do município em MULTIPOLYGON (SRID 4326); transações na API                                                                                      |
| Redes e Comunicação de Dados       | Cliente-servidor HTTP/JSON, CORS, autenticação por token Bearer assinado (HMAC-SHA256) e verificação de perfil                                                                                                             |
| Interfaces e Usabilidade           | Questionário (15 pessoas), avaliação heurística (20 problemas), Web Style Guide, protótipo Hi-Fi no Figma e teste com 3 cidadãos (SUS médio 95)                                                                            |
| Matemática Discreta                | Previsão de enchimento implementada no módulo `previsao`: regra dos trapézios, método da bisseção, mediana e quartis, avaliação por Monte Carlo (secção 6.12). O teste de ponto no polígono usa o algoritmo de ray casting |
| Projeto de Desenvolvimento Móvel   | Proposta v1 e v2, relatório intermédio, BD Report, este relatório, GitHub                                                                                                                                                  |

### 6.3 Requisitos técnicos finais

- **Telemóvel:** Android com ligação de dados. A app usa Google Maps, o que exige uma chave da API Google Maps no `AndroidManifest.xml`.
- **Servidor:** Node.js com suporte a módulos ES (testado com Node 22) e MySQL 8.0. O pacote `mysql` exige utilizador com `mysql_native_password`.
- **Configuração:** ficheiro `.env` com `PORT`, `DB_HOST`, `DB_USER`, `DB_PASSWORD`, `DB_NAME` e `SEGREDO_TOKEN`. Na app, o endereço da API passa por `--dart-define=API_URL`.
- **Rede:** o Android bloqueia HTTP sem cifra (`usesCleartextTraffic="false"`): na demonstração, a API tem de estar em HTTPS ou a exceção tem de ser configurada.

### 6.4 Arquitetura da solução

![](img/arch.svg)

Figura 2. Arquitetura implementada. A API segue MVC: rotas, middleware de sessão e perfil, controladores (validação) e modelos (SQL e transações).

As regras que mexem em mais de uma tabela correm numa transação na API: criar uma ocorrência (verifica duplicados, grava, marca o contentor como não verificado e cria a notificação) e aprovar uma ocorrência (atualiza o contentor com `SELECT … FOR UPDATE` e grava o histórico).

### 6.5 Tecnologias utilizadas

| Camada      | Tecnologias                                                                       |
|-------------|-----------------------------------------------------------------------------------|
| Mobile      | Flutter, Dart, `http`, `google_maps_flutter`, Material 3                          |
| Backend     | Node.js, Express 5, `mysql`, `dotenv`; `node:crypto` (scrypt e HMAC); `node:test` |
| Dados       | MySQL 8 (utf8mb4, MULTIPOLYGON, ST_AsGeoJSON)                                     |
| Ferramentas | GitHub, GitHub Projects, Figma, DBeaver, VS Code, Android Studio                  |

### 6.6 Casos de utilização (versão atualizada)

| ID       | Caso e ator                               | Fluxo implementado                                                                                                                                                                                                                                                                                                    | Estado |
|----------|-------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|--------|
| **UC01** | **Reportar estado** (core) · cidadão      | Mapa ou «Ler QR» → contentor → «Reportar ocorrência» → passo 1 médio ou cheio → passo 2 fotografia e posição GPS, com observação opcional → passo 3 rever e enviar. **Alternativos:** a mais de 50 m, o envio fica bloqueado; sem rede, o reporte fica na fila e é enviado depois; reporte repetido, erro 409 ou 429. | feito  |
| **UC02** | **Validar e recolher** · operador         | Recolha → ocorrências pendentes: Aprovar ou Rejeitar → contentores médios e cheios: «Recolhido». **Alternativo:** perfil sem permissão, erro 403.                                                                                                                                                                     | feito  |
| **UC03** | **Consultar o mapa** · cidadão e operador | Mapa do município onde o utilizador está, marcadores por estado, filtro por tipo de resíduo e legenda; detalhe com código, tipo, estado, última atualização e previsão de enchimento.                                                                                                                                 | feito  |
| **UC04** | **Criar conta e entrar** · todos          | Registo cria sempre cidadão; login devolve token de 7 dias, guardado no telemóvel para a sessão continuar.                                                                                                                                                                                                            | feito  |
| **UC05** | **Consultar os meus reportes** · cidadão  | Histórico com o estado de validação: pendente, aprovada ou rejeitada.                                                                                                                                                                                                                                                 | feito  |
| **UC06** | **Ver notificações** · todos              | Lista das notificações; o cidadão vê as dos contentores que reportou.                                                                                                                                                                                                                                                 | feito  |
| **UC07** | **Gerir dados** · gestor e administrador  | Pela API: criar, editar e remover contentores e utilizadores; criar e remover notificações.                                                                                                                                                                                                                           | a mais |
| **UC08** | **Eliminar a conta** · cidadão            | Perfil → «Eliminar a minha conta» → confirmação. A API anonimiza nome e email, apaga a palavra-passe e os telemóveis registados; os reportes ficam sem autor identificável.                                                                                                                                           | feito  |

### 6.7 Diagrama de classes (versão atualizada)

![](img/classes.svg)

Figura 3. Diagrama de classes da app Flutter (classes e relações).

### 6.8 Dicionário de dados e modelo ER

![](img/er.svg)

Figura 4. Modelo entidade-relação da base `heco`. Os atributos estão no Anexo A.

Face ao modelo do BD Report, a versão final passa os nomes para português, troca *provinces* por **distritos**, guarda a palavra-passe como hash scrypt (`hash_palavra_passe`), acrescenta `contentores.verificado` (falso enquanto há uma ocorrência por validar) e usa `DOUBLE` nas coordenadas, o que resolve o limite de DECIMAL(10,8) na longitude.

### 6.9 Guia de dados

O script `h_eco-moscavide.sql` cria a base e insere 12 registos de teste numa zona de Moscavide: 1 distrito, 1 município com o limite em polígono, 3 contentores (indiferenciado, papel e cartão, embalagens), 4 utilizadores (um por perfil) e 3 registos de histórico. Os detalhes estão no Anexo B.

### 6.10 Documentação REST

Base `/api`, 31 endpoints em 7 recursos, no formato Bocoup. Anexo C e [Documentos/api-rest.md](api-rest.md) no repositório.

### 6.11 Manual do utilizador

Ficheiro [Documentos/g08-manual-utilizador.pdf](g08-manual-utilizador.pdf) no repositório: instalar, criar conta, reportar, acompanhar, validar e recolher.

### 6.12 Previsão de enchimento

O módulo `heco-backend/previsao` implementa o modelo do relatório intermédio: o nível desde a última recolha é L(t) = k·∫ w(τ) dτ, com w o perfil horário (média 1) e k o ritmo do contentor; a previsão é a raiz de F(t) = L(t) − 1. O integral usa a regra dos trapézios com nós de 15 min; k é a mediana dos últimos 8 ciclos e a janela usa os quartis; a raiz é encontrada por bisseção em 14 dias, até 5 min (12 iterações). Os resultados, com dados simulados (30 contentores × 12 ciclos), estão no Anexo D.4.

## 7. Planeamento e calendarização final

A API e a ligação da app atrasaram face à proposta v1 e concentraram-se nas semanas 9 a 11; a previsão só foi implementada na semana 14, com dados simulados.

![](img/gantt.svg)

Figura 5. Gantt final, semanas 1 a 14 (S1 começa a 07/09/2026). As barras «realizado» foram reconstituídas a partir dos commits e das datas dos ficheiros.

| Área                                 | Responsável      | Apoio     |
|--------------------------------------|------------------|-----------|
| Base de dados e API                  | Tiago            | Margarida |
| App Flutter                          | Humaira          | Tiago     |
| UI/UX, Figma e testes de usabilidade | Margarida        | Humaira   |
| Previsão (Matemática Discreta)       | Margarida        | Tiago     |
| Documentação e GitHub Projects       | Rotativo semanal | Todos     |

## 8. Autoavaliação

Na versão 1.1, o H-ECO cumpre o circuito central e as funções do telemóvel que faltavam: fotografia, GPS com a regra dos 50 m, QR, previsão na app, indicadores, fila offline e eliminação da conta. Ficam por provar o push (falta o projeto Firebase), o teste num telemóvel físico e as metas de tempo com utilizadores reais.

### 8.1 Requisitos funcionais

| RF   | Requisito                                   | Estado  | Nota                                                                            |
|------|---------------------------------------------|---------|---------------------------------------------------------------------------------|
| RF01 | Registo e autenticação                      | feito   | Token de 7 dias guardado no telemóvel; scrypt, sem palavras-passe em texto      |
| RF02 | Mapa com estado, tipo, atualização e filtro | feito   | Filtro por tipo; município escolhido pelo GPS                                   |
| RF03 | Identificar contentor por QR ou código      | feito   | Código HECO-0001 em QR e escrito à mão; leitura com a câmara não testada        |
| RF04 | Reportar médio ou cheio, com foto e GPS     | feito   | Só médio ou cheio; foto obrigatória; testado no navegador e no emulador Android |
| RF05 | Validar proximidade e limitar repetidos     | feito   | 50 m, idade da foto, cooldown de 30 min, repetidos e fiabilidade do autor       |
| RF06 | Notificar os operadores                     | parcial | Notificação na app feita; push programado, não testado                          |
| RF07 | Lista do operador por prioridade            | feito   | Cheios antes de médios, com foto, distância e fiabilidade                       |
| RF08 | Registar recolha                            | feito   | Validação separada (aprovar ou rejeitar) em vez de «Estava cheio?»              |
| RF09 | Eliminar conta e anonimizar                 | feito   | Anonimização numa transação; testado na API                                     |
| RF10 | Histórico do cidadão                        | feito   | Com estado de validação                                                         |
| RF11 | Previsão de enchimento                      | feito   | Endpoint e cartão no detalhe; avaliada só com dados simulados                   |
| RF12 | Indicadores                                 | feito   | Endpoint e ecrã para a equipa                                                   |
| RF13 | Fila offline                                | parcial | Programada (até 5 reportes); não testada sem rede                               |
| RF14 | Endpoints de administração                  | a mais  | Era Could; feito com permissões por perfil                                      |

### 8.2 O que não foi feito e porquê

- **Teste do push e da app num telemóvel.** O envio por Firebase Cloud Messaging está programado na API e na app, mas o projeto Firebase não foi criado a tempo; sem ele, as notificações ficam só dentro da app. A versão 1.1 foi testada no navegador e no emulador Android (Pixel 8, com localização simulada), não num telemóvel físico; a leitura de um QR impresso com a câmara e a fila offline não foram testadas.
- **Metas de tempo O1 e O6 com utilizadores reais.** Só foram medidas no protótipo Figma (Anexo D.3). Não houve teste de usabilidade com a app nem com operadores, por isso não as damos como cumpridas.
- **Previsão com dados reais.** O modelo corre na API e aparece na app, mas a comparação com a baseline usa dados simulados: verifica a implementação, não a qualidade do modelo.
- **Procedimentos, trigger, evento e vistas** previstos para a BD v2. As regras ficaram em transações na API, o que funciona mas não garante as mesmas regras a quem escreva diretamente na base de dados.

### 8.3 O que foi feito a mais ou alterado

- **Validação pelo operador** (aprovar ou rejeitar cada ocorrência) em vez da pergunta «Estava cheio?» na recolha. É mais simples de usar, mas separa a validação da recolha.
- **Limite geográfico do município** em MULTIPOLYGON, lido pela API em GeoJSON, com verificação de ponto no polígono e testes unitários.
- **Simulador e Monte Carlo** para avaliar a previsão: 200 cidades simuladas com padrão horário e 200 sem padrão. Os testes automáticos da API passaram de 7 para 15 testes unitários e um teste de integração com 46 pedidos, todos a passar.
- **Administração pela API** (RF14), com três perfis de gestão.
- **Tecnologia:** Google Maps em vez de OpenStreetMap; token próprio assinado com HMAC-SHA256 em vez de JWT; scrypt em vez de bcrypt; nomes em português no modelo de dados.

### 8.4 Verificação da versão final

A verificação da versão de 17/11/2026 (API contra o script da base de dados, pedido a pedido) encontrou cinco problemas. Foram todos corrigidos na versão 1.1 e verificados de novo no dia 13/12/2026 (Anexo D):

| \#  | Problema encontrado em 17/11                                                                | Correção na versão 1.1                                                                                    | Estado    |
|-----|---------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------------|-----------|
| 1   | A validação do limite do município não era chamada ao criar ou editar contentores.          | Chamada em criar e editar; teste com contentor fora do limite: 400.                                       | corrigido |
| 2   | `GET /api/utilizadores` e `GET /api/ocorrencias` respondiam sem sessão, com nomes e emails. | Exigem sessão; o cidadão só vê os seus reportes; a lista de utilizadores é só para a gestão.              | corrigido |
| 3   | Valores fora do ENUM devolviam 500 em vez de 400.                                           | Validados antes da base de dados: 400.                                                                    | corrigido |
| 4   | A API aceitava palavras-passe em texto, por compatibilidade com o script de dados.          | Script com hashes scrypt; a API deixou de aceitar texto.                                                  | corrigido |
| 5   | O manifesto Android não tinha a chave do Google Maps e bloqueava HTTP.                      | Chave lida de `local.properties`, permissões de câmara, GPS e notificações, HTTP permitido na rede local. | corrigido |

### 8.5 Síntese

O que correu bem: o modelo de dados e a API estão coerentes e testados; a app cobre os dois perfis; o design partiu de dados de utilizadores reais (questionário e testes) e não de suposições. O que correu mal: a API atrasou e as funções do telemóvel, que eram o que distinguia o H-ECO, só ficaram prontas na versão 1.1, no fim do semestre, sem tempo para as testar com utilizadores e operadores. Se recomeçássemos, ligaríamos a app a uma API mínima logo na semana 5 e acrescentaríamos funções por cima.

**Trabalho futuro**, por ordem: criar o projeto Firebase e testar o push; testar a app num telemóvel Android físico e num iPhone; medir O1 e O6 com cidadãos e operadores reais; validar a previsão com semanas de dados reais; passar as regras principais para procedimentos e triggers na base de dados.

## 9. Bibliografia

Barbedo, R. (2024, 16 de julho). Higiene urbana é, de longe, a principal preocupação de quem vive em Lisboa. *Time Out Lisboa*. https://www.timeout.pt/lisboa/pt/noticias/higiene-urbana-e-de-longe-a-principal-preocupacao-de-quem-vive-em-lisboa-071624

Bocoup. (s.d.). *Documenting your API*. https://bocoup.com/blog/documenting-your-api

Brooke, J. (1996). SUS: A "quick and dirty" usability scale. Em P. W. Jordan et al. (Eds.), *Usability evaluation in industry* (pp. 189-194). Taylor & Francis.

Burden, R. L., & Faires, J. D. (2011). *Numerical analysis* (9.ª ed.). Brooks/Cole.

Castro, F. (2026, 11 de agosto). Queixas sobre lixo urbano aumentam 10,5%. Lisboa lidera reclamações. *ECO*. https://eco.sapo.pt/2026/08/11/queixas-sobre-lixo-urbano-aumentam-105-lisboa-lidera-reclamacoes/

Google. (s.d.). *Google Maps for Flutter*. https://pub.dev/packages/google_maps_flutter

Município de Lisboa. (s.d.). *NaMinhaRua LX* \[Aplicação móvel\]. App Store.

mySociety. (s.d.). *FixMyStreet*. https://www.fixmystreet.com

Nielsen, J. (1994). *10 usability heuristics for user interface design*. Nielsen Norman Group.

OpenJS Foundation. (s.d.). *Express 5.x API reference*. https://expressjs.com/

Oracle. (s.d.). *MySQL 8.0 reference manual*. https://dev.mysql.com/doc/refman/8.0/en/

Postal do Algarve. (2020, 6 de agosto). Portimão: gestão dos resíduos urbanos com tecnologia inovadora.

Regulamento (UE) 2016/679 (Regulamento Geral sobre a Proteção de Dados). *Jornal Oficial da União Europeia*, L 119.

Sensoneo. (s.d.). *Citizen app*. https://www.sensoneo.com/products/citizen-app/

## Anexo A · Dicionário de dados

Base `heco` (utf8mb4, utf8mb4_unicode_ci, InnoDB). Identificadores INT AUTO_INCREMENT; datas TIMESTAMP com CURRENT_TIMESTAMP; chaves estrangeiras com a ação por omissão (RESTRICT).

### distritos

Distritos (nível acima do município)

| Coluna | Tipo       | Restrições         | Descrição        |
|--------|------------|--------------------|------------------|
| `id`   | `INT`      | PK, AUTO_INCREMENT | Identificador    |
| `nome` | `LONGTEXT` | NOT NULL           | Nome do distrito |

### municipios

Municípios e o seu limite geográfico

| Coluna          | Tipo           | Restrições                  | Descrição                          |
|-----------------|----------------|-----------------------------|------------------------------------|
| `id`            | `INT`          | PK, AUTO_INCREMENT          | Identificador                      |
| `distrito_id`   | `INT`          | NOT NULL, FK distritos(id)  | Distrito                           |
| `nome`          | `LONGTEXT`     | NOT NULL                    | Nome do município                  |
| `limite`        | `MULTIPOLYGON` | NOT NULL, SRID 4326         | Limite; a API devolve-o em GeoJSON |
| `criado_em`     | `TIMESTAMP`    | DEFAULT CURRENT_TIMESTAMP   | Criação                            |
| `atualizado_em` | `TIMESTAMP`    | ON UPDATE CURRENT_TIMESTAMP | Última alteração                   |

### contentores

Contentores, com o estado atual e a posição

| Coluna          | Tipo                            | Restrições                  | Descrição                                               |
|-----------------|---------------------------------|-----------------------------|---------------------------------------------------------|
| `id`            | `INT`                           | PK, AUTO_INCREMENT          | Identificador                                           |
| `municipio_id`  | `INT`                           | NOT NULL, FK municipios(id) | Município responsável                                   |
| `codigo`        | `VARCHAR(20)`                   | UNIQUE                      | Código do QR (ex.: HECO-0001), gerado ao criar          |
| `tipo`          | `LONGTEXT`                      | NULL                        | Tipo de resíduo (ex.: Embalagens)                       |
| `estado_atual`  | `ENUM('vazio','médio','cheio')` | NOT NULL, DEFAULT 'vazio'   | Estado atual; na app, «vazio» aparece como «Disponível» |
| `latitude`      | `DOUBLE`                        | NOT NULL                    | Latitude (WGS84)                                        |
| `longitude`     | `DOUBLE`                        | NOT NULL                    | Longitude (WGS84)                                       |
| `verificado`    | `BOOLEAN`                       | NOT NULL, DEFAULT TRUE      | Falso enquanto há ocorrência por validar                |
| `criado_em`     | `TIMESTAMP`                     | DEFAULT CURRENT_TIMESTAMP   | Criação                                                 |
| `atualizado_em` | `TIMESTAMP`                     | ON UPDATE CURRENT_TIMESTAMP | Última alteração; a app mostra «há X min»               |

### utilizadores

Contas de cidadãos e da equipa municipal

| Coluna               | Tipo                                                            | Restrições                  | Descrição                                |
|----------------------|-----------------------------------------------------------------|-----------------------------|------------------------------------------|
| `id`                 | `INT`                                                           | PK, AUTO_INCREMENT          | Identificador                            |
| `municipio_id`       | `INT`                                                           | NULL, FK municipios(id)     | Município (perfis municipais)            |
| `nome`               | `LONGTEXT`                                                      | NOT NULL                    | Nome                                     |
| `email`              | `LONGTEXT`                                                      | NOT NULL                    | Login; a unicidade é verificada pela API |
| `hash_palavra_passe` | `LONGTEXT`                                                      | NULL                        | scrypt no formato salt:hash              |
| `tipo`               | `ENUM('administrador','gestor municipal','operador','cidadão')` | NOT NULL                    | Perfil e permissões                      |
| `ativo`              | `BOOLEAN`                                                       | NOT NULL, DEFAULT TRUE      | Conta ativa                              |
| `criado_em`          | `TIMESTAMP`                                                     | DEFAULT CURRENT_TIMESTAMP   | Criação                                  |
| `atualizado_em`      | `TIMESTAMP`                                                     | ON UPDATE CURRENT_TIMESTAMP | Última alteração                         |

### historico_contentores

Cada mudança de estado de um contentor

| Coluna         | Tipo                            | Restrições                   | Descrição           |
|----------------|---------------------------------|------------------------------|---------------------|
| `id`           | `INT`                           | PK, AUTO_INCREMENT           | Identificador       |
| `contentor_id` | `INT`                           | NOT NULL, FK contentores(id) | Contentor           |
| `estado`       | `ENUM('vazio','médio','cheio')` | NOT NULL                     | Novo estado         |
| `criado_em`    | `TIMESTAMP`                     | DEFAULT CURRENT_TIMESTAMP    | Instante da mudança |

### ocorrencias

Reportes dos cidadãos

| Coluna                | Tipo                                      | Restrições                    | Descrição                                               |
|-----------------------|-------------------------------------------|-------------------------------|---------------------------------------------------------|
| `id`                  | `INT`                                     | PK, AUTO_INCREMENT            | Identificador                                           |
| `utilizador_id`       | `INT`                                     | NOT NULL, FK utilizadores(id) | Autor                                                   |
| `contentor_id`        | `INT`                                     | NOT NULL, FK contentores(id)  | Contentor reportado                                     |
| `estado_reportado`    | `ENUM('vazio','médio','cheio')`           | NOT NULL                      | Estado observado                                        |
| `prioridade`          | `ENUM('média','alta')`                    | NULL (a API usa 'média')      | Prioridade                                              |
| `descricao`           | `LONGTEXT`                                | NULL                          | Observação opcional                                     |
| `chave_armazenamento` | `LONGTEXT`                                | NOT NULL                      | Nome do ficheiro da fotografia na pasta de fotos da API |
| `latitude_reporte`    | `DOUBLE`                                  | NULL                          | Latitude do cidadão no momento do reporte               |
| `longitude_reporte`   | `DOUBLE`                                  | NULL                          | Longitude do cidadão                                    |
| `distancia_m`         | `DOUBLE`                                  | NULL                          | Distância ao contentor, calculada pela API (máx. 50 m)  |
| `foto_capturada_em`   | `TIMESTAMP`                               | NULL                          | Hora da fotografia (máx. 120 min)                       |
| `estado_validacao`    | `ENUM('pendente','rejeitada','aprovada')` | DEFAULT 'pendente'            | Decisão do operador                                     |
| `validada_em`         | `TIMESTAMP`                               | NULL                          | Hora da decisão (indicadores)                           |
| `criado_em`           | `TIMESTAMP`                               | DEFAULT CURRENT_TIMESTAMP     | Receção                                                 |

### notificacoes

Avisos para a equipa e para o autor de cada reporte

| Coluna          | Tipo        | Restrições                   | Descrição                                 |
|-----------------|-------------|------------------------------|-------------------------------------------|
| `id`            | `INT`       | PK, AUTO_INCREMENT           | Identificador                             |
| `contentor_id`  | `INT`       | NOT NULL, FK contentores(id) | Contentor                                 |
| `utilizador_id` | `INT`       | NULL, FK utilizadores(id)    | Destinatário; NULL = equipa do município  |
| `mensagem`      | `LONGTEXT`  | NOT NULL                     | Texto (criado pela API conforme o estado) |
| `entregue_em`   | `TIMESTAMP` | NULL                         | Marcada como entregue                     |
| `criado_em`     | `TIMESTAMP` | DEFAULT CURRENT_TIMESTAMP    | Criação                                   |

### dispositivos

Telemóveis registados para notificações push

| Coluna          | Tipo           | Restrições                    | Descrição                         |
|-----------------|----------------|-------------------------------|-----------------------------------|
| `id`            | `INT`          | PK, AUTO_INCREMENT            | Identificador                     |
| `utilizador_id` | `INT`          | NOT NULL, FK utilizadores(id) | Dono do telemóvel                 |
| `token`         | `VARCHAR(255)` | NOT NULL, UNIQUE              | Token do Firebase Cloud Messaging |
| `plataforma`    | `VARCHAR(20)`  | NULL                          | android, ios ou web               |
| `criado_em`     | `TIMESTAMP`    | DEFAULT CURRENT_TIMESTAMP     | Registo                           |

## Anexo B · Guia de dados

Conteúdo do script `h_eco-moscavide.sql`: cria a base do zero (DROP DATABASE IF EXISTS) e insere dados fictícios numa zona de Moscavide.

| Tabela                | Registos | Conteúdo                                                                                                                                      |
|-----------------------|----------|-----------------------------------------------------------------------------------------------------------------------------------------------|
| distritos             | 1        | Lisboa                                                                                                                                        |
| municipios            | 1        | Moscavide, com o limite num polígono de 5 vértices (SRID 4326, ordem longitude-latitude)                                                      |
| contentores           | 3        | Indiferenciado (38.778, -9.102), Papel e Cartão (38.780, -9.103) e Embalagens (38.782, -9.101), todos «vazio» e verificados, dentro do limite |
| utilizadores          | 4        | Um por perfil: operador, gestor municipal, administrador e cidadão, todos de Moscavide                                                        |
| historico_contentores | 3        | Estado inicial «vazio» de cada contentor, a 07/11/2026 às 08:00                                                                               |
| ocorrencias           | 0        | Criadas pela app                                                                                                                              |
| notificacoes          | 0        | Criadas pela API a cada ocorrência média ou cheia                                                                                             |
| **Total**             | **12**   |                                                                                                                                               |

**Palavras-passe de teste.** O script guarda-as em texto e a API aceita-as por compatibilidade. Para as converter em hash scrypt, correr `npm run palavra-passe` para cada utilizador. Os dados ainda não simulam várias semanas de operação.

### Execução

1.  Executar `h_eco-moscavide.sql` (cria e popula) e depois, se quiser, `queries.sql` (consultas) em MySQL 8 com o cliente em utf8mb4 (os valores dos ENUM têm acentos, como «médio» e «cidadão»).
2.  Criar um utilizador MySQL com `mysql_native_password` e direitos sobre `heco`.
3.  Na pasta `heco-backend`: `npm install`, preencher o `.env`, `npm start` e `npm test`.
4.  Na app: `flutter run --dart-define=API_URL=https://<servidor>/api`.

## Anexo C · Documentação REST

Formato Bocoup. Base URL `/api`. Os pedidos com sessão levam `Authorization: Bearer <token>`. Os erros devolvem `{"erro": "..."}` (ocorrências: `{"mensagem": "..."}`).

| Método | Endpoint                        | Acesso                         | Função                                                          |
|--------|---------------------------------|--------------------------------|-----------------------------------------------------------------|
| GET    | /health                         | Público                        | Estado do servidor e da ligação à base de dados                 |
| POST   | /auth/registo                   | Público                        | Criar conta de cidadão e iniciar sessão                         |
| POST   | /auth/entrar                    | Público                        | Iniciar sessão                                                  |
| GET    | /auth/eu                        | Sessão                         | Dados do utilizador da sessão                                   |
| DELETE | /auth/eu                        | Cidadão                        | Eliminar a própria conta (anonimiza os dados)                   |
| GET    | /contentores                    | Público                        | Listar; filtros municipio_id, estado e tipo                     |
| GET    | /contentores/codigo/:codigo     | Público                        | Contentor pelo código do QR (HECO-0001)                         |
| GET    | /contentores/:id                | Público                        | Detalhe de um contentor                                         |
| GET    | /contentores/:id/previsao       | Público                        | Previsão de enchimento e janela provável                        |
| POST   | /contentores                    | Administrador, gestor          | Criar contentor dentro do limite; gera o código                 |
| PUT    | /contentores/:id                | Administrador, gestor          | Editar contentor (verifica o limite)                            |
| PATCH  | /contentores/:id/estado         | Equipa (inclui operador)       | Mudar estado; «vazio» regista a recolha                         |
| DELETE | /contentores/:id                | Administrador, gestor          | Remover contentor                                               |
| GET    | /municipios                     | Público                        | Listar municípios, com o limite em GeoJSON                      |
| GET    | /municipios/:id                 | Público                        | Detalhe de um município                                         |
| GET    | /municipios/:id/contentores     | Público                        | Contentores do município (mapa); filtro tipo                    |
| GET    | /municipios/:id/tipos           | Público                        | Tipos de resíduo do município (filtros do mapa)                 |
| GET    | /utilizadores                   | Administrador, gestor          | Listar utilizadores                                             |
| GET    | /utilizadores/:id               | Próprio, administrador, gestor | Detalhe de um utilizador                                        |
| POST   | /utilizadores                   | Administrador                  | Criar utilizador de qualquer perfil                             |
| PUT    | /utilizadores/:id               | Administrador                  | Editar utilizador                                               |
| PUT    | /utilizadores/:id/palavra-passe | Próprio ou administrador       | Alterar a palavra-passe                                         |
| DELETE | /utilizadores/:id               | Administrador                  | Remover utilizador                                              |
| GET    | /historico                      | Público                        | Histórico de todos os contentores                               |
| GET    | /historico/contentor/:id        | Público                        | Histórico de um contentor                                       |
| GET    | /ocorrencias                    | Sessão                         | Listar; o cidadão só vê as suas                                 |
| GET    | /ocorrencias/:id                | Autor ou equipa                | Detalhe, com distância e fiabilidade do autor                   |
| GET    | /ocorrencias/:id/foto           | Autor ou equipa                | Fotografia do reporte                                           |
| POST   | /ocorrencias                    | Sessão                         | Reportar (multipart: foto, GPS, estado)                         |
| PATCH  | /ocorrencias/:id/estado         | Equipa (inclui operador)       | Aprovar ou rejeitar; avisa o autor                              |
| DELETE | /ocorrencias/:id                | Administrador, gestor          | Remover ocorrência                                              |
| GET    | /notificacoes                   | Sessão                         | Notificações do utilizador (a equipa vê também as do município) |
| GET    | /notificacoes/:id               | Equipa                         | Detalhe de uma notificação                                      |
| POST   | /notificacoes                   | Equipa (inclui operador)       | Criar notificação manual                                        |
| PATCH  | /notificacoes/:id/entrega       | Equipa (inclui operador)       | Marcar como entregue                                            |
| DELETE | /notificacoes/:id               | Equipa (inclui operador)       | Remover notificação                                             |
| POST   | /dispositivos                   | Sessão                         | Registar o telemóvel para push                                  |
| DELETE | /dispositivos                   | Sessão                         | Remover o telemóvel (ao sair)                                   |
| GET    | /indicadores                    | Equipa                         | Indicadores: estados, aprovação, tempos, recolhas               |

39 endpoints na versão 1.1.

Pedidos e respostas de exemplo de cada endpoint principal, no formato Bocoup: **[api-rest.md](api-rest.md)**.

## Anexo D · Testes realizados

Testes unitários da API, verificação manual do circuito principal e teste de usabilidade do protótipo.

### D.1 Testes unitários da API

`npm test` (node:test): **15 testes, 15 aprovados**. Verificam o ponto no polígono do município e o token (7 testes) e a previsão (8 testes): exatidão e ordem da regra dos trapézios, teste de referência da bisseção, estatística, perfil horário e casos sem previsão.

### D.2 Verificação manual do circuito (versão de 17/11/2026)

MySQL 8.0.46, script h_eco-moscavide.sql, API na versão de 17/11/2026. Pedidos por ordem.

| \#  | Pedido                           | Sessão | HTTP | Resultado esperado                          | OK? |
|-----|----------------------------------|--------|------|---------------------------------------------|-----|
| 1   | GET /health                      | não    | 200  | servidor e base de dados ligados            | sim |
| 2   | POST /auth/registo               | não    | 201  | conta de cidadão criada, com token          | sim |
| 3   | POST /auth/registo               | não    | 409  | email repetido recusado                     | sim |
| 4   | POST /auth/registo               | não    | 400  | palavra-passe curta recusada                | sim |
| 5   | POST /auth/entrar                | não    | 200  | sessão iniciada                             | sim |
| 6   | POST /auth/entrar                | não    | 401  | palavra-passe errada recusada               | sim |
| 7   | POST /auth/entrar                | não    | 200  | sessão de operador                          | sim |
| 8   | POST /auth/entrar                | não    | 200  | sessão de administrador                     | sim |
| 9   | GET /auth/eu                     | sim    | 200  | dados do utilizador                         | sim |
| 10  | GET /auth/eu                     | não    | 401  | sem token, recusa                           | sim |
| 11  | GET /municipios/1/contentores    | não    | 200  | 3 contentores de Moscavide                  | sim |
| 12  | GET /contentores/1               | não    | 200  | detalhe                                     | sim |
| 13  | GET /contentores/99              | não    | 404  | inexistente                                 | sim |
| 14  | POST /ocorrencias                | não    | 401  | reportar exige sessão                       | sim |
| 15  | POST /ocorrencias                | sim    | 201  | ocorrência pendente                         | sim |
| 16  | POST /ocorrencias                | sim    | 409  | reporte igual pendente recusado             | sim |
| 17  | GET /notificacoes                | não    | 200  | 1 notificação «Contentor cheio»             | sim |
| 18  | PATCH /ocorrencias/1/estado      | sim    | 403  | cidadão não valida                          | sim |
| 19  | PATCH /ocorrencias/1/estado      | sim    | 200  | ocorrência aprovada                         | sim |
| 20  | GET /contentores/1               | não    | 200  | contentor passa a «cheio»                   | sim |
| 21  | PATCH /contentores/1/estado      | sim    | 200  | contentor volta a «vazio»                   | sim |
| 22  | GET /historico/contentor/1       | não    | 200  | cheio e vazio registados                    | sim |
| 23  | GET /ocorrencias?utilizador_id=5 | não    | 200  | ocorrência aprovada no histórico do cidadão | sim |
| 24  | POST /contentores                | sim    | 201  | contentor criado dentro do limite           | sim |
| 25  | POST /contentores                | sim    | 201  | contentor fora do limite recusado           | não |
| 26  | POST /contentores                | sim    | 403  | cidadão não cria contentores                | sim |
| 27  | PATCH /notificacoes/1/entrega    | sim    | 200  | notificação entregue                        | sim |
| 28  | GET /utilizadores                | não    | 200  | lista de utilizadores exige sessão          | não |

**26 de 28 pedidos** com o resultado esperado. Os dois que falhavam correspondiam aos problemas 1 e 2 da secção 8.4, corrigidos na versão 1.1 (D.5).

### D.3 Teste de usabilidade (protótipo Figma)

3 cidadãos, com Walkthrough, Think Aloud e gravação de ecrã (Interfaces e Usabilidade). O teste usou o protótipo de alta fidelidade, não a app.

| Medida                                        | U1   | U2          | U3   | Meta   |
|-----------------------------------------------|------|-------------|------|--------|
| T1 reportar (do toque em «Reportar» ao envio) | 45 s | 24 s        | 46 s | ≤ 30 s |
| T2 alternativa (a partir da confirmação)      | 8 s  | não gravada | 27 s | ≤ 45 s |
| SUS (0 a 100)                                 | 92,5 | 92,5        | 100  | ≥ 70   |

Principal problema encontrado: na T2, os dois participantes procuraram alternativa na lista que aparece depois do reporte e chegaram a um contentor de outro tipo de resíduo.

### D.4 Previsão de enchimento (dados simulados)

node previsao/experiencia.js · gerador com semente fixa · os dados não são reais.

| Passo (trapézios) | Erro absoluto | Razão |
|-------------------|---------------|-------|
| 60 min            | 2.04e-02      | -     |
| 30 min            | 5.09e-03      | 4,00  |
| 15 min            | 1.27e-03      | 4,00  |

Função de teste w(τ) = 1 + 0,5·sin(2πτ/24) em \[0, 10\] h: o erro cai 4 vezes quando o passo cai para metade (ordem 2).

| Medida                                     | Valor                                       |
|--------------------------------------------|---------------------------------------------|
| Bisseção, teste de referência (exato 36 h) | 35,97 h, erro 1,76 min, 12 iterações        |
| Duração dos ciclos (360)                   | média 63,8 h · mediana 63,6 h · dp 23,6 h   |
| Erro médio absoluto, 1 cidade              | modelo 9,81 h · baseline 10,30 h            |
| Monte Carlo, com padrão horário            | modelo melhor em 72 % · ganho médio 0,26 h  |
| Monte Carlo, sem padrão horário            | modelo melhor em 42 % · ganho médio −0,08 h |

O perfil estimado pelas horas dos reportes vai a quase zero de madrugada e tem um pico às 8 h: mostra quando as pessoas passam, não quando o contentor enche (limitação prevista no relatório intermédio, 13.3).

### D.5 Teste de integração da API, versão 1.1

13/12/2026 · MySQL 8.0.46, base carregada de novo com h_eco-moscavide.sql · `npm run testar-api` (scripts/testar-api.mjs) · pedidos por ordem, cada um com o código HTTP esperado.

| \#  | Teste                                               | Pedido                                        | Esperado | Obtido | OK? |
|-----|-----------------------------------------------------|-----------------------------------------------|----------|--------|-----|
| 1   | entrar ana@heco.pt                                  | POST /auth/entrar                             | 200      | 200    | sim |
| 2   | entrar humayra@heco.pt                              | POST /auth/entrar                             | 200      | 200    | sim |
| 3   | entrar tiago@heco.pt                                | POST /auth/entrar                             | 200      | 200    | sim |
| 4   | entrar margarida@heco.pt                            | POST /auth/entrar                             | 200      | 200    | sim |
| 5   | palavras-passe de teste já não são aceites em texto | POST /auth/entrar                             | 401      | 401    | sim |
| 6   | registo de cidadão                                  | POST /auth/registo                            | 201      | 201    | sim |
| 7   | lista de utilizadores exige sessão                  | GET /utilizadores                             | 401      | 401    | sim |
| 8   | cidadão não lista utilizadores                      | GET /utilizadores                             | 403      | 403    | sim |
| 9   | gestor lista utilizadores                           | GET /utilizadores                             | 200      | 200    | sim |
| 10  | cidadão vê os próprios dados                        | GET /utilizadores/4                           | 200      | 200    | sim |
| 11  | cidadão não vê dados de outro                       | GET /utilizadores/1                           | 403      | 403    | sim |
| 12  | ocorrências exigem sessão                           | GET /ocorrencias                              | 401      | 401    | sim |
| 13  | estado de validação inválido no filtro: 400         | GET /ocorrencias?estado_validacao=xpto        | 400      | 400    | sim |
| 14  | contentor fora do município recusado                | POST /contentores                             | 400      | 400    | sim |
| 15  | contentor dentro do município criado com código     | POST /contentores                             | 201      | 201    | sim |
| 16  | procurar contentor pelo código do QR                | GET /contentores/codigo/HECO-0001             | 200      | 200    | sim |
| 17  | código inexistente                                  | GET /contentores/codigo/HECO-9999             | 404      | 404    | sim |
| 18  | filtro por tipo                                     | GET /municipios/1/contentores?tipo=Embalagens | 200      | 200    | sim |
| 19  | tipos do município                                  | GET /municipios/1/tipos                       | 200      | 200    | sim |
| 20  | previsão de enchimento (6 ciclos de teste)          | GET /contentores/1/previsao                   | 200      | 200    | sim |
| 21  | previsão sem ciclos suficientes                     | GET /contentores/4/previsao                   | 200      | 200    | sim |
| 22  | reporte sem fotografia recusado                     | POST /ocorrencias                             | 400      | 400    | sim |
| 23  | reporte «vazio» recusado                            | POST /ocorrencias                             | 400      | 400    | sim |
| 24  | reporte a mais de 50 m recusado                     | POST /ocorrencias                             | 422      | 422    | sim |
| 25  | fotografia antiga recusada                          | POST /ocorrencias                             | 422      | 422    | sim |
| 26  | reporte válido com foto e GPS                       | POST /ocorrencias                             | 201      | 201    | sim |
| 27  | segundo reporte em menos de 30 min recusado         | POST /ocorrencias                             | 429      | 429    | sim |
| 28  | reporte igual pendente de outro cidadão recusado    | POST /ocorrencias                             | 409      | 409    | sim |
| 29  | autor vê a fotografia                               | GET /ocorrencias/19/foto                      | 200      | 200    | sim |
| 30  | outro cidadão não vê a ocorrência                   | GET /ocorrencias/19                           | 404      | 404    | sim |
| 31  | cidadão só lista as suas                            | GET /ocorrencias?utilizador_id=4              | 200      | 200    | sim |
| 32  | equipa vê notificação do reporte                    | GET /notificacoes                             | 200      | 200    | sim |
| 33  | validação com estado inválido: 400                  | PATCH /ocorrencias/19/estado                  | 400      | 400    | sim |
| 34  | cidadão não valida                                  | PATCH /ocorrencias/19/estado                  | 403      | 403    | sim |
| 35  | operador aprova                                     | PATCH /ocorrencias/19/estado                  | 200      | 200    | sim |
| 36  | contentor passou a cheio                            | GET /contentores/1                            | 200      | 200    | sim |
| 37  | previsão de contentor cheio                         | GET /contentores/1/previsao                   | 200      | 200    | sim |
| 38  | cidadão recebe notificação da aprovação             | GET /notificacoes                             | 200      | 200    | sim |
| 39  | operador regista recolha                            | PATCH /contentores/1/estado                   | 200      | 200    | sim |
| 40  | indicadores para a equipa                           | GET /indicadores?municipio_id=1               | 200      | 200    | sim |
| 41  | cidadão não vê indicadores                          | GET /indicadores                              | 403      | 403    | sim |
| 42  | registar telemóvel para push                        | POST /dispositivos                            | 204      | 204    | sim |
| 43  | operador não elimina a conta pela app               | DELETE /auth/eu                               | 403      | 403    | sim |
| 44  | cidadão elimina a conta                             | DELETE /auth/eu                               | 204      | 204    | sim |
| 45  | conta eliminada já não entra                        | POST /auth/entrar                             | 401      | 401    | sim |
| 46  | sessão antiga deixa de valer                        | GET /auth/eu                                  | 401      | 401    | sim |

**46 de 46 pedidos** com o resultado esperado, incluindo as regras antifraude (50 m, idade da foto, cooldown, repetidos), a previsão, os indicadores, o registo do telemóvel para push e a eliminação da conta. O teste não envia push real: falta o projeto Firebase.

### D.6 Teste da app, versão 1.1

13/12/2026 · executado pela equipa · passos 1 a 10 com a app Flutter em modo web no Microsoft Edge (Windows); passos seguintes com a app Android no emulador Pixel 8 do Android Studio (localização simulada no emulador) · API e MySQL 8.0.46 no mesmo computador.

| \#  | Passo                                                                                   | Conta                 | Resultado observado                                                                                                                                                                    | OK? |
|-----|-----------------------------------------------------------------------------------------|-----------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-----|
| 1   | Abrir /api/health no navegador                                                          | (sem sessão)          | servidor online, base de dados ligada                                                                                                                                                  | sim |
| 2   | Iniciar sessão                                                                          | ana (cidadã)          | sessão iniciada; perfil Cidadão                                                                                                                                                        | sim |
| 3   | Mapa do município                                                                       | ana                   | limite de Moscavide e 3 contentores com legenda                                                                                                                                        | sim |
| 4   | Filtro por tipo                                                                         | ana                   | chips Todos, Embalagens, Indiferenciado, Papel e Cartão                                                                                                                                | sim |
| 5   | Detalhe do contentor                                                                    | ana                   | HECO-0003, Embalagens, Disponível, há 19 min                                                                                                                                           | sim |
| 6   | Previsão de enchimento                                                                  | ana                   | «Deve encher 15/12 às 00:54 (entre 14/12 às 23:05 e 15/12 às 02:12). Baseado em 6 ciclos.»                                                                                             | sim |
| 7   | Reportar longe do contentor                                                             | ana                   | «Está a 1287 m do contentor. Aproxime-se (máximo 50 m)»; envio bloqueado                                                                                                               | sim |
| 8   | Mapa na zona de demonstração (Portela)                                                  | margarida (gestora)   | município escolhido pela posição; separador Recolha visível                                                                                                                            | sim |
| 9   | Criar contentor no local                                                                | margarida             | «Contentor criado»; marcador na posição do utilizador                                                                                                                                  | sim |
| 10  | Reportar «cheio» junto ao contentor, com fotografia                                     | ana                   | reporte enviado; ecrã de confirmação                                                                                                                                                   | sim |
| 11  | Compilar e abrir a app no emulador Android (Pixel 8)                                    | (sem sessão)          | app instalada e aberta; push desligado por falta do Firebase, sem erro                                                                                                                 | sim |
| 12  | Iniciar sessão no Android                                                               | ana                   | mapa Google Maps de Moscavide, filtros e «Ler QR»                                                                                                                                      | sim |
| 13  | Detalhe e previsão no Android                                                           | ana                   | HECO-0003: «Deve encher 15/12 às 00:52 (entre 14/12 às 23:08 e 15/12 às 02:15). Baseado em 6 ciclos.»                                                                                  | sim |
| 14  | Ler QR \> código HECO-0001 escrito à mão                                                | ana                   | abriu o contentor HECO-0001                                                                                                                                                            | sim |
| 15  | Reportar «médio» com fotografia, junto ao contentor (GPS do emulador em 38.778, -9.102) | ana                   | foto da câmara do emulador, distância curta, reporte enviado                                                                                                                           | sim |
| 16  | Reportar o mesmo contentor outra vez                                                    | ana                   | reporte recusado                                                                                                                                                                       | sim |
| 17  | Recolha: reporte pendente                                                               | humayra (operadora)   | foto, distância e fiabilidade do autor visíveis                                                                                                                                        | sim |
| 18  | Aprovar e registar «Recolhido»                                                          | humayra               | aprovado; contentor voltou a Disponível                                                                                                                                                | sim |
| 19  | Indicadores                                                                             | humayra               | ecrã com os indicadores                                                                                                                                                                | sim |
| 20  | Criar contentor «Vidro» no local do emulador                                            | margarida (gestora)   | contentor criado no mesmo ponto do HECO-0001; visível com o filtro «Vidro». A app fechou uma vez durante este passo; ao reabrir, a sessão e o contentor estavam lá (causa não apurada) | sim |
| 21  | Iniciar sessão e ver Perfil, Recolha e Indicadores                                      | tiago (administrador) | perfil «Tiago João» com Dados pessoais, Notificações, Indicadores e Privacidade; Recolha sem pendentes depois da validação                                                             | sim |
| 22  | Indicadores depois dos testes                                                           | equipa                | 4 disponíveis, 0 médios, 0 cheios; mediana de 4,0 h entre cheio e recolha; 100 % de reportes aprovados; 37 min até validar                                                             | sim |

A recolha não gera notificação para o cidadão (por desenho): a cidadã vê o contentor de novo Disponível no mapa. Não testado: leitura do QR apontando a câmara a um código impresso, fila offline sem rede, push, telemóvel físico e iPhone. Não houve medição de tempos com utilizadores (O1 e O6). Gravação dos testes no Android: 03_Videos/g08-demo-app-android.mp4 (12 min a velocidade 4×, 3 min).
