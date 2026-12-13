// Modelo de enchimento do H-ECO (relatório intermédio, secção 13).
// Tempo em horas desde segunda-feira 00:00. L(t) = k · ∫_s^t w(τ) dτ; L = 1 significa cheio.
import { trapezios, nos, bissecao } from './numerico.js';
import { mediana, quantil } from './estatistica.js';

export const PERFIL_CONSTANTE = Array(24).fill(1); // baseline: ritmo constante

// Perfil horário w(h) a partir das horas dos reportes «cheio», com suavização +1 e média 1.
export function perfilHorario(horasReportes) {
    const contagem = Array(24).fill(1);
    for (const t of horasReportes) contagem[Math.floor(((t % 24) + 24) % 24)] += 1;
    const m = contagem.reduce((s, v) => s + v, 0) / 24;
    return contagem.map((v) => v / m);
}

// w(τ): interpolação linear entre horas inteiras, periódica de 24 h.
export function w(perfil, tau) {
    const h = ((tau % 24) + 24) % 24;
    const i = Math.floor(h);
    const f = h - i;
    return perfil[i] * (1 - f) + perfil[(i + 1) % 24] * f;
}

// ∫_s^t w(τ) dτ pela regra dos trapézios, com nós de 15 em 15 minutos.
export function integralW(perfil, s, t) {
    return trapezios((tau) => w(perfil, tau), nos(s, t, 0.25));
}

// k_i = 1 / ∫_{s_i}^{c_i} w(τ) dτ para cada ciclo válido; k = mediana dos últimos 8.
export function estimarK(ciclos, perfil) {
    const ks = ciclos.slice(-8).map((c) => 1 / integralW(perfil, c.inicio, c.reporteCheio));
    if (ks.length < 3) return null; // com menos de 3 ciclos não há previsão
    return { k: mediana(ks), q1: quantil(ks, 0.25), q3: quantil(ks, 0.75), ks };
}

// Prevê o instante t* em que L(t*) = 1, por bisseção em [agora, agora + 14 dias], até 5 min.
export function prever(perfil, k, inicio, agora) {
    const F = (t) => k * integralW(perfil, inicio, t) - 1;
    if (F(agora) >= 0) return { estado: 'pode estar cheio' };
    const fim = agora + 14 * 24;
    if (F(fim) < 0) return { estado: 'sem previsão' };
    const r = bissecao(F, agora, fim, 5 / 60);
    return { estado: 'previsto', t: r.raiz, iteracoes: r.iteracoes, historico: r.historico };
}
