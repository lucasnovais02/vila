// Troca as mãos de um corpo pelas de outro modelo, na medida e na cor dele. É usado pelo fazer_pecas.mjs, para quem tem "mao" em modelos.json.
// De onde a mão vem, o tamanho e o resto das medidas estão em tabelas/maos.json. A direita é o espelho da esquerda.
//
// O que ela faz:
// - Alinha as juntas dos quatro dedos em três fileiras retas. Assim um osso só dobra os quatro, e o punho fecha sem vão.
// - Corta a mão antiga no pulso, leva a beirada da nova ao mesmo contorno, e fecha a emenda com uma tira que divide os pontos com os dois lados.
// - Copia a pintura da mão nova para um canto vazio da imagem do corpo, na cor da pele em volta do corte.
import path from 'node:path';
import fs from 'node:fs';
import { RAIZ, tabela } from './tabelas.mjs';
import { esc, lerGltf, som, sub, unir } from './animacoes_prontas.mjs';
import { aparar } from './cortar_pecas.mjs';
import { diminuir } from './diminuir_mao.mjs';
import { preencher } from './pintar_com_desenho.mjs';
import { abrir } from './png.mjs';

const MAOS = tabela('maos');
const LADOS = { '.L': 1, '.R': -1 };
const DEDOS = ['index', 'middle', 'ring', 'pinky'];
const DO_BRACO = ['Forearm', 'Hand', 'Fingers', 'Thumb'];

// osso a mais → o osso em que está preso. Só tem quem trocou a mão: as unhas são a terceira fileira dos dedos, e o polegar dobra em dois lugares
export const DA_MAO = { 'Unhas.L': 'Pontas.L', 'PontaThumb.L': 'Thumb.L', 'Unhas.R': 'Pontas.R', 'PontaThumb.R': 'Thumb.R' };

// Com "leque" em maos.json, cada dedo tem os seus três ossos, e as fileiras ficam sem pele: são a referência de quem fecha a mão e de quem mede.
// Com os dedos presos às fileiras, a mão aberta dobrava os quatro por igual e parecia uma concha. No punho, os dois jeitos dão no mesmo.
const NOMES_DOS_DEDOS = ['Indicador', 'Medio', 'Anelar', 'Minimo'];
export const FILEIRAS = ['Fingers', 'Pontas', 'Unhas'];
export const SOLTOS = Object.fromEntries(Object.keys(LADOS).flatMap(l => NOMES_DOS_DEDOS.flatMap(d => [[d + 1 + l, 'Hand' + l], [d + 2 + l, d + 1 + l], [d + 3 + l, d + 2 + l]])));
// a fileira de um osso solto: 'Medio2.L' é de 'Pontas.L'. Os outros são deles mesmos
export const fileiraDo = o => SOLTOS[o] ? FILEIRAS[o.at(-3) - 1] + o.slice(-2) : o;

const entre = (a, b, x) => {
	const t = Math.min(1, Math.max(0, (x - a) / (b - a)));
	return t * t * (3 - 2 * t);
};
const reta = (xs, ys, x) => {
	let i = 0;
	while (i < xs.length - 2 && x > xs[i + 1])
		i++;
	return ys[i] + (ys[i + 1] - ys[i]) * (x - xs[i]) / (xs[i + 1] - xs[i]);
};
const cruz = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const vezes = (a, b) => a.reduce((s, v, k) => s + v * b[k], 0);
const chave = p => p.map(v => v.toFixed(5)).join();
const media = (v, f) => [0, 1, 2].map(k => v.reduce((s, x) => s + f(x)[k], 0) / v.length);

// a normal de cada ponto, lisa, contando juntos os que estão no mesmo lugar
function alisar(tri) {
	const n = new Map();
	for (const t of tri) {
		const [a, b, c] = t.map(q => q.p);
		const f = cruz(sub(b, a), sub(c, a));
		for (const q of t)
			n.set(chave(q.p), som(n.get(chave(q.p)) ?? [0, 0, 0], f));
	}
	for (const q of tri.flat())
		q.n = unir(n.get(chave(q.p)));
}

