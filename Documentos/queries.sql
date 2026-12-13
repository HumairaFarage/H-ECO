-- H-ECO · Grupo VIII · g08 · consultas da base de dados final (heco)
USE heco;

-- Q1. Contentores de um município com o estado atual e há quantos minutos foram atualizados (mapa)
SELECT c.id, c.tipo, c.estado_atual, c.verificado,
       TIMESTAMPDIFF(MINUTE, c.atualizado_em, NOW()) AS minutos_desde_atualizacao
FROM contentores c
WHERE c.municipio_id = 1
ORDER BY FIELD(c.estado_atual, 'cheio', 'médio', 'vazio'), c.atualizado_em;

-- Q2. Lista de recolha do operador: ocorrências pendentes, mais antigas primeiro
SELECT o.id, o.contentor_id, c.tipo, o.estado_reportado, o.prioridade, o.criado_em, u.nome AS autor
FROM ocorrencias o
JOIN contentores c ON c.id = o.contentor_id
JOIN utilizadores u ON u.id = o.utilizador_id
WHERE o.estado_validacao = 'pendente'
ORDER BY FIELD(o.estado_reportado, 'cheio', 'médio', 'vazio'), o.criado_em;

-- Q3. Histórico de reportes de um cidadão, com o resultado da validação
SELECT o.id, c.tipo, o.estado_reportado, o.estado_validacao, o.criado_em
FROM ocorrencias o
JOIN contentores c ON c.id = o.contentor_id
WHERE o.utilizador_id = 4
ORDER BY o.criado_em DESC;

-- Q4. Taxa de aprovação dos reportes por cidadão (fiabilidade)
SELECT u.id, u.nome,
       COUNT(o.id) AS reportes,
       SUM(o.estado_validacao = 'aprovada') AS aprovados,
       ROUND(100 * SUM(o.estado_validacao = 'aprovada') / NULLIF(SUM(o.estado_validacao <> 'pendente'), 0), 1) AS taxa_aprovacao_pct
FROM utilizadores u
LEFT JOIN ocorrencias o ON o.utilizador_id = u.id
WHERE u.tipo = 'cidadão'
GROUP BY u.id, u.nome;

-- Q5. Indicador O3: minutos entre cada passagem a «cheio» e a recolha seguinte («vazio»), por contentor
SELECT h.contentor_id, h.criado_em AS cheio_em,
       (SELECT MIN(h2.criado_em) FROM historico_contentores h2
         WHERE h2.contentor_id = h.contentor_id AND h2.estado = 'vazio' AND h2.criado_em >= h.criado_em) AS recolhido_em,
       TIMESTAMPDIFF(MINUTE, h.criado_em,
         (SELECT MIN(h2.criado_em) FROM historico_contentores h2
           WHERE h2.contentor_id = h.contentor_id AND h2.estado = 'vazio' AND h2.criado_em >= h.criado_em)) AS minutos_ate_recolha
FROM historico_contentores h
WHERE h.estado = 'cheio'
ORDER BY h.contentor_id, h.criado_em;

-- Q6. Notificações por entregar, com o contentor e o município
SELECT n.id, n.mensagem, c.id AS contentor_id, c.tipo, m.nome AS municipio, n.criado_em
FROM notificacoes n
JOIN contentores c ON c.id = n.contentor_id
JOIN municipios m ON m.id = c.municipio_id
WHERE n.entregue_em IS NULL
ORDER BY n.criado_em;

-- Q7. Contentores fora do limite do seu município (controlo de qualidade dos dados)
SELECT c.id, c.tipo, c.latitude, c.longitude, m.nome AS municipio
FROM contentores c
JOIN municipios m ON m.id = c.municipio_id
WHERE NOT ST_Contains(m.limite, ST_SRID(POINT(c.longitude, c.latitude), 4326));
