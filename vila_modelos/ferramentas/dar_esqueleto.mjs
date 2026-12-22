// Dá um esqueleto a um modelo que veio sem, copiando o de outro. É usado pelo preparar_modelo.mjs.
// Se a pose ou as proporções são outras, "juntas" diz onde fica cada osso no modelo novo, e o outro é posto na mesma pose antes da cópia.
// Cada ponto da malha segue os ossos dos pontos mais próximos no outro modelo. A saia segue as duas pernas ao mesmo tempo.
// Os originais só são lidos. Devolve um arquivo temporário.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { arco, esc, inv, ler, matriz, mul, PONTA, rot, SEGUE, som, sub } from './animacoes_prontas.mjs';
import { gravar } from './glb.mjs';
import { abrir } from './png.mjs';
const VIZINHOS = 6;
const ALISAR = 4;
const ALISAR_DOBRAS = 8;
const GROSSURA = .05; // pontos do outro modelo que cada um escuta, quantas vezes a malha é alisada, e até onde um braço manda
const entre = (a, b, x) => {
	const t = Math.min(1, Math.max(0, (x - a) / (b - a)));
	return t * t * (3 - 2 * t);
};

// Leva o outro modelo à pose do novo: cada osso vai para a sua junta, gira para apontar para a seguinte e estica o que faltar. Muda d.no
export function mudarPose(d, juntas) {
	const antes = Object.fromEntries(Object.entries(d.no).map(([o, x]) => [o, { P: x.P, Q: x.Q }]));
	const leva = {};
	for (const o in d.no) {
		const [n, l] = o.split('.');
		const base = (SEGUE[n] ?? n) + '.' + l;
		const ponta = PONTA[SEGUE[n] ?? n] + '.' + l;
		const P = juntas[o] ?? antes[o].P;
		leva[o] = { P, giro: [0, 0, 0, 1], estica: 1 };
		if (antes[ponta]) {
			const a = sub(antes[ponta].P, antes[base].P);
			const b = sub(juntas[ponta], juntas[base]);
			leva[o] = { P, giro: arco(a, b), estica: Math.hypot(...b) / Math.hypot(...a) };
		}
		d.no[o].P = P;
		d.no[o].Q = mul(leva[o].giro, antes[o].Q);
	}
	const nos = {};
	const anda = (i, pai) => {
		const { name, children } = d.j.nodes[i];
		const x = d.no[name];
		nos[name] = pai ? { translation: rot(inv(pai.Q), sub(x.P, pai.P)), rotation: mul(inv(pai.Q), x.Q) } : { translation: x.P, rotation: x.Q };
		for (const c of children ?? [])
			anda(c, x);
	};
	for (const r of d.j.scenes[0].nodes)
		anda(r);
	const ossos = d.j.skins[0].joints.map(i => d.j.nodes[i].name);
	const A = d.j.meshes[0].primitives[0].attributes;
	const [p, n, j, w] = ['POSITION', 'NORMAL', 'JOINTS_0', 'WEIGHTS_0'].map(k => d.dados(A[k]));
	const pontos = [];
	const normais = [];
	for (let i = 0; i < p.length / 3; i++) {
		let a = [0, 0, 0];
		let b = [0, 0, 0];
		for (let k = i * 4; k < i * 4 + 4; k++) {
			const o = ossos[j[k]];
			const { P, giro, estica } = leva[o];
			a = som(a, esc(som(P, esc(rot(giro, sub(p.slice(i * 3, i * 3 + 3), antes[o].P)), estica)), w[k]));
			b = som(b, esc(rot(giro, n.slice(i * 3, i * 3 + 3)), w[k]));
		}
		pontos.push(a);
		normais.push(b);
	}
	const repouso = ossos.flatMap(o => {
		const q = inv(d.no[o].Q);
		return matriz(q, esc(rot(q, d.no[o].P), -1));
	});
	return { nos, pontos, normais, repouso };
}