// A mão de fora, em metros e contada do pulso: [para os dedos, para o polegar, para fora da palma]
const abertas = {};
function abrirMao(nome) {
	if (abertas[nome])
		return abertas[nome];
	const T = MAOS[nome];
	const m = lerGltf(path.join(RAIZ, T.arquivo));
	const parte = m.j.meshes.flatMap(x => x.primitives).find(p => m.j.materials[p.material].name == T.material);
	const pele = m.j.skins[m.j.nodes.find(n => n.mesh != null && m.j.meshes[n.mesh].primitives.includes(parte)).skin];
	const ossos = pele.joints.map(i => m.j.nodes[i].name);
	const em = (k, n) => {
		const v = m.dados(parte.attributes[k]);
		return [...Array(v.length / n)].map((_, i) => v.slice(i * n, i * n + n));
	};
	const [P, UV, Jo, W, I] = [em('POSITION', 3), em('TEXCOORD_0', 2), em('JOINTS_0', 4), em('WEIGHTS_0', 4), m.dados(parte.indices)];
	const pesos = i => W[i].flatMap((w, k) => w > 0 ? [[ossos[Jo[i][k]], w]] : []);
	const daMao = o => o.endsWith('_l') && /^(index|middle|ring|pinky|thumb)_/.test(o);

	// na pintura, a mão é uma ilha que acaba em um anel no pulso, e há unhas soltas. É por ali que ela se separa do braço
	const g = [...P.keys()];
	const ilha = x => {
		while (g[x] != x)
			x = g[x] = g[g[x]];
		return x;
	};
	for (let i = 0; i < I.length; i += 3) {
		g[ilha(I[i])] = ilha(I[i + 1]);
		g[ilha(I[i])] = ilha(I[i + 2]);
	}
	const quais = new Set(P.keys().filter(i => pesos(i).reduce((s, [o, w]) => s + (daMao(o) ? w : 0), 0) > .5).map(ilha));

	// as juntas, com a dobra dos quatro dedos um pouco inclinada, como em uma mão de verdade: o rumo dos dedos é o que faz esquina com ela
	const pulso = m.no.hand_l.P;
	const junta = (d, k) => sub(m.no[d + '_' + k + '_l'].P, pulso);
	const cima = [0, 1, 0];
	// de quais dedos é este ponto, e quanto de cada um. Na palma, onde nenhum manda, os dois mais perto
	const deQuais = (i, p) => {
		const w = DEDOS.map(d => pesos(i).reduce((s, [o, x]) => s + (o.startsWith(d) ? x : 0), 0));
		const soma = w.reduce((s, x) => s + x, 0);
		if (soma > .05)
			return w.map(x => x / soma);
		let k = 0;
		while (k < 2 && p[2] < z[k + 1])
			k++;
		const u = entre(z[k], z[k + 1], p[2]);
		return w.map((_, n) => n == k ? 1 - u : n == k + 1 ? u : 0);
	};
	const inclina = Math.tan(T.fileiras_inclinam * Math.PI / 180);
	const eixo = unir([inclina, 0, 1]);
	const rumo = unir(cruz(cima, eixo));
	const D = DEDOS.map(d => ['01', '02', '03', '04_leaf'].map(k => junta(d, k)));
	const z = D.map(d => d[0][2]);
	const fileira = [0, 1, 2].map(k => D.reduce((s, d) => s + vezes(d[k], rumo), 0) / 4 + T.fileiras_vao[k]);
	// cada dedo estica ou encolhe ao longo dele, até as juntas caírem nas fileiras. Entre um dedo e outro, o meio-termo
	const ponta = de => Math.min(T.ponta_do_dedo[1], Math.max(T.ponta_do_dedo[0], de[3] - de[2]));
	const alinhado = p => {
		const x = vezes(p, rumo);
		const novo = D.map(d => {
			const de = d.map(j => vezes(j, rumo));
			return x > de[3] ? x + fileira[2] + ponta(de) - de[3] : reta([de[0] - T.palma_acompanha, ...de], [de[0] - T.palma_acompanha, ...fileira, fileira[2] + ponta(de)], Math.max(x, de[0] - T.palma_acompanha));
		});
		let k = 0; // z desce do indicador para o mínimo
		while (k < 2 && p[2] < z[k + 1])
			k++;
		const u = entre(z[k], z[k + 1], p[2]);
		return som(p, esc(rumo, x < Math.min(...D.map(d => vezes(d[0], rumo))) - T.palma_acompanha ? 0 : novo[k] + (novo[k + 1] - novo[k]) * u - x));
	};
	// os dedos engrossam em volta do meio deles. O polegar, em volta da linha das suas juntas
	const POLEGAR = ['01', '02', '03', '04_leaf'].map(k => junta('thumb', k));
	const engrossar = (p, i) => {
		let r = p;
		DEDOS.forEach((d, n) => {
			const u = entre(.3, 1, pesos(i).reduce((s, [o, w]) => s + (o.startsWith(d) ? w : 0), 0)) * (T.dedos_engrossam - 1);
			const meio = [1, 2].map(c => reta(D[n].map(j => j[0]), D[n].map(j => j[c]), p[0]));
			r = som(r, [0, (p[1] - meio[0]) * u, (p[2] - meio[1]) * u]);
		});
		const u = entre(.3, 1, pesos(i).reduce((s, [o, w]) => s + (/^thumb_0[234]/.test(o) ? w : 0), 0)) * (T.polegar_engrossa - 1);
		const linha = unir(sub(POLEGAR[3], POLEGAR[1]));
		const v = sub(p, POLEGAR[1]);
		return som(r, esc(sub(v, esc(linha, vezes(v, linha))), u));
	};
	const alturas = [0, 1, 2].map(k => D.reduce((s, d) => s + d[k][1], 0) / 4);
	// os nós da mão ficam atrás da junta de fora: é ali que o punho dobra, e só assim a ponta dos dedos cabe entre eles e a palma
	const nos = fileira[0] - T.nos_atras;
	const [dedos, pontas, unhas] = [nos, fileira[1], fileira[2]].map((x, k) => som(esc(rumo, x), esc(cima, alturas[k])));
	// os dedos do polegar não se movem
	const doPolegar = i => entre(.2, .8, pesos(i).reduce((s, [o, w]) => s + (o.startsWith('thumb') ? w : 0), 0));
	const paraDedos = unir(dedos);
	const local = v => [vezes(v, paraDedos), vezes(v, eixo), vezes(v, unir(cruz(paraDedos, eixo)))].map(x => x * T.escala);
	const NOVOS = [[/^hand|^lowerarm/, 'Hand'], [/^thumb_01/, 'Thumb'], [/^thumb/, 'PontaThumb'], [/_01/, 'Fingers'], [/_02/, 'Pontas'], [/./, 'Unhas']];
	const pontos = P.map((p, i) => {
		if (!quais.has(ilha(i)))
			return null;
		const v = engrossar(sub(p, pulso), i);
		const u = doPolegar(i);
		const peso = {};
		for (const [o, w] of pesos(i)) {
			const nome = NOVOS.find(([re]) => re.test(o))[1];
			peso[nome] = (peso[nome] ?? 0) + w;
		}
		const fica = som(esc(alinhado(v), 1 - u), esc(v, u));
		const dobra = (peso.Hand ?? 0) * entre(nos - T.nos_macios, nos + T.nos_macios, vezes(fica, rumo));
		if (dobra) {
			peso.Hand -= dobra;
			peso.Fingers = (peso.Fingers ?? 0) + dobra;
		}
		return { p: local(fica), t: UV[i], ilha: ilha(i), peso, quais: deQuais(i, v) };
	});
	const ossosDela = { Fingers: local(dedos), Pontas: local(pontas), Unhas: local(unhas), Thumb: local(junta('thumb', '01')), PontaThumb: local(junta('thumb', '02')) };
	// as juntas de cada dedo ficam na linha da fileira, e por isso o punho fecha igual
	const ossosSoltos = Object.fromEntries(NOMES_DOS_DEDOS.flatMap((d, n) => [nos, fileira[1], fileira[2]].map((x, k) => [d + (k + 1), local(som(som(esc(rumo, x), esc(cima, alturas[k])), esc(eixo, vezes(D[n][k], eixo))))])));
	for (const q of pontos)
		if (q)
			q.fechada = fechar(q, ossosDela, T.dobra_ao_diminuir);
	const tri = [];
	for (let i = 0; i < I.length; i += 3)
		if (pontos[I[i]])
			tri.push([0, 1, 2].map(k => pontos[I[i + k]]));
	diminuir(tri, T.triangulos);
	return abertas[nome] = { T, tri, img: abrir(fs.readFileSync(path.join(path.dirname(path.join(RAIZ, T.arquivo)), T.pintura))), ossos: ossosDela, soltos: T.leque ? ossosSoltos : {} };
}

