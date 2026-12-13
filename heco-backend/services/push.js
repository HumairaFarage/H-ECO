// Notificações push com Firebase Cloud Messaging.
// Só funciona com FIREBASE_SERVICE_ACCOUNT (caminho para o JSON da conta de serviço) no .env.
import { readFileSync } from "node:fs";
import pool from "../models/connection.js";

let mensageiro = null;
let iniciado = false;

async function obterMensageiro() {
  if (iniciado) return mensageiro;
  iniciado = true;
  const caminho = process.env.FIREBASE_SERVICE_ACCOUNT;
  if (!caminho) {
    console.warn("FIREBASE_SERVICE_ACCOUNT não definido: as notificações push estão desligadas.");
    return null;
  }
  try {
    const { initializeApp, cert } = await import("firebase-admin/app");
    const { getMessaging } = await import("firebase-admin/messaging");
    const conta = JSON.parse(readFileSync(caminho, "utf8"));
    mensageiro = getMessaging(initializeApp({ credential: cert(conta) }));
  } catch (erro) {
    console.error("Não foi possível iniciar o Firebase:", erro.message);
  }
  return mensageiro;
}

function enviar(tokens, titulo, corpo, dados) {
  if (!tokens.length) return;
  obterMensageiro().then((m) => {
    if (!m) return;
    m.sendEachForMulticast({
      tokens,
      notification: { title: titulo, body: corpo },
      data: Object.fromEntries(Object.entries(dados || {}).map(([k, v]) => [k, String(v)])),
    })
      .then((r) => {
        const invalidos = r.responses
          .map((res, i) => (!res.success && /registration-token-not-registered|invalid-argument/.test(res.error?.code || "") ? tokens[i] : null))
          .filter(Boolean);
        if (invalidos.length) pool.query("DELETE FROM dispositivos WHERE token IN (?)", [invalidos], () => {});
      })
      .catch((erro) => console.error("Erro ao enviar push:", erro.message));
  });
}

// Para a equipa (operadores, gestores e administradores) do município do contentor.
// Se o município não tiver equipa com a app instalada, avisa toda a equipa.
export function avisarEquipa(contentorId, titulo, corpo) {
  const base = `SELECT DISTINCT d.token FROM dispositivos d
       JOIN utilizadores u ON u.id = d.utilizador_id
       JOIN contentores c ON c.id = ?
      WHERE u.ativo = 1 AND u.tipo IN ('operador', 'gestor municipal', 'administrador')`;
  pool.query(
    `${base} AND (u.municipio_id = c.municipio_id OR u.tipo = 'administrador')`,
    [contentorId],
    (erro, linhas) => {
      if (erro) return console.error(erro);
      const enviarA = (lista) => enviar(lista.map((l) => l.token), titulo, corpo, { contentor_id: contentorId });
      if (linhas.length) return enviarA(linhas);
      pool.query(base, [contentorId], (erro, todas) => (erro ? console.error(erro) : enviarA(todas)));
    },
  );
}

export function avisarUtilizador(utilizadorId, titulo, corpo, dados) {
  pool.query("SELECT token FROM dispositivos WHERE utilizador_id = ?", [utilizadorId], (erro, linhas) => {
    if (erro) return console.error(erro);
    enviar(linhas.map((l) => l.token), titulo, corpo, dados);
  });
}