// Cada osso da perna só manda perto da sua junta. Sem isto, o corpo herda defeitos do outro: com uma calça larga, o joelho ainda seguia o quadril.
// Em partes da altura: onde o quadril começa a soltar a coxa e onde já soltou, e metade do tamanho da dobra do joelho e do tornozelo
const QUADRIL = [-.02, .13];
const DOBRAS = [.09, .04];
function arrumarPernas(s, id, juntas) {
	const unir = v => v.map(x => x / Math.hypot(...v));
	for (const l of ['.L', '.R']) {
		const [coxa, canela, pe, dedos] = ['Thigh', 'Shin', 'Foot', 'Toe'].map(o => id(o + l));
		const daPerna = s.w[coxa] + s.w[canela] + s.w[pe] + s.w[dedos];
		// quem é mais do quadril do que da perna fica como estava, e a passagem de um para o outro é suave
		const quanto = entre(.3, .7, daPerna);
		if (!quanto)
			continue;
		const [a, b, c] = ['Thigh', 'Shin', 'Foot'].map(o => juntas[o + l]);
		const daCoxa = unir(sub(b, a));
		const daCanela = unir(sub(c, b));
		const passou = (junta, rumo) => sub(s.p, junta).reduce((r, v, k) => r + v * rumo[k], 0);
		const solto = Math.max(daPerna, entre(...QUADRIL, passou(a, daCoxa)));
		const joelho = entre(-DOBRAS[0], DOBRAS[0], passou(b, unir(som(daCoxa, daCanela))));
		const tornozelo = joelho * entre(-DOBRAS[1], DOBRAS[1], passou(c, daCanela));
		const dosDedos = s.w[dedos] / (s.w[pe] + s.w[dedos] || 1);
		const certo = s.w.map(v => daPerna < 1 ? v * (1 - solto) / (1 - daPerna) : 0);
		certo[coxa] = solto * (1 - joelho);
		certo[canela] = solto * (joelho - tornozelo);
		certo[pe] = solto * tornozelo * (1 - dosDedos);
		certo[dedos] = solto * tornozelo * dosDedos;
		s.w = s.w.map((v, k) => v + (certo[k] - v) * quanto);
	}
}

// O lado do peito não pode seguir o braço, senão o ombro afunda quando o braço sobe.
// De quanto antes da junta do ombro o braço começa a mandar, até onde já manda como quiser, em partes da altura
const OMBRO = [-.08, .05];
function soltarPeito(s, id, juntas) {
	for (const l of ['.L', '.R']) {
		const braco = id('UpperArm' + l);
		const fora = Math.abs(s.p[0]) - Math.abs(juntas['UpperArm' + l][0]);
		const pode = Math.min(s.w[braco], entre(...OMBRO, fora));
		s.w[id('Chest')] += s.w[braco] - pode;
		s.w[braco] = pode;
	}
}

// A pele logo abaixo do ombro, por fora, é do braço. O doador pode dar a ela metade do peso ao tronco, e então ela fica para trás quando o braço sobe: o ombro afunda.
// ombro: da tabela preparados.json. comeca e acaba: quanto depois da junta, ao longo do braço e em partes da altura, ela passa do tronco ao braço.
// grossura: a partir de quantas vezes a grossura do braço a pele já é do tronco.
// O lado do peito embaixo do braço fica perto, mas de frente para o osso do braço; a pele do braço o abraça, com o osso atrás dela.
const ABRACA = [.2, -.3];
const TRONCO = ['Chest', 'Spine', 'Neck', 'Clavicle'];
function grossuraDoBraco(S, juntas, l) {
	const [a, b] = ['UpperArm', 'Forearm'].map(o => juntas[o + l]);
	const r = S.map(s => naLinha(s.p, a, b)).filter(([t, d]) => t > .3 && t < .7).map(([, d]) => d).sort((x, y) => x - y);
	return r[Math.floor(r.length * .25)];
}
// quanto do caminho de a até b o ponto já andou, e a distância dele até a linha
function naLinha(p, a, b) {
	const v = sub(b, a);
	const tam = Math.hypot(...v);
	const t = sub(p, a).reduce((r, x, k) => r + x * v[k], 0) / tam / tam;
	const perto = som(a, esc(v, t));
	return [t, Math.hypot(...sub(p, perto)), t * tam, perto];
}
function firmarOmbro(s, id, juntas, ombro, grossura) {
	for (const l of ['.L', '.R']) {
		const [, d, depois, perto] = naLinha(s.p, juntas['UpperArm' + l], juntas['Forearm' + l]);
		const ate = sub(perto, s.p);
		const frente = ate.reduce((r, x, k) => r + x * s.nor[k], 0) / (Math.hypot(...ate) * Math.hypot(...s.nor) || 1);
		const quanto = entre(ombro.comeca, ombro.acaba, depois) * (1 - entre(grossura[l] * ombro.grossura[0], grossura[l] * ombro.grossura[1], d)) * entre(...ABRACA, frente);
		if (!quanto)
			continue;
		const ossos = TRONCO.map(o => id(o) >= 0 ? id(o) : id(o + l)).filter(k => k >= 0);
		const doTronco = ossos.reduce((r, k) => r + s.w[k], 0);
		for (const k of ossos)
			s.w[k] *= 1 - quanto;
		s.w[id('UpperArm' + l)] += doTronco * quanto;
	}
}

