// Um osso no meio dos dedos. Os modelos têm um osso só para os quatro dedos, e com uma junta só o punho fechado vira uma garra:
// dobrando mais, o dedo atravessa a palma. Com a ponta dobrando também, o dedo enrola, como um dedo de verdade.
// O fazer_pecas.mjs cria o osso e reparte os pesos, e o animar_pecas.mjs faz a ponta dobrar junto com o dedo.
import { tabela } from './tabelas.mjs';
import { som, sub, esc, unir } from './animacoes_prontas.mjs';

const DEDOS = tabela('dedos');

// osso da ponta → o osso do dedo, que é o pai dele
export const PONTAS = { 'Pontas.L': 'Fingers.L', 'Pontas.R': 'Fingers.R' };

// O dedo vai da junta até o ponto mais longe com peso nele. A ponta começa em parte desse caminho. G: onde fica cada osso, em metros
export function lugarDasPontas(G, pontos, ossos) {
	const r = {};
	for (const [ponta, dedo] of Object.entries(PONTAS)) {
		const mao = 'Hand' + dedo.slice(-2);
		const rumo = unir(sub(G[dedo].P, G[mao].P));
		const k = ossos.indexOf(dedo);
		const longe = pontos.filter(q => q.j.some((o, i) => o == k && q.w[i] > .5)).reduce((m, q) => Math.max(m, sub(q.p, G[dedo].P).reduce((s, v, c) => s + v * rumo[c], 0)), 0);
		const comprimento = longe > .01 ? longe : DEDOS.comprimento_sem_malha;
		r[ponta] = { P: som(G[dedo].P, esc(rumo, comprimento * DEDOS.onde_dobra)), Q: G[dedo].Q, rumo, comprimento };
	}
	return r;
}

// O peso do dedo passa para a ponta aos poucos, perto da junta nova. q: um ponto já repartido, com j e w de 4 ossos cada
export function repartirPontas(q, p, todos, lugares) {
	const peso = new Map();
	q.j.forEach((o, k) => q.w[k] && peso.set(todos[o], (peso.get(todos[o]) ?? 0) + q.w[k]));
	for (const [ponta, dedo] of Object.entries(PONTAS)) {
		const w = peso.get(dedo);
		if (!w)
			continue;
		const l = lugares[ponta];
		const depois = sub(p, l.P).reduce((s, v, c) => s + v * l.rumo[c], 0) / l.comprimento;
		const passa = w * Math.min(1, Math.max(0, (depois + DEDOS.dobra_macia) / (2 * DEDOS.dobra_macia)));
		peso.set(dedo, w - passa);
		peso.set(ponta, (peso.get(ponta) ?? 0) + passa);
	}
	const l = [...peso].filter(([, v]) => v > 1e-4).sort((a, b) => b[1] - a[1]).slice(0, 4);
	const soma = l.reduce((s, [, v]) => s + v, 0);
	while (l.length < 4)
		l.push([todos[0], 0]);
	return { j: l.map(([o]) => todos.indexOf(o)), w: l.map(([, v]) => v / soma) };
}
