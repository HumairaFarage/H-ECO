import pool from "./connection.js";

const consulta = `
    SELECT
        notificacoes.id,
        notificacoes.contentor_id,
        notificacoes.utilizador_id,
        notificacoes.mensagem,
        notificacoes.entregue_em,
        notificacoes.criado_em,
        contentores.tipo AS contentor,
        municipios.nome AS municipio
    FROM notificacoes
    JOIN contentores ON notificacoes.contentor_id = contentores.id
    JOIN municipios ON contentores.municipio_id = municipios.id
`;

// A equipa vê os avisos gerais (sem destinatário) e os seus; um cidadão só vê os seus.
export function listar(utilizador, callback) {
  const equipa = utilizador.tipo !== "cidadão";
  pool.query(
    `${consulta} WHERE ${equipa ? "(notificacoes.utilizador_id IS NULL OR notificacoes.utilizador_id = ?)" : "notificacoes.utilizador_id = ?"}
     ORDER BY notificacoes.criado_em DESC LIMIT 100`,
    [utilizador.id],
    callback,
  );
}

export function obter(id, callback) {
  pool.query(
    `${consulta} WHERE notificacoes.id = ?`,
    [id],
    (erro, resultados) => {
      if (erro) {
        return callback(erro);
      }

      callback(null, resultados[0] || null);
    },
  );
}

export function criar(dados, callback) {
  pool.query(
    "INSERT INTO notificacoes (contentor_id, mensagem) VALUES (?, ?)",
    [dados.contentor_id, dados.mensagem],
    (erro, resultado) => {
      if (erro) {
        return callback(erro);
      }

      obter(resultado.insertId, callback);
    },
  );
}

export function marcarEntregue(id, callback) {
  pool.query(
    "UPDATE notificacoes SET entregue_em = CURRENT_TIMESTAMP WHERE id = ?",
    [id],
    (erro) => {
      if (erro) {
        return callback(erro);
      }

      obter(id, callback);
    },
  );
}

export function remover(id, callback) {
  pool.query(
    "DELETE FROM notificacoes WHERE id = ?",
    [id],
    (erro, resultado) => {
      if (erro) {
        return callback(erro);
      }

      callback(null, resultado.affectedRows > 0);
    },
  );
}
