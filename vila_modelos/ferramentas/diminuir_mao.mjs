// Tira triângulos de uma malha que dobra, sem estragar a pintura nem as dobras. É usado pelo trocar_maos.mjs.
// O reduzir.gd só olha a forma parada e junta recortes diferentes da pintura: na mão, saíam riscos nas costas dela e nós dos dedos quebrados.
// Aqui, a cada passo some o ponto que menos muda a forma nas duas poses, a aberta e a fechada, e ele só se junta a um vizinho do mesmo recorte.
import { sub, unir } from './animacoes_prontas.mjs';

const POSES = ['p', 'fechada'];
const PREFERE_CURTO = 1e-7; // entre dois que não mudam nada, o de vizinho mais perto
const VIRA = .3; // cosseno: um triângulo não pode virar mais que isto de uma vez
const cruz = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const vezes = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
const face = (a, b, c) => cruz(sub(b, a), sub(c, a));

// O quanto um lugar está longe de um conjunto de planos, em dez números que se somam
const plano = (n, a) => {
	const area = Math.hypot(...n);
	if (area < 1e-14)
		return Array(10).fill(0);
	const [x, y, z] = unir(n);
	const d = -vezes([x, y, z], a);
	return [x * x, x * y, x * z, x * d, y * y, y * z, y * d, z * z, z * d, d * d].map(v => v * area);
};
const erro = (Q, [x, y, z]) => Q[0] * x * x + 2 * Q[1] * x * y + 2 * Q[2] * x * z + 2 * Q[3] * x + Q[4] * y * y + 2 * Q[5] * y * z + 2 * Q[6] * y + Q[7] * z * z + 2 * Q[8] * z + Q[9];

// tri: três pontos cada, com p, o lugar na pose aberta, e fechada, na outra. O mesmo lugar pode ter vários pontos, um por recorte. Muda a própria lista
export function diminuir(tri, quantos) {
	const id = new Map();
	const lugares = [];
	const de = q => {
		const k = q.p.map(v => v.toFixed(5)).join();
		if (!id.has(k))
			id.set(k, lugares.push({ p: q.p, fechada: q.fechada, Q: POSES.map(() => Array(10).fill(0)), faces: new Set() }) - 1);
		return id.get(k);
	};
	const F = tri.map(t => ({ v: t.map(de), t: [...t] })).filter(f => new Set(f.v).size == 3);
	for (const f of F)
		for (const v of f.v)
			lugares[v].faces.add(f);
	const lados = new Set(F.flatMap(({ v: [a, b, c] }) => [a + '|' + b, b + '|' + c, c + '|' + a]));
	const beirada = new Set([...lados].flatMap(l => {
		const [a, b] = l.split('|');
		return lados.has(b + '|' + a) ? [] : [+a, +b];
	}));
	for (const f of F)
		POSES.forEach((pose, k) => {
			const [a, b, c] = f.v.map(v => lugares[v][pose]);
			const q = plano(face(a, b, c), a);
			for (const v of f.v)
				q.forEach((x, i) => lugares[v].Q[k][i] += x);
		});
	const vizinhos = v => new Set([...lugares[v].faces].flatMap(f => f.v.filter(x => x != v)));

	// para onde vai cada ponto de u se ele se juntar a v, ou null se isso rasga a malha ou a pintura
	const juntar = (u, v) => {
		const comuns = [...lugares[u].faces].filter(f => f.v.includes(v));
		const [nu, nv] = [vizinhos(u), vizinhos(v)];
		if (comuns.length != 2 || [...nu].filter(x => nv.has(x)).length != 2)
			return null;
		const para = new Map(comuns.map(f => [f.t[f.v.indexOf(u)], f.t[f.v.indexOf(v)]]));
		for (const f of lugares[u].faces) {
			const i = f.v.indexOf(u);
			if (!para.has(f.t[i]))
				return null;
			if (f.v.includes(v))
				continue;
			for (const pose of POSES) {
				const antes = f.v.map(x => lugares[x][pose]);
				const depois = antes.map((p, k) => k == i ? lugares[v][pose] : p);
				const [a, b] = [face(...antes), face(...depois)];
				if (vezes(a, b) < VIRA * Math.hypot(...a) * Math.hypot(...b))
					return null;
			}
		}
		return para;
	};

	let sobram = F.length;
	while (sobram > quantos) {
		const pares = [];
		lugares.forEach((l, u) => {
			if (l.faces.size && !beirada.has(u))
				for (const v of vizinhos(u))
					pares.push([POSES.reduce((s, pose, k) => s + erro(l.Q[k], lugares[v][pose]) + erro(lugares[v].Q[k], lugares[v][pose]), 0) + PREFERE_CURTO * Math.hypot(...sub(l.p, lugares[v].p)) ** 2, u, v]);
		});
		pares.sort((a, b) => a[0] - b[0]);
		const mexidos = new Set();
		let feitos = 0;
		for (const [, u, v] of pares) {
			// os que ficam perto de um que acabou de sair esperam a próxima volta, com a conta nova
			if (feitos >= 12 || sobram <= quantos)
				break;
			if (mexidos.has(u) || mexidos.has(v))
				continue;
			const para = juntar(u, v);
			if (!para)
				continue;
			for (const x of [u, v, ...vizinhos(u)])
				mexidos.add(x);
			for (const f of [...lugares[u].faces]) {
				if (f.v.includes(v)) {
					f.v.forEach(x => lugares[x].faces.delete(f));
					sobram--;
					continue;
				}
				const i = f.v.indexOf(u);
				f.t[i] = para.get(f.t[i]);
				f.v[i] = v;
				lugares[v].faces.add(f);
			}
			lugares[u].faces.clear();
			lugares[v].Q.forEach((q, k) => lugares[u].Q[k].forEach((x, i) => q[i] += x));
			feitos++;
		}
		if (!feitos)
			break;
	}
	const ficam = [...new Set(lugares.flatMap(l => [...l.faces]))].map(f => f.t);
	tri.splice(0, tri.length, ...ficam);
}
