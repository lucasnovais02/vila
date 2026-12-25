// Muda a proporção de um corpo já ajustado: braço, perna, ombro e grossura. É usado pelo fazer_pecas.mjs, para quem tem "proporcao" em modelos.json.
// Sai um corpo novo do mesmo modelo, com a mesma pele, a mesma mão e a mesma altura: o pescoço não sai do lugar, para as cabeças continuarem servindo.
//
// proporcao: {
//   braco: [do ombro ao cotovelo, do cotovelo ao pulso], em vezes o comprimento de antes
//   ombro_inteiro: até que parte do braço o músculo do ombro não estica; o que falta fica para o resto do braço
//   quadril_sobe: metros. A perna cresce, e o tronco encolhe o mesmo tanto
//   ombro: [para dentro, para cima], em metros, na junta do braço
//   medidas: {forca, peso...}, as de medidas.json, já dentro do corpo: o zero da pessoa passa a ser este
//   alisa: {osso: quantas vezes}, onde o relevo do músculo se desfaz. Cada ponto vai para a média dos vizinhos
//   engrossa: {osso: [largura, fundura]}, como em medidas.json, para o que nenhuma medida muda
//   afasta_a_mao: {movimento: [fora, cima, frente]}, em metros: usado pelo animar_pecas.mjs
// }
import { arco, mul, PONTA, rot, SEGUE, sub } from './animacoes_prontas.mjs';

const vezes = (a, b) => a.reduce((s, x, k) => s + x * b[k], 0);
const mais = (a, b, k = 1) => a.map((x, i) => x + b[i] * k);

// onde cada osso passa a ficar, e como cada ponto vai junto. Muda G, que é onde fica cada osso, e devolve a função que leva um ponto
export function mudarProporcao(G, { braco = [1, 1], ombro_inteiro = 0, quadril_sobe = 0, ombro = [0, 0] }) {
	const antes = Object.fromEntries(Object.entries(G).map(([o, x]) => [o, x.P]));
	const [quadril, pescoco] = [antes.Hips[1], antes.Neck[1]];
	// do quadril ao pescoço o tronco encolhe por igual; do quadril para baixo, a bacia sobe inteira
	const altura = y => y >= pescoco ? y : y <= quadril ? y + quadril_sobe : pescoco - (pescoco - y) * (pescoco - quadril - quadril_sobe) / (pescoco - quadril);
	const noTronco = p => [p[0], altura(p[1]), p[2]];
	const novo = {};
	for (const [o, p] of Object.entries(antes))
		novo[o] = noTronco(p);
	novo.Root = antes.Root;
	for (const l of ['.L', '.R']) {
		const de = o => antes[o + l];
		const lado = Math.sign(de('UpperArm')[0]);
		novo['UpperArm' + l] = mais(noTronco(de('UpperArm')), [-lado * ombro[0], ombro[1], 0]);
		novo['Forearm' + l] = mais(novo['UpperArm' + l], sub(de('Forearm'), de('UpperArm')), braco[0]);
		novo['Hand' + l] = mais(novo['Forearm' + l], sub(de('Hand'), de('Forearm')), braco[1]);
		for (const o of ['Fingers', 'Thumb'])
			novo[o + l] = mais(novo['Hand' + l], sub(de(o), de('Hand')));
		const pe = de('Foot');
		const cresce = (novo['Thigh' + l][1] - pe[1]) / (de('Thigh')[1] - pe[1]);
		novo['Shin' + l] = [de('Shin')[0], pe[1] + (de('Shin')[1] - pe[1]) * cresce, de('Shin')[2]];
		novo['Foot' + l] = pe;
		novo['Toe' + l] = de('Toe');
	}
	const giro = {};
	const estica = {};
	for (const o in G) {
		const [n, l] = o.split('.');
		const base = SEGUE[n] ?? n;
		if (!l || !PONTA[base])
			continue;
		const [a, b] = [antes, novo].map(x => sub(x[PONTA[base] + '.' + l], x[base + '.' + l]));
		giro[o] = arco(a, b);
		if (n == base)
			estica[o] = { rumo: a.map(x => x / Math.hypot(...a)), cresce: Math.hypot(...b) - Math.hypot(...a), tamanho: Math.hypot(...a), inteiro: n == 'UpperArm' ? ombro_inteiro : 0 };
		G[o].Q = mul(giro[o], G[o].Q);
	}
	for (const o in G)
		G[o].P = novo[o];
	const leva = (o, p) => {
		const [n, l] = o.split('.');
		if (!l)
			return noTronco(p);
		const d = sub(p, antes[o]);
		// a clavícula leva o que está sobre ela cada vez mais, do pescoço ao ombro: a pele sobe em rampa, e não em degrau
		if (n == 'Clavicle') {
			const osso = sub(antes['UpperArm.' + l], antes[o]);
			const t = Math.min(1, Math.max(0, vezes(d, osso) / vezes(osso, osso)));
			return mais(noTronco(p), sub(novo['UpperArm.' + l], noTronco(antes['UpperArm.' + l])), t);
		}
		const e = estica[o];
		const andou = e ? vezes(d, e.rumo) / e.tamanho : 0;
		// antes da junta, o que tem parte inteira não encolhe
		const comprido = e ? mais(d, e.rumo, (e.inteiro ? Math.max(0, andou - e.inteiro) / (1 - e.inteiro) : andou) * e.cresce) : d;
		return mais(novo[o], giro[o] ? rot(giro[o], comprido) : comprido);
	};
	return (q, OSSOS) => {
		const p = [0, 0, 0];
		const soma = q.w.reduce((s, x) => s + x, 0);
		q.j.forEach((o, k) => {
			if (q.w[k])
				leva(OSSOS[o], q.p).forEach((x, i) => p[i] += x * q.w[k] / soma);
		});
		return { ...q, p };
	};
}