// Quanto a pele obedece ao braço, medido andando pela pele, e não em linha reta: as costas ficam perto do braço, mas longe pelo caminho da axila.
// axila: da tabela preparados.json, em partes da altura. desde: quanto depois da junta, por fora, a pele já é toda do braço. largura: em quanto caminho ela passa a ser toda do tronco, na axila e em cima do ombro. Larga na axila, vira uma aba; estreita em cima, um degrau.
const ALTURA_DO_OMBRO = [-.05, .01]; // de onde a onde, a partir da junta, a pele deixa de ser axila e passa a ser o alto do ombro
const PERTO_DO_OMBRO = .1; // até onde, em volta da junta, o alto do ombro é alisado a mais: "alisa_em_cima" diz quantas vezes
const DO_BRACO = ['UpperArm', 'Forearm', 'Hand', 'Fingers', 'Thumb'];
function separarBraco(S, id, juntas, { desde, largura: [embaixo, emCima] }) {
	for (const l of ['.L', '.R']) {
		const [ombro, cotovelo, mao] = ['UpperArm', 'Forearm', 'Hand'].map(o => juntas[o + l]);
		const lado = Math.sign(ombro[0]);
		const longe = (a, b) => Math.hypot(...sub(a, b));
		const daMao = S.reduce((m, s, i) => longe(s.p, mao) < longe(S[m].p, mao) ? i : m, 0);
		// abaixo da axila, o braço é uma ilha: desce da junta até a mão não alcançar mais o meio do corpo
		const ilha = teto => {
			const vistos = new Set([daMao]);
			for (const i of vistos)
				for (const v of S[i].viz)
					if (S[v].p[1] < teto)
						vistos.add(v);
			return vistos;
		};
		let teto = ombro[1];
		let braco = ilha(teto);
		while ([...braco].some(i => S[i].p[0] * lado < 0)) {
			teto -= .004;
			if (teto < cotovelo[1])
				throw Error('o braço não se separa do tronco acima do cotovelo');
			braco = ilha(teto);
		}
		const caminho = S.map((_, i) => braco.has(i) ? 0 : Infinity);
		S.forEach((s, i) => {
			const [, , depois, perto] = naLinha(s.p, ombro, cotovelo);
			if (depois > desde && s.p[1] >= teto && (s.p[0] - perto[0]) * lado > 0)
				caminho[i] = 0;
		});
		const fila = S.map((_, i) => i).filter(i => !caminho[i]);
		for (const i of fila)
			for (const v of S[i].viz) {
				const c = caminho[i] + longe(S[i].p, S[v].p);
				if (c < caminho[v] - 1e-6 && c < emCima) {
					caminho[v] = c;
					fila.push(v);
				}
			}
		const ossos = DO_BRACO.map(o => id(o + l));
		S.forEach((s, i) => {
			const largura = embaixo + (emCima - embaixo) * entre(...ALTURA_DO_OMBRO, s.p[1] - ombro[1]);
			const quanto = 1 - entre(0, largura, Math.min(caminho[i], largura));
			const tinha = ossos.reduce((t, k) => t + s.w[k], 0);
			const resto = s.w.reduce((t, v) => t + v, 0) - tinha;
			s.w = s.w.map((v, k) => ossos.includes(k) ? (tinha > 1e-6 ? v / tinha * quanto : 0) : resto > 1e-6 ? v / resto * (1 - quanto) : 0);
			if (tinha <= 1e-6)
				s.w[ossos[0]] += quanto;
			if (resto <= 1e-6)
				s.w[id('Chest')] += 1 - quanto;
		});
		console.log(`  axila${l} em ${teto.toFixed(3)}`);
	}
}