// Onde um ponto vai parar com as três fileiras dobradas, em graus cada uma. Serve para saber que pontos a dobra usa
function fechar(q, ossos, graus) {
	let r = q.p.map(() => 0);
	let [onde, soma] = [[0, 0, 0], 0]; // a junta da vez, já dobrada
	let antes = [0, 0, 0];
	const virar = (v, a) => [v[0] * Math.cos(a) - v[2] * Math.sin(a), v[1], v[0] * Math.sin(a) + v[2] * Math.cos(a)];
	const total = Object.values(q.peso).reduce((s, w) => s + w, 0);
	const preso = ['Fingers', 'Pontas', 'Unhas'].reduce((s, o) => s + (q.peso[o] ?? 0), 0);
	r = esc(q.p, (total - preso) / total);
	for (const [k, o] of ['Fingers', 'Pontas', 'Unhas'].entries()) {
		onde = som(onde, virar(sub(ossos[o], antes), soma));
		soma += graus[k] * Math.PI / 180;
		antes = ossos[o];
		r = som(r, esc(som(onde, virar(sub(q.p, ossos[o]), soma)), (q.peso[o] ?? 0) / total));
	}
	return r;
}

// O anel aberto de uma malha, como lista de pontos em volta. So as bordas em que "vale" diz sim
function anel(tri, vale) {
	const lados = new Map();
	for (const t of tri)
		for (let i = 0; i < 3; i++)
			lados.set(chave(t[i].p) + '|' + chave(t[(i + 1) % 3].p), t[i]);
	const r = new Map();
	for (const [c, q] of lados) {
		const [a, b] = c.split('|');
		if (a != b && !lados.has(b + '|' + a) && vale(q))
			r.set(a, q);
	}
	return [...r.values()];
}

