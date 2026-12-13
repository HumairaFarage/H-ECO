// Gerador de dados SIMULADOS para testar a previsão (não são dados reais).
// O enchimento real segue um perfil horário escolhido aqui; o modelo não o conhece.

export function gerador(semente) {
    let a = semente >>> 0;
    const u = () => { // mulberry32
        a = (a + 0x6D2B79F5) >>> 0;
        let t = a;
        t = Math.imul(t ^ (t >>> 15), t | 1);
        t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
        return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
    };
    const normal = () => Math.sqrt(-2 * Math.log(1 - u())) * Math.cos(2 * Math.PI * u());
    const exponencial = (m) => -m * Math.log(1 - u());
    return { u, normal, exponencial };
}

// Perfil real de deposição de lixo: baixo de madrugada, picos de manhã e ao fim do dia.
const BRUTO = [0.3, 0.2, 0.2, 0.2, 0.2, 0.3, 0.6, 1.2, 1.6, 1.4, 1.0, 1.0,
               1.2, 1.2, 1.0, 0.9, 1.0, 1.2, 1.5, 1.9, 2.0, 1.7, 1.1, 0.6];
const M = BRUTO.reduce((s, v) => s + v, 0) / 24;
export const PERFIL_REAL = BRUTO.map((v) => v / M);
export const PERFIL_PLANO = Array(24).fill(1);

function taxa(perfil, t) {
    const h = ((t % 24) + 24) % 24, i = Math.floor(h), f = h - i;
    return perfil[i] * (1 - f) + perfil[(i + 1) % 24] * f;
}

// Instante em que o contentor enche de facto: integração fina (passo de 1 min), independente do modelo.
function instanteCheio(perfil, k, inicio) {
    let t = inicio, nivel = 0;
    const dt = 1 / 60;
    while (nivel < 1) { nivel += k * dt * (taxa(perfil, t) + taxa(perfil, t + dt)) / 2; t += dt; }
    return t;
}

export function simular({ contentores = 30, ciclos = 12, semente = 1, perfil = PERFIL_REAL } = {}) {
    const g = gerador(semente);
    const dados = [];
    for (let c = 0; c < contentores; c++) {
        const duracaoMedia = 24 + g.u() * 72; // enche em média entre 1 e 4 dias
        const kBase = 1 / duracaoMedia;
        let inicio = g.u() * 24;
        const lista = [];
        for (let i = 0; i < ciclos; i++) {
            const k = kBase * Math.exp(0.15 * g.normal()); // variação entre ciclos
            const cheio = instanteCheio(perfil, k, inicio);
            let reporte = cheio + g.exponencial(1.5); // alguém passa e reporta
            const h = ((reporte % 24) + 24) % 24;
            if (h < 7) reporte += 7 - h + g.u() * 2; // de madrugada ninguém reporta
            const recolha = reporte + 3 + g.u() * 9; // a equipa recolhe entre 3 e 12 h depois
            lista.push({ inicio, cheioReal: cheio, reporteCheio: reporte, recolha, estavaCheio: true });
            inicio = recolha;
        }
        dados.push({ id: c + 1, ciclos: lista });
    }
    return dados;
}