// as medidas entram no próprio corpo. "desloca" é o deslocamentos do medidas.mjs, já com os pontos dele
export function assumirMedidas(pontos, medidas, desloca) {
	const D = desloca();
	return pontos.map((q, i) => {
		const soma = c => D.reduce((s, d) => mais(s, d[c][i], medidas[d.nome] ?? 0), [0, 0, 0]);
		const n = mais(q.n, soma('n'));
		return { ...q, p: mais(q.p, soma('p')), n: n.map(x => x / (Math.hypot(...n) || 1)) };
	});
}

// desfaz o relevo do músculo. Pontos no mesmo lugar andam juntos, para a emenda da pintura não abrir
export function alisarRelevo(pontos, I, ossos, alisa) {
	const chave = q => q.p.map(v => v.toFixed(4)).join();
	const lugares = new Map();
	const de = pontos.map(q => lugares.get(chave(q)) ?? lugares.set(chave(q), lugares.size).get(chave(q)));
	const P = [];
	const N = [];
	const vezesDele = [];
	const doPano = new Set(pontos.flatMap((q, i) => q.cor == null ? [] : [de[i]])); // a beirada da roupa não anda: ela ficava ondulada
	const vizinhos = [...lugares].map(() => new Set());
	pontos.forEach((q, i) => {
		P[de[i]] = q.p;
		N[de[i]] = mais(N[de[i]] ?? [0, 0, 0], q.n);
		vezesDele[de[i]] = doPano.has(de[i]) ? 0 : q.j.reduce((s, o, k) => s + (alisa[ossos[o]] ?? 0) * q.w[k], 0);
	});
	for (let i = 0; i < I.length; i += 3)
		for (const [a, b] of [[0, 1], [1, 2], [2, 0]]) {
			vizinhos[de[I[i + a]]].add(de[I[i + b]]);
			vizinhos[de[I[i + b]]].add(de[I[i + a]]);
		}
	const media = (v, i) => [...vizinhos[i]].reduce((s, j) => mais(s, v[j]), [0, 0, 0]).map(x => x / vizinhos[i].size);
	for (let vez = 0; vez < Math.max(...vezesDele); vez++)
		for (const v of [P, N]) {
			const novo = v.map((p, i) => {
				const quanto = Math.min(1, Math.max(0, vezesDele[i] - vez)) / 2;
				return quanto && vizinhos[i].size ? mais(p, sub(media(v, i), p), quanto) : p;
			});
			novo.forEach((p, i) => v[i] = p);
		}
	return pontos.map((q, i) => vezesDele[de[i]] ? { ...q, p: P[de[i]], n: N[de[i]].map(x => x / Math.hypot(...N[de[i]])) } : q);
}