// Um quadrado livre na imagem, em pontos: nenhum triângulo usa. Os já dados ficam em "ocupada"
const CASAS = 128;
function lugarLivre(ocupada, w, h) {
	for (let y = 1; y + h < CASAS; y++)
		for (let x = 1; x + w < CASAS; x++) {
			let livre = true;
			for (let b = -1; b <= h && livre; b++)
				for (let a = -1; a <= w && livre; a++)
					livre = !ocupada[(y + b) * CASAS + x + a];
			if (!livre)
				continue;
			for (let b = 0; b < h; b++)
				ocupada.fill(1, (y + b) * CASAS + x, (y + b) * CASAS + x + w);
			return [x / CASAS, y / CASAS];
		}
	throw Error('não há lugar livre na imagem para a pintura da mão');
}

// pontos: o corpo, já em metros, três por triângulo. G: onde fica cada osso, que muda nas mãos.
// Devolve o corpo com a mão nova, e "pintar", para chamar depois do resto da pintura
export function trocarMaos(M, G, ossos, pontos) {
	const mao = abrirMao(M.linha.mao);
	const { T } = mao;
	let corpo = [];
	for (let i = 0; i < pontos.length; i += 3)
		corpo.push(pontos.slice(i, i + 3));
	const pinturas = [];
	for (const [l, lado] of Object.entries(LADOS)) {
		const doBraco = new Set(DO_BRACO.map(o => ossos.indexOf(o + l)));
		const pulso = G['Hand' + l].P;
		const dedos = unir(sub(G['Fingers' + l].P, pulso));
		const ateO = sub(G['Thumb' + l].P, pulso);
		const polegar = unir(sub(ateO, esc(dedos, vezes(ateO, dedos))));
		const palma = esc(cruz(dedos, polegar), lado);
		const noCorpo = v => som(pulso, som(esc(dedos, v[0]), som(esc(polegar, v[1]), esc(palma, v[2]))));

		// ---------- o corte no braço
		const braco = unir(som(dedos, unir(sub(pulso, G['Forearm' + l].P))));
		const corte = som(pulso, esc(braco, T.corte));
		const passou = p => vezes(sub(p, corte), braco);
		const deste = q => q.j.every((o, k) => !q.w[k] || doBraco.has(o) || ossos[o] == 'UpperArm' + l);
		corpo = corpo.flatMap(t => {
			if (!t.every(deste) || t.every(q => passou(q.p) < 0))
				return [t];
			return aparar(t.map(q => ({ ...q, i: q })), t.map(q => -passou(q.p))).map(n => n.map(q => ({ ...q.i, p: q.p, n: q.n, t: q.t })));
		});
		// o braço que ficou não acompanha mais os dedos, que agora são outros
		for (const t of corpo)
			for (const q of t)
				if (!q.mao && q.j.some((o, k) => q.w[k] && ['Fingers' + l, 'Thumb' + l].includes(ossos[o])))
					q.j = q.j.map(o => ['Fingers' + l, 'Thumb' + l].includes(ossos[o]) ? ossos.indexOf('Hand' + l) : o);
		const noCorte = q => Math.abs(passou(q.p)) < 1e-6;
		const daqui = anel(corpo.filter(t => t.some(noCorte)), noCorte);
		const centro = media(daqui, q => q.p);
		const angulo = p => Math.atan2(vezes(sub(p, centro), polegar), vezes(sub(p, centro), palma));
		const volta = v => v.map(q => ({ q, a: angulo(q.p) })).sort((x, y) => x.a - y.a);
		const roda = volta(daqui);
		// o que há no anel do braço em uma direção: os dois pontos vizinhos, e quanto de cada um
		const vizinhos = a => {
			let k = roda.findIndex(x => x.a > a);
			if (k < 0)
				k = 0;
			const [x, y] = [roda.at(k - 1), roda[k]];
			const vao = (y.a - x.a + 2 * Math.PI) % (2 * Math.PI) || 1;
			const u = ((a - x.a + 2 * Math.PI) % (2 * Math.PI)) / vao;
			return [[x.q, 1 - u], [y.q, u]];
		};
		const mistura = (a, f) => vizinhos(a).reduce((s, [q, u]) => som(s, esc(f(q), u)), [0, 0, 0]);
		const deLado = p => {
			const v = sub(p, centro);
			return sub(v, esc(braco, vezes(v, braco)));
		};
		const raio = a => Math.hypot(...deLado(mistura(a, q => q.p)));

		// ---------- a mão no lugar, com a beirada no contorno do braço
		let nova = mao.tri.map(t => t.map(q => ({ ...q, p: noCorpo(q.p) })));
		if (lado < 0)
			nova = nova.map(([a, b, c]) => [a, c, b]);
		const pertoDoPulso = q => q.peso.Hand > .5 && vezes(sub(q.p, pulso), dedos) < .03;
		const dela = anel(nova, pertoDoPulso);
		const meioDela = media(dela, q => q.p);
		const rodaDela = volta(dela.map(q => ({ ...q, p: som(q.p, sub(centro, meioDela)) })));
		// a que distância do meio, e a que altura, está a beirada dela em uma direção
		const beiradaDela = a => {
			const n = rodaDela.length;
			let k = rodaDela.findIndex(x => x.a > a);
			if (k < 0)
				k = 0;
			const [x, y] = [rodaDela[(k + n - 1) % n], rodaDela[k]];
			const u = ((a - x.a + 2 * Math.PI) % (2 * Math.PI)) / ((y.a - x.a + 2 * Math.PI) % (2 * Math.PI) || 1);
			const p = som(esc(x.q.p, 1 - u), esc(y.q.p, u));
			return { raio: Math.hypot(...deLado(p)), altura: vezes(sub(p, centro), braco) };
		};
		const naBeirada = new Set(dela.map(q => chave(q.p)));
		const ajeitado = new Map();
		for (const q of nova.flat()) {
			const c = chave(q.p);
			if (!ajeitado.has(c)) {
				const solto = som(q.p, sub(centro, meioDela));
				const dali = beiradaDela(angulo(solto));
				const longe = Math.max(0, vezes(sub(solto, centro), braco) - dali.altura);
				const quanto = naBeirada.has(c) ? 1 : 1 - entre(0, T.emenda_acaba, longe);
				const p = som(q.p, esc(sub(centro, meioDela), quanto));
				const a = angulo(p);
				const v = deLado(p);
				const r = som(p, esc(v, (raio(a) / dali.raio - 1) * quanto));
				// a beirada fica toda na mesma altura, logo depois do corte, e o que está perto dela vai junto
				ajeitado.set(c, { p: som(r, esc(braco, (T.tira - dali.altura) * quanto)), a, longe, beirada: naBeirada.has(c) });
			}
			Object.assign(q, ajeitado.get(c));
		}

		// ---------- a tira que fecha a emenda
		const fim = volta(anel(nova, q => q.beirada));
		const tira = [];
		const [A, B] = [roda, fim];
		let [i, k] = [0, 0];
		const angA = n => A[n % A.length].a + (n >= A.length ? 2 * Math.PI : 0);
		const angB = n => B[n % B.length].a + (n >= B.length ? 2 * Math.PI : 0);
		while (i < A.length || k < B.length) {
			const a = { ...A[i % A.length].q, daqui: true };
			const b = B[k % B.length].q;
			if (k >= B.length || i < A.length && angA(i + 1) <= angB(k + 1))
				tira.push([a, { ...A[++i % A.length].q, daqui: true }, b]);
			else
				tira.push([a, B[++k % B.length].q, b]);
		}
		for (const t of tira) {
			const b = t.find(q => !q.daqui);
			for (const [n, q] of t.entries())
				if (q.daqui)
					t[n] = { ...b, p: q.p, a: angulo(q.p), daqui: true };
				else
					t[n] = { ...q, t: b.t, ilha: b.ilha };
			const fora = vezes(cruz(sub(t[1].p, t[0].p), sub(t[2].p, t[0].p)), deLado(t[0].p));
			if (fora < 0)
				t.reverse();
		}
		nova.push(...tira);
		alisar(nova);

		// ---------- perto do corte, a luz e os pesos são os do braço
		const noBraco = nova.flat().map(q => ({ ...q }));
		for (const q of noBraco) {
			const doCorte = 1 - entre(0, T.emenda_acaba, q.longe);
			q.n = unir(som(esc(q.n, 1 - doCorte), esc(unir(mistura(q.a, x => x.n)), doCorte)));
			const peso = {};
			const por = (o, w) => peso[o] = (peso[o] ?? 0) + w;
			for (const [o, w] of Object.entries(q.peso)) {
				const k = FILEIRAS.indexOf(o) + 1;
				if (T.leque && k)
					q.quais.forEach((x, n) => x && por(NOMES_DOS_DEDOS[n] + k + l, w * x * (1 - doCorte)));
				else
					por(o + l, w * (1 - doCorte));
			}
			for (const [x, u] of vizinhos(q.a))
				x.j.forEach((o, n) => x.w[n] && por(ossos[o], x.w[n] * u * doCorte));
			const soma = Object.values(peso).reduce((s, w) => s + w, 0);
			q.mao = Object.entries(peso).map(([o, w]) => [o, w / soma]).filter(([, w]) => w > 1e-3).sort((x, y) => y[1] - x[1]).slice(0, 4);
			if (T.leque) {
				const ficou = q.mao.reduce((s, [, w]) => s + w, 0);
				q.mao = q.mao.map(([o, w]) => [o, w / ficou]);
			}
		}
		// para as contas do corpo, que só conhecem os ossos de sempre
		const SEMPRE = { ['Pontas' + l]: 'Fingers' + l, ['Unhas' + l]: 'Fingers' + l, ['PontaThumb' + l]: 'Thumb' + l };
		for (const o in mao.soltos)
			SEMPRE[o + l] = 'Fingers' + l;
		const prontos = noBraco.map(q => {
			const j = new Map();
			for (const [o, w] of q.mao)
				j.set(SEMPRE[o] ?? o, (j.get(SEMPRE[o] ?? o) ?? 0) + w);
			const lista = [...j].sort((x, y) => y[1] - x[1]);
			while (lista.length < 4)
				lista.push(['Root', 0]);
			return { ...q, cor: undefined, j: lista.map(([o]) => ossos.indexOf(o)), w: lista.map(([, w]) => w) };
		});
		for (const q of prontos)
			q.doBraco = mistura(q.a, x => M.cor(...x.t));
		pinturas.push({ pontos: prontos });
		for (let n = 0; n < prontos.length; n += 3)
			corpo.push(prontos.slice(n, n + 3));

		// ---------- os ossos da mão nova
		const Q = G['Hand' + l].Q;
		G['Fingers' + l].P = noCorpo(mao.ossos.Fingers);
		G['Thumb' + l].P = noCorpo(mao.ossos.Thumb);
		G['Pontas' + l] = { P: noCorpo(mao.ossos.Pontas), Q: G['Fingers' + l].Q };
		G['PontaThumb' + l] = { P: noCorpo(mao.ossos.PontaThumb), Q: G['Thumb' + l].Q };
		for (const o in mao.soltos)
			G[o + l] = { P: noCorpo(mao.soltos[o]), Q: G['Fingers' + l].Q };
		// as unhas nascem viradas: +Y para os dedos e +Z para o polegar. É por elas que o jogo sabe para onde a mão olha
		G['Unhas' + l] = { P: noCorpo(mao.ossos.Unhas), Q: daBase(cruz(dedos, polegar), dedos, polegar) };
	}
	const pintar = prepararPintura(M, mao, corpo, pinturas);
	return { corpo: corpo.flat(), pintar };
}