// O cotovelo e o punho dobram só perto da junta. Uma dobra comprida parece uma mangueira
const DOBRAS_DO_BRACO = [.045, .025];
function arrumarBracos(s, id, juntas) {
	const unir = v => v.map(x => x / Math.hypot(...v));
	for (const l of ['.L', '.R']) {
		const [braco, ante, mao, ...dedos] = ['UpperArm', 'Forearm', 'Hand', 'Fingers', 'Thumb'].map(o => id(o + l));
		const daMao = [mao, ...dedos].reduce((r, k) => r + s.w[k], 0);
		const doBraco = s.w[braco] + s.w[ante] + daMao;
		const quanto = entre(.5, .9, doBraco);
		if (!quanto)
			continue;
		const [a, b, c] = ['UpperArm', 'Forearm', 'Hand'].map(o => juntas[o + l]);
		const passou = (junta, rumo) => sub(s.p, junta).reduce((r, v, k) => r + v * rumo[k], 0);
		const doAnte = unir(sub(c, b));
		const cotovelo = entre(-DOBRAS_DO_BRACO[0], DOBRAS_DO_BRACO[0], passou(b, unir(som(unir(sub(b, a)), doAnte))));
		const punho = cotovelo * entre(-DOBRAS_DO_BRACO[1], DOBRAS_DO_BRACO[1], passou(c, doAnte));
		const certo = s.w.slice();
		certo[braco] = doBraco * (1 - cotovelo);
		certo[ante] = doBraco * (cotovelo - punho);
		for (const k of [mao, ...dedos])
			certo[k] = doBraco * punho * (daMao ? s.w[k] / daMao : k == mao ? 1 : 0);
		s.w = s.w.map((v, k) => v + (certo[k] - v) * quanto);
	}
}

