import pool from "../models/connection.js";
import { responderErro } from "./erros.js";

// Guarda o token FCM do telemóvel da sessão (para receber notificações push).
export function registar(req, res) {
  const token = req.body?.token;
  const plataforma = req.body?.plataforma;
  if (typeof token !== "string" || token.length < 20 || token.length > 255) {
    return res.status(400).json({ erro: "Token de dispositivo inválido." });
  }
  pool.query(
    `INSERT INTO dispositivos (utilizador_id, token, plataforma) VALUES (?, ?, ?)
     ON DUPLICATE KEY UPDATE utilizador_id = VALUES(utilizador_id), plataforma = VALUES(plataforma)`,
    [req.utilizador.id, token, typeof plataforma === "string" ? plataforma.slice(0, 20) : null],
    (erro) => {
      if (erro) return responderErro(res, erro, "Erro ao registar o dispositivo.");
      res.status(204).end();
    },
  );
}

export function remover(req, res) {
  const token = req.body?.token;
  if (typeof token !== "string") {
    return res.status(400).json({ erro: "Token de dispositivo inválido." });
  }
  pool.query(
    "DELETE FROM dispositivos WHERE token = ? AND utilizador_id = ?",
    [token, req.utilizador.id],
    (erro) => {
      if (erro) return responderErro(res, erro, "Erro ao remover o dispositivo.");
      res.status(204).end();
    },
  );
}
