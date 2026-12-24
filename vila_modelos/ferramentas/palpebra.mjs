// O olho é um buraco na malha da cabeça, e a pálpebra desenhada no fundo dele aparecia quebrada. A cabeça com "palpebra" em modelos.json ganha uma de verdade:
// uma folha lisa na frente de cada olho. A beirada dela tem o lugar, a luz e a cor da pele em que encosta, e o meio passa de um lado ao outro sem quinas.
// Aberta, o pessoa.gdshader a guarda dentro da cabeça.
import { unir } from './animacoes_prontas.mjs';

const BEIRADA = [1.16, 1.3]; // de largura e de altura, contadas do meio do olho, em que 1 é a beirada dele
const REDONDA = 3; // 2 é uma elipse, e mais que isso vai para o retângulo
const VOLTAS = 8;
const GOMOS = 40;
const ONDAS = 6; // quantas ondas da beirada chegam ao meio: poucas alisam
const MEDE_ATE = .7; // de 0, no meio, a 1: mais perto da beirada, o canto do nariz enganava a medida
const CHEIA = .0015; // em metros: quanto o meio passa do que está no olho
const E_PELE = 60; // uma cor mais longe que isto da pele, de 0 a 255, é sobrancelha ou cílio, e não conta

// de um valor em cada gomo da beirada, o valor em qualquer ponto de dentro: u, de 0, no meio, a 1, e o ângulo
function esticado(v) {
	const n = v.length;
	const c = [...Array(ONDAS + 1)].map((_, k) => [Math.cos, Math.sin].map(f => v.reduce((s, x, i) => s + x * f(k * i / n * 2 * Math.PI), 0) * (k ? 2 : 1) / n));
	return (u, a) => c.reduce((s, [p, q], k) => s + u ** k * (p * Math.cos(k * a) + q * Math.sin(k * a)), 0);
}

// r e I: os pontos e os triângulos da cabeça. img: a pintura. pele: a cor dela. Devolve o que entra a mais.
// "folha", em cada ponto, é [1, vermelho, verde, azul]
export function palpebra(r, I, { w, h, rgb }, pele) {
	const pontos = [], novos = [];
	for (const lado of [1, -1]) {
		const conta = r.filter(q => Math.sign(q.p[0]) == lado && Math.abs(q.olho[0]) < 2 && Math.abs(q.olho[1]) < 2);
		const lugar = [0, 1].map(k => {
			const [a, b] = [(x, y) => x.olho[k] < y.olho[k] ? x : y, (x, y) => x.olho[k] > y.olho[k] ? x : y].map(f => conta.reduce(f));
			const tamanho = (b.p[k] - a.p[k]) / (b.olho[k] - a.olho[k]);
			return o => a.p[k] + (o - a.olho[k]) * tamanho;
		});
		const tris = [];
		for (let i = 0; i < I.length; i += 3) {
			const t = [r[I[i]], r[I[i + 1]], r[I[i + 2]]];
			if (t.some(q => conta.includes(q)))
				tris.push(t);
		}
		// o que está mais à frente neste ponto do rosto
		const naFrente = (x, y) => tris.reduce((achado, t) => {
			const [a, b, c] = t.map(q => q.p);
			const area = (b[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (b[1] - a[1]);
			const v = ((x - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (y - a[1])) / area;
			const s = ((b[0] - a[0]) * (y - a[1]) - (x - a[0]) * (b[1] - a[1])) / area;
			const u = [1 - v - s, v, s];
			if (!area || u.some(k => k < -1e-6))
				return achado;
			const em = f => t.reduce((r, q, k) => r.map((x, c) => x + f(q)[c] * u[k]), f(t[0]).map(() => 0));
			const z = em(q => q.p)[2];
			return achado && achado.z >= z ? achado : { z, n: unir(em(q => q.n)), t: em(q => q.t), osso: t[0] };
		}, null);
		const cor = ([x, y]) => [0, 1, 2].map(k => rgb[(Math.min(h - 1, Math.floor(y * h)) * w + Math.min(w - 1, Math.floor(x * w))) * 3 + k]);
		const redor = [...Array(GOMOS)].map((_, i) => {
			const a = i / GOMOS * 2 * Math.PI;
			const longe = (Math.abs(Math.cos(a)) ** REDONDA + Math.abs(Math.sin(a)) ** REDONDA) ** (-1 / REDONDA);
			const o = [Math.cos(a) * longe * BEIRADA[0], Math.sin(a) * longe * BEIRADA[1]];
			const q = naFrente(...o.map((v, k) => lugar[k](v)));
			return { ...q, o, cor: cor(q.t) };
		});
		const claros = redor.map(q => Math.hypot(...q.cor.map((v, k) => v - pele[k])) < E_PELE);
		redor.forEach((q, i) => {
			for (let k = 0; !claros[i] && k < GOMOS; k++)
				if (claros[(i + k) % GOMOS] || claros[(i - k + GOMOS) % GOMOS])
					return q.cor = redor[claros[(i + k) % GOMOS] ? (i + k) % GOMOS : (i - k + GOMOS) % GOMOS].cor;
		});
		const z = esticado(redor.map(q => q.z));
		const n = [0, 1, 2].map(k => esticado(redor.map(q => q.n[k])));
		const tom = [0, 1, 2].map(k => esticado(redor.map(q => q.cor[k])));
		const cheio = u => 1 - u ** 4;
		const casa = (u, i) => ({ u, a: i / GOMOS * 2 * Math.PI, o: redor[i % GOMOS].o.map(v => v * u) });
		// a folha passa à frente de tudo o que há no olho
		let passa = 0;
		for (let j = 0; j / VOLTAS <= MEDE_ATE; j++)
			for (let i = 0; i < GOMOS; i++) {
				const { u, a, o } = casa(j / VOLTAS, i);
				const q = naFrente(...o.map((v, k) => lugar[k](v)));
				if (q)
					passa = Math.max(passa, (q.z - z(u, a)) / cheio(u));
			}
		console.log(`  pálpebra: ${claros.filter(c => c).length} de ${GOMOS} gomos claros, e o olho passa ${(passa * 1000).toFixed(1)} mm`);
		const inicio = r.length + pontos.length;
		for (let j = 0; j <= VOLTAS; j++)
			for (let i = 0; i < GOMOS; i++) {
				const { u, a, o } = casa(j / VOLTAS, i);
				const p = [lugar[0](o[0]), lugar[1](o[1]), j == VOLTAS ? redor[i].z - CHEIA / 5 : z(u, a) + (passa + CHEIA) * cheio(u)];
				pontos.push({ ...redor[i].osso, p, n: j == VOLTAS ? redor[i].n : unir(n.map(f => f(u, a))), olho: o, folha: [1, ...(j == VOLTAS ? redor[i].cor : tom.map(f => f(u, a))).map(v => v / 255)], cor: undefined });
			}
		for (let j = 0; j < VOLTAS; j++)
			for (let i = 0; i < GOMOS; i++) {
				const [a, b] = [i, (i + 1) % GOMOS].map(k => inicio + j * GOMOS + k);
				const [c, d] = [a + GOMOS, b + GOMOS];
				novos.push(...(lado > 0 ? [a, c, d, a, d, b] : [a, d, c, a, b, d]));
			}
	}
	return { pontos, I: novos };
}