// saia: o tecido se reconhece por quanto o vermelho passa do verde. topo e barra são alturas, e largura é a do topo e quanto ela abre até o chão
export function darEsqueleto(arq, doador, { saia, juntas, ombro, axila }) {
	const vermelho = ([r, g]) => r > g * saia.vermelho_sobre_verde;
	const m = ler(arq);
	const d = ler(doador);
	const novo = juntas && mudarPose(d, juntas);
	const J = m.j;
	const A = J.meshes[0].primitives[0].attributes;
	const DA = d.j.meshes[0].primitives[0].attributes;
	const tres = v => [...Array(v.length / 3)].map((_, i) => v.slice(i * 3, i * 3 + 3));
	const P = tres(m.dados(A.POSITION));
	const Q = novo?.pontos ?? tres(d.dados(DA.POSITION));
	const Nm = tres(m.dados(A.NORMAL));
	const Nd = novo?.normais ?? tres(d.dados(DA.NORMAL));
	const Jo = d.dados(DA.JOINTS_0);
	const W = d.dados(DA.WEIGHTS_0);
	const I = m.dados(J.meshes[0].primitives[0].indices);
	const ossos = d.j.skins[0].joints.map(i => d.j.nodes[i].name);
	const id = o => ossos.indexOf(o);
	const n = ossos.length;
	const bruto = fs.readFileSync(arq);
	const bin = bruto.subarray(28 + bruto.readUInt32LE(12));
	const T = m.dados(A.TEXCOORD_0);
	const bv = J.bufferViews[J.images[0].bufferView];
	const { w, h, rgb } = saia ? abrir(bin.subarray(bv.byteOffset ?? 0, (bv.byteOffset ?? 0) + bv.byteLength)) : {};
	const cor = i => {
		const k = (Math.min(h - 1, Math.max(0, T[i * 2 + 1] * h | 0)) * w + Math.min(w - 1, Math.max(0, T[i * 2] * w | 0))) * 3;
		return [rgb[k], rgb[k + 1], rgb[k + 2]];
	};
	// pontos no mesmo lugar têm de se mexer juntos, senão a malha abre na emenda
	const lugar = new Map();
	const dono = P.map(p => {
		const k = p.map(v => v.toFixed(4)).join();
		if (!lugar.has(k))
			lugar.set(k, lugar.size);
		return lugar.get(k);
	});
	const S = [...Array(lugar.size)].map(() => ({ p: null, nor: [0, 0, 0], saia: 0, de: 0, viz: new Set() }));
	P.forEach((p, i) => {
		const s = S[dono[i]];
		s.p = p;
		s.nor = s.nor.map((v, k) => v + Nm[i][k]);
		s.de++;
		if (saia && p[1] < saia.topo && p[1] > saia.barra && Math.abs(p[0]) < saia.largura[0] + saia.largura[1] * (saia.topo - p[1]) && vermelho(cor(i)))
			s.saia++;
	});
	for (let i = 0; i < I.length; i += 3)
		for (const [a, b] of [[0, 1], [1, 2], [2, 0]]) {
			S[dono[I[i + a]]].viz.add(dono[I[i + b]]);
			S[dono[I[i + b]]].viz.add(dono[I[i + a]]);
		}
	const coxa = s => [id('Thigh.' + s), id('Shin.' + s)];
	for (const s of S) {
		s.w = new Float64Array(n);
		s.saia = s.saia / s.de > .4;
		if (s.saia) {
			const [x, y] = s.p;
			const desce = entre(saia.topo, saia.barra + .05, y);
			const esq = entre(-.1, .1, x);
			const canela = .45 * entre(.3, saia.barra, y);
			s.w[id('Hips')] = 1 - .82 * desce;
			for (const [l, q] of [['L', esq], ['R', 1 - esq]]) {
				const [c, f] = coxa(l);
				s.w[c] += .82 * desce * q * (1 - canela);
				s.w[f] += .82 * desce * q * canela;
			}
			continue;
		}
		// o ponto mais próximo só vale se olha para o mesmo lado: a mão não gruda no quadril
		const t = Math.hypot(...s.nor) || 1;
		const perto = [];
		for (let j = 0; j < Q.length; j++) {
			const q = Q[j];
			const e = (s.p[0] - q[0]) ** 2 + (s.p[1] - q[1]) ** 2 + (s.p[2] - q[2]) ** 2;
			const c = (s.nor[0] * Nd[j][0] + s.nor[1] * Nd[j][1] + s.nor[2] * Nd[j][2]) / t;
			const v = e * (c > 0 ? 1 : 4);
			if (perto.length < VIZINHOS || v < perto.at(-1)[0]) {
				perto.push([v, j]);
				perto.sort((a, b) => a[0] - b[0]);
				perto.length = Math.min(perto.length, VIZINHOS);
			}
		}
		for (const [v, j] of perto)
			for (let k = 0; k < 4; k++)
				s.w[Jo[j * 4 + k]] += W[j * 4 + k] / (v + 1e-6);
	}
	// o que está longe do braço não segue o braço, como uma bolsa no cinto
	const braco = /UpperArm|Forearm|Hand|Finger|Thumb/;
	const longe = (p, l) => {
		const a = d.no['Forearm.' + l].P;
		const b = d.no['Fingers.' + l].P;
		const v = b.map((x, k) => x - a[k]);
		const t = Math.min(1.3, Math.max(0, p.reduce((r, x, k) => r + (x - a[k]) * v[k], 0) / v.reduce((r, x) => r + x * x, 0)));
		return Math.hypot(...p.map((x, k) => x - a[k] - v[k] * t)) > GROSSURA;
	};
	for (const s of S)
		if (s.p[1] < .62)
			for (const l of ['L', 'R'])
				if (longe(s.p, l))
					ossos.forEach((o, k) => {
						if (braco.test(o) && o.endsWith('.' + l)) {
							s.w[id('Hips')] += s.w[k] + 1e-9;
							s.w[k] = 0;
						}
					});
	for (const s of S) {
		const t = s.w.reduce((a, b) => a + b, 0);
		s.w = s.w.map(v => v / t);
	}
	const alisar = (quanto = () => .5) => {
		const novo = S.map(s => {
			const m = new Float64Array(n);
			for (const v of s.viz)
				for (let k = 0; k < n; k++)
					m[k] += S[v].w[k] / s.viz.size;
			const q = quanto(s);
			return s.w.map((v, k) => v * (1 - q) + m[k] * q);
		});
		S.forEach((s, i) => s.w = novo[i]);
	};
	for (let r = 0; r < ALISAR; r++)
		alisar();
	if (juntas) {
		const grossura = ombro && { '.L': grossuraDoBraco(S, juntas, '.L'), '.R': grossuraDoBraco(S, juntas, '.R') };
		for (const s of S) {
			arrumarPernas(s, id, juntas);
			soltarPeito(s, id, juntas);
			if (ombro)
				firmarOmbro(s, id, juntas, ombro, grossura);
			arrumarBracos(s, id, juntas);
		}
		for (let r = 0; r < ALISAR_DOBRAS; r++)
			alisar();
		if (axila) {
			separarBraco(S, id, juntas, axila);
			alisar();
			// só o alto do ombro, perto da junta: a axila e o braço ficam como estão
			const alto = s => Math.max(...['.L', '.R'].map(l => {
				const v = sub(s.p, juntas['UpperArm' + l]);
				return .5 * entre(...ALTURA_DO_OMBRO, v[1]) * (1 - entre(PERTO_DO_OMBRO / 2, PERTO_DO_OMBRO, Math.hypot(...v)));
			}));
			for (let r = 0; r < (axila.alisa_em_cima ?? 0); r++)
				alisar(alto);
		}
	}
	const JJ = [];
	const WW = [];
	for (const i of dono) {
		const o = [...S[i].w].map((v, k) => [v, k]).sort((a, b) => b[0] - a[0]).slice(0, 4);
		const t = o.reduce((a, b) => a + b[0], 0);
		for (const [v, k] of o) {
			JJ.push(v > 0 ? k : 0);
			WW.push(v / t);
		}
	}
	// ---------- escrita: a malha é a mesma, e os ossos são os do outro modelo
	const B = [];
	let fim = 0;
	const por = b => {
		J.bufferViews.push({ buffer: 0, byteOffset: fim, byteLength: b.length });
		const c = Buffer.concat([b, Buffer.alloc((4 - b.length % 4) % 4)]);
		B.push(c);
		fim += c.length;
		return J.bufferViews.length - 1;
	};
	const antigas = J.bufferViews;
	J.bufferViews = [];
	for (const v of antigas) {
		por(bin.subarray(v.byteOffset ?? 0, (v.byteOffset ?? 0) + v.byteLength));
		Object.assign(J.bufferViews.at(-1), v.byteStride ? { byteStride: v.byteStride } : {}, v.target ? { target: v.target } : {});
	}
	const acc = (b, type, ct, count) => J.accessors.push({ bufferView: por(b), componentType: ct, count, type }) - 1;
	A.JOINTS_0 = acc(Buffer.from(Uint8Array.from(JJ)), 'VEC4', 5121, P.length);
	A.WEIGHTS_0 = acc(Buffer.from(Float32Array.from(WW).buffer), 'VEC4', 5126, P.length);
	const ib = acc(Buffer.from(Float32Array.from(novo?.repouso ?? d.dados(d.j.skins[0].inverseBindMatrices)).buffer), 'MAT4', 5126, n);
	const nos = d.j.nodes.map(x => {
		const y = { ...x };
		delete y.mesh;
		delete y.skin;
		if (novo?.nos[x.name])
			Object.assign(y, novo.nos[x.name]);
		return y;
	});
	const corpo = d.j.nodes.findIndex(x => x.mesh !== undefined);
	nos[corpo].mesh = 0;
	nos[corpo].skin = 0;
	J.nodes = nos;
	J.scenes = d.j.scenes;
	J.scene = 0;
	J.skins = [{ ...d.j.skins[0], inverseBindMatrices: ib }];
	const saida = path.join(os.tmpdir(), 'vila_com_esqueleto.glb');
	gravar(saida, J, B);
	return saida;
}