// o giro cujos eixos são estes
function daBase(x, y, z) {
	const s = 1 + x[0] + y[1] + z[2];
	if (s > .01)
		return unir([y[2] - z[1], z[0] - x[2], x[1] - y[0], s]);
	// meia volta: qualquer um dos outros três números serve de partida
	const m = [x, y, z];
	const i = [0, 1, 2].reduce((r, k) => m[k][k] > m[r][r] ? k : r, 0);
	const [j, k] = [(i + 1) % 3, (i + 2) % 3];
	const q = [0, 0, 0, m[j][k] - m[k][j]];
	q[i] = 1 + m[i][i] - m[j][j] - m[k][k];
	q[j] = m[i][j] + m[j][i];
	q[k] = m[i][k] + m[k][i];
	return unir(q);
}

// Dá um lugar na imagem a cada recorte da pintura da mão, e devolve quem a pinta
function prepararPintura(M, mao, corpo, pinturas) {
	const { T, img } = mao;
	const { w, h, rgb } = M.img;
	const ocupada = new Uint8Array(CASAS * CASAS);
	const casa = v => Math.min(CASAS - 1, Math.max(0, v * CASAS | 0));
	for (const t of corpo) {
		if (t[0].mao)
			continue;
		const [us, vs] = [0, 1].map(k => t.map(q => casa(q.t[k])));
		for (let y = Math.min(...vs); y <= Math.max(...vs); y++)
			ocupada.fill(1, y * CASAS + Math.min(...us), y * CASAS + Math.max(...us) + 1);
	}
	const lugares = [];
	for (const { pontos } of pinturas)
		for (const ilha of new Set(pontos.map(q => q.ilha))) {
			const dela = pontos.filter(q => q.ilha == ilha);
			const [u, v] = [0, 1].map(k => dela.reduce((r, q) => Math.min(r, q.t[k]), 1));
			const [cw, ch] = [u, v].map((x, k) => Math.ceil((dela.reduce((r, q) => Math.max(r, q.t[k]), 0) - x) * T.pintura_encolhe * CASAS));
			const [x0, y0] = lugarLivre(ocupada, cw, ch);
			lugares.push([x0, y0, cw / CASAS, ch / CASAS]);
			for (const q of dela)
				Object.assign(q, { de: q.t, t: [x0 + (q.t[0] - u) * T.pintura_encolhe, y0 + (q.t[1] - v) * T.pintura_encolhe] });
		}
	const cor = (u, v) => {
		const k = ((v * img.h | 0) * img.w + (u * img.w | 0)) * 3;
		return [img.rgb[k], img.rgb[k + 1], img.rgb[k + 2]];
	};
	// da pintura dela só vem o claro e o escuro: o tom é o da nossa pele, senão a mão parece uma luva
	const claro = c => c[0] + c[1] + c[2];
	const tons = pinturas[0].pontos.map(q => claro(cor(...q.de)));
	const meio = tons.sort((a, b) => a - b)[tons.length >> 1];
	return () => {
		const tem = new Uint8Array(w * h);
		for (const { pontos } of pinturas) {
			const beirada = pontos.filter(q => q.beirada);
			// a cor da pele do corpo, tão clara quanto a beirada do corte. Com "cor_do_pulso", o próprio tom da beirada: a do corpo é a do rosto, e a mão saía mais pálida que o braço
			const noPulso = media(beirada, q => q.doBraco);
			const pele = T.cor_do_pulso ? noPulso : esc(M.pele, claro(noPulso) / claro(M.pele));
			for (let i = 0; i < pontos.length; i += 3) {
				const t = pontos.slice(i, i + 3);
				preencher(t.map(q => [q.t[0] * w, q.t[1] * h]), w, h, (o, u) => {
					const em = f => t.reduce((s, q, n) => s + f(q) * u[n], 0);
					const luz = (claro(cor(em(q => q.de[0]), em(q => q.de[1]))) / meio) ** T.contraste;
					const perto = 1 - entre(0, T.cor_acaba, em(q => q.longe));
					tem[o] = 1;
					for (let k = 0; k < 3; k++) {
						const na = pele[k] * luz;
						rgb[o * 3 + k] = Math.min(255, na + (em(q => q.doBraco[k]) - na) * perto);
					}
				});
			}
		}
		// a cor passa um pouco da beirada de cada recorte
		for (let volta = 0; volta < T.cor_passa; volta++) {
			const novos = [];
			for (const [x0, y0, cw, ch] of lugares)
				for (let y = (y0 - 1 / CASAS) * h | 0; y < (y0 + ch + 1 / CASAS) * h; y++)
					for (let x = (x0 - 1 / CASAS) * w | 0; x < (x0 + cw + 1 / CASAS) * w; x++) {
						const o = y * w + x;
						const v = tem[o] ? undefined : [o - 1, o + 1, o - w, o + w].find(n => tem[n]);
						if (v !== undefined)
							novos.push([o, v]);
					}
			for (const [o, v] of novos) {
				rgb.copy(rgb, o * 3, v * 3, v * 3 + 3);
				tem[o] = 1;
			}
		}
	};
}
