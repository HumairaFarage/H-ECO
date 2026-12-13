// Métodos numéricos usados na previsão de enchimento (Burden e Faires, 2011).

// Regra dos trapézios composta, com nós possivelmente não uniformes:
// ∫ f ≈ Σ (t_i - t_{i-1}) · (f(t_{i-1}) + f(t_i)) / 2
export function trapezios(f, nos) {
    if (nos.length < 2) return 0;
    let soma = 0;
    let fAnterior = f(nos[0]);
    for (let i = 1; i < nos.length; i++) {
        const fAtual = f(nos[i]);
        soma += (nos[i] - nos[i - 1]) * (fAnterior + fAtual) / 2;
        fAnterior = fAtual;
    }
    return soma;
}

// Nós: a, b e todos os múltiplos de `passo` (em horas) entre eles.
export function nos(a, b, passo = 0.25) {
    const lista = [a];
    let t = Math.floor(a / passo + 1e-9) * passo + passo;
    while (t < b - 1e-9) {
        lista.push(t);
        t += passo;
    }
    lista.push(b);
    return lista;
}

// Método da bisseção para F contínua com F(a) < 0 < F(b).
// Para quando b - a < tolerancia. Devolve a raiz e o histórico das iterações.
export function bissecao(F, a, b, tolerancia) {
    let Fa = F(a);
    const Fb = F(b);
    if (Fa >= 0 || Fb <= 0) throw new Error('A bisseção exige F(a) < 0 < F(b).');
    const historico = [];
    while (b - a >= tolerancia) {
        const m = (a + b) / 2;
        const Fm = F(m);
        historico.push({ iteracao: historico.length + 1, a, b, m, Fm });
        if (Fm < 0) { a = m; Fa = Fm; } else { b = m; }
    }
    return { raiz: (a + b) / 2, iteracoes: historico.length, historico };
}

// Número mínimo de iterações para reduzir [a, b] abaixo da tolerância.
export function iteracoesNecessarias(largura, tolerancia) {
    return Math.ceil(Math.log2(largura / tolerancia));
}
