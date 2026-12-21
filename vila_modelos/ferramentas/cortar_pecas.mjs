// Corta um modelo em cabeça e corpo que servem em todos os outros. É usado pelo fazer_pecas.mjs, que explica por que tudo encaixa.
import { tabela } from './tabelas.mjs';
import { arco, mul, PONTA, SEGUE, sub, unir } from './animacoes_prontas.mjs';
import { abrirModelo, parecida } from './abrir_pessoa.mjs';

const ENCAIXE = tabela('encaixe');
const ALTURA = ENCAIXE.altura_da_pessoa;
const ANEL = [ENCAIXE.pescoco_meia_largura, ENCAIXE.pescoco_meia_fundura];
const NUS = tabela('preparados');
const VOLTA = ENCAIXE.distancia_ate_voltar_ao_normal;
const PESCOCO = ENCAIXE.osso_do_pescoco_abaixo_do_corte;
const raioDoEncaixe = (x, z) => 1 / Math.hypot(x / ANEL[0], z / ANEL[1]) * Math.hypot(x, z);
// Nenhum pescoço é uma elipse certinha. Aqui se corta a malha na altura do encaixe, e se devolve a que distância do meio está a pele em cada direção.
// Com isso, cada lado do corte é levado à mesma elipse, e os dois se encontram sem degrau
function contorno({ corte: c, tri, P }) {
	const riscos = [];
	for (const t of tri) {
		const v = t.v.map(i => P[i]);
		if (t.fio || v.some(p => Math.hypot(p[0] - c.x, p[2] - c.z) > Math.max(c.l, c.f) * 1.1))
			continue;
		const r = [[0, 1], [1, 2], [2, 0]].filter(([a, b]) => (v[a][1] < c.y) != (v[b][1] < c.y)).map(([a, b]) => {
			const s = (c.y - v[a][1]) / (v[b][1] - v[a][1]);
			return [v[a][0] + (v[b][0] - v[a][0]) * s - c.x, v[a][2] + (v[b][2] - v[a][2]) * s - c.z];
		});
		if (r.length == 2)
			riscos.push(r);
	}
	return (x, z) => {
		const n = Math.hypot(x, z);
		let maior = 0;
		for (const [a, b] of riscos) {
			// de que lado da direção está cada ponta
			const [d, e] = [a, b].map(p => (p[0] * z - p[1] * x) / n);
			if (d * e > 1e-9 || d == e) // a folga é para quando a direção passa bem em uma ponta
				continue;
			const s = Math.min(1, Math.max(0, d / (d - e)));
			maior = Math.max(maior, ((a[0] + (b[0] - a[0]) * s) * x + (a[1] + (b[1] - a[1]) * s) * z) / n);
		}
		return maior || raioDoEncaixe(x, z) * Math.hypot(c.l, c.f) / (2 * Math.hypot(...ANEL)); // sem pele naquela direção
	};
}
// o corpo entra por dentro da cabeça, quase encostado. Mais folga que isto aparece como uma linha
const FOLGA = { cabeca: 1.008, corpo: .992 };
const SOBRA = ENCAIXE.corpo_entra_na_cabeca / ALTURA;

const meio = (a, b, s) => ({ cor: a.cor, p: a.p.map((v, k) => v + (b.p[k] - v) * s), n: a.n.map((v, k) => v + (b.n[k] - v) * s), t: a.t.map((v, k) => v + (b.t[k] - v) * s), i: s < .5 ? a.i : b.i });

// corta um triângulo em linha reta. d é a distância de cada ponto até a linha, e o lado negativo sai. Devolve os triângulos que sobram
export function aparar(v, d) {
	if (d.every(x => x >= 0))
		return [v];
	if (d.every(x => x <= 0))
		return [];
	const r = [];
	for (let k = 0; k < 3; k++) {
		const a = v[k];
		const b = v[(k + 1) % 3];
		const x = d[k];
		const z = d[(k + 1) % 3];
		if (x >= 0)
			r.push(a);
		if (x * z < 0)
			r.push(meio(a, b, x / (x - z)));
	}
	return r.slice(1, -1).map((q, k) => [r[0], q, r[k + 2]]);
}

// separa o que fica acima ou abaixo do corte. O pescoço é cortado no meio dos triângulos, e o resto vai inteiro
function parte(M, queroCabeca) {
	const c = M.corte;
	const y = queroCabeca ? c.y : c.y + SOBRA;
	const fora = [];
	const lado = queroCabeca ? 1 : -1;
	// um corpo sem roupa não tem gola nem cabelo comprido para poupar: tudo é cortado em linha reta, e nenhum triângulo grande some da nuca
	const reto = M.linha.so_cabeca || !queroCabeca && NUS[M.nome]?.juntas;
	const pontos = i => ({ p: M.P[i], n: M.N[i], t: M.T[i], i });
	for (const t of M.tri) {
		const v = t.v.map(pontos).map(q => ({ ...q, cor: t.cor }));
		// em volta do pescoço, o triângulo é cortado em linha reta
		const perto = reto || v.every(q => Math.hypot(q.p[0] - c.x, q.p[2] - c.z) < Math.max(c.l, c.f) * 1.1) && Math.abs(t.y - c.y) < .06;
		if (t.fio && (queroCabeca || !reto)) {
			if (queroCabeca)
				fora.push(v);
			continue;
		}
		if (!perto) {
			if ((t.cab > .5 || t.y > c.y + .05) == queroCabeca)
				fora.push(v);
			continue;
		}
		// o que o corpo leva acima do corte é só o tubo do pescoço. Sem isto, a ponta do queixo dele aparecia debaixo do queixo de outra cabeça
		const foraDoTubo = !queroCabeca && v.some(q => q.p[1] > c.y && Math.hypot(q.p[0] - c.x, q.p[2] - c.z) > Math.max(c.l, c.f) * .65);
		const d = v.map(q => (q.p[1] - (foraDoTubo ? c.y : y)) * lado);
		fora.push(...aparar(v, d));
	}
	return fora;
}

// ---------- ossos: cada um passa a apontar, em relação à carne, para o mesmo lado que o do modelo padrão
export const PAI = { Hips: 'Root', Spine: 'Hips', Chest: 'Spine', Neck: 'Chest', Head: 'Neck' };
for (const l of ['.L', '.R'])
	Object.assign(PAI, { ['Clavicle' + l]: 'Chest', ['UpperArm' + l]: 'Clavicle' + l, ['Forearm' + l]: 'UpperArm' + l, ['Hand' + l]: 'Forearm' + l, ['Fingers' + l]: 'Hand' + l, ['Thumb' + l]: 'Hand' + l, ['Thigh' + l]: 'Hips', ['Shin' + l]: 'Thigh' + l, ['Foot' + l]: 'Shin' + l, ['Toe' + l]: 'Foot' + l });
export const OSSOS = ['Root', ...Object.keys(PAI)];
export const padrao = abrirModelo(ENCAIXE.referencia);
const altura = M => {
	if (M.linha.so_cabeca)
		return 1;
	const y = M.tri.flatMap(t => t.v.map(i => M.P[i][1])).concat(M.chapeu?.cabelo.P.map(p => p[1]) ?? []);
	return Math.max(...y) - Math.min(...y);
};

const pe = M => M.linha.so_cabeca ? 0 : Math.min(...M.P.map(p => p[1]));

// põe o modelo na altura do tipo de corpo, com os ossos na direção padrão. G é onde fica cada osso
export function ajustar(M) {
	const no = M.m.no;
	const chao = pe(M);
	const s = M.tipo.altura_do_pescoco / (M.corte.y - chao);
	const metros = p => [p[0] * s, (p[1] - chao) * s, p[2] * s];
	const meio = metros([M.corte.x, M.corte.y, M.corte.z]);
	const G = { Root: { P: [0, 0, 0], Q: padrao.m.no.Root.Q } };
	for (const o of OSSOS) {
		if (o == 'Root')
			continue;
		const [n, l] = o.split('.');
		const base = SEGUE[n] ?? n;
		const p = PONTA[base];
		const lado = l ? '.' + l : '';
		let Q = padrao.m.no[o].Q;
		if (p) {
			const d = (m, a, b) => sub(m.no[b + lado].P, m.no[a + lado].P);
			Q = mul(arco(d(padrao.m, base, p), d(M.m, base, p)), Q);
		}
		G[o] = { P: o == 'Head' ? meio : o == 'Hips' ? [0, M.tipo.altura_do_quadril, metros(no[o].P)[2]] : o == 'Neck' ? [meio[0], meio[1] - PESCOCO, meio[2] - .005] : metros(no[o].P), Q };
	}
	// a cabeça cresce a partir do corte
	const sc = ALTURA / altura(M) * (M.linha.tamanho_da_cabeca ?? 1);
	const cabeca = p => [p[0] - M.corte.x, p[1] - M.corte.y, p[2] - M.corte.z].map((v, k) => meio[k] + v * sc);
	return { G, s, sc, metros, cabeca, meio };
}

// O modelo é oco onde o cabelo encostava na roupa. Cada buraco é fechado com a cor da sua beirada
function tapar(M, tri) {
	const k = q => q.p.map(v => v.toFixed(4)).join();
	const lados = new Map();
	for (const t of tri)
		for (let i = 0; i < 3; i++) {
			const a = k(t[i]);
			const b = k(t[(i + 1) % 3]);
			lados.set(a + '|' + b, [t[i], t[(i + 1) % 3]]);
		}
	const segue = new Map();
	for (const [c, [a, b]] of lados) {
		const [x, y] = c.split('|');
		if (x != y && !lados.has(y + '|' + x))
			(segue.get(x) ?? segue.set(x, []).get(x)).push([a, b, y]);
	}
	const novos = [];
	for (const [ini] of segue) {
		const volta = [];
		let x = ini;
		while (segue.get(x)?.length) {
			const [a, b, y] = segue.get(x).pop();
			volta.push([a, b]);
			x = y;
			if (x == ini)
				break;
		}
		if (x != ini || volta.length < 3 || volta.length > 90)
			continue;
		const c = [0, 1, 2].map(j => volta.reduce((s, [a]) => s + a.p[j], 0) / volta.length);
		if (Math.hypot(c[0] - M.corte.x, c[2] - M.corte.z) < .03 && Math.abs(c[1] - M.corte.y) < .04)
			continue; // este é o corte do pescoço
		const certos = volta.map(([a]) => a).filter(a => !M.fios.some(([cor, , luz]) => parecida(M.cor(...a.t), cor, .055, luz)));
		const cor = certos.length ? certos : volta.map(([a]) => a);
		for (const [a, b] of volta) {
			const perto = cor.reduce((r, q) => Math.hypot(...q.p.map((v, j) => v - a.p[j])) < Math.hypot(...r.p.map((v, j) => v - a.p[j])) ? q : r);
			novos.push([b, a, { ...a, p: c }].map(q => ({ ...q, t: perto.t })));
		}
	}
	return tri.concat(novos);
}

// Onde o ponto está em relação ao olho do seu lado: 0 é o meio, e 1 a beirada. O jogo fecha a pálpebra ali. Atrás da cabeça não há olho
function noOlho(M, q) {
	const o = M.linha.olhos;
	if (!o)
		return undefined;
	return q.n[2] > 0 ? [(Math.abs(q.p[0]) - o.lugar[0]) / o.tamanho[0], (q.p[1] - o.lugar[1]) / o.tamanho[1]] : [9, 9];
}

// A cava de uma blusa sem manga fica no tronco: se ela segue o braço, a blusa estica quando ele sobe. A pele encostada nela acompanha, cada vez menos
const PERTO_DA_CAVA = .035;
function daCava(M) {
	const cavas = M.linha.tecidos.map(t => t.sem_manga ?? 0);
	const pano = M.tri.flatMap(t => cavas[t.cor - 1] ? t.v.filter(i => M.Jo[i].some((o, k) => M.W[i][k] && M.ossos[o].startsWith('UpperArm'))).map(i => [M.P[i], cavas[t.cor - 1]]) : []);
	return i => pano.reduce((r, [p, quanto]) => Math.max(r, quanto * (1 - Math.hypot(...sub(p, M.P[i])) / PERTO_DA_CAVA)), 0);
}

// ---------- uma peça: leva o pescoço à medida padrão e refaz os pesos em volta do corte
export function peca(M, A, cabeca) {
	const c = M.corte;
	const s = cabeca ? A.sc : A.s;
	const raio = contorno(M);
	const id = o => OSSOS.indexOf(o);
	const tri = parte(M, cabeca);
	const cavaEm = daCava(M);
	return (cabeca ? tri : tapar(M, tri)).flat().map(q => {
		const p = (cabeca ? A.cabeca : A.metros)(q.p);
		const dy = (p[1] - A.meio[1]) * (cabeca ? 1 : -1);
		const dentro = Math.hypot(p[0] - A.meio[0], p[2] - A.meio[2]) < Math.max(c.l, c.f) * s * 1.15;
		const a = dentro ? 1 - Math.min(1, Math.max(0, dy / VOLTA)) : 0;
		const [dx, dz] = [p[0] - A.meio[0], p[2] - A.meio[2]];
		if (a && Math.hypot(dx, dz) > 1e-5) {
			const fator = raioDoEncaixe(dx, dz) / (raio(dx, dz) * s) * (cabeca ? FOLGA.cabeca : FOLGA.corpo);
			p[0] += dx * (fator - 1) * a;
			p[2] += dz * (fator - 1) * a;
		}
		// no corte, a luz bate nos dois do mesmo jeito: a superfície olha reto para fora do pescoço
		const fora = [p[0] - A.meio[0], 0, p[2] - A.meio[2]];
		const n = a && Math.hypot(...fora) > 1e-4 ? unir(q.n.map((v, k) => v * (1 - a) + unir(fora)[k] * a)) : q.n;
		if (cabeca) {
			const solto = Math.min(1, Math.max(0, (A.meio[1] - .04 - p[1]) / .14));
			// o pescoço só manda no tubo do pescoço. O queixo e a nuca ficam mais para fora e seguem a cabeça inteiros, senão atrasam quando ela vira
			const doTubo = Math.hypot((p[0] - A.meio[0]) / ANEL[0], (p[2] - A.meio[2]) / ANEL[1]);
			const t = Math.min(1, Math.max(0, dy / .05, (doTubo - 1.1) / .4));
			return { p, n, t: q.t, cor: q.cor, olho: noOlho(M, q), j: [id('Head'), id('Neck'), id('Chest'), 0], w: solto ? [1 - solto * .7, 0, solto * .7, 0] : [t, 1 - t, 0, 0] };
		}
		const cava = cavaEm(q.i);
		const w = M.W[q.i].flatMap((v, k) => {
			const o = M.ossos[M.Jo[q.i][k]];
			return cava && o.startsWith('UpperArm') ? [[o, v * (1 - cava)], ['Chest', v * cava]] : [[o, v]];
		});
		const j = new Map();
		for (const [o, v] of w)
			if (v)
				j.set(o, (j.get(o) ?? 0) + v * (1 - a));
		if (a)
			j.set('Neck', (j.get('Neck') ?? 0) + a);
		const l = [...j].sort((x, y) => y[1] - x[1]).slice(0, 4);
		const soma4 = l.reduce((r, x) => r + x[1], 0);
		while (l.length < 4)
			l.push(['Root', 0]);
		return { p, n, t: q.t, cor: q.cor, j: l.map(x => id(x[0])), w: l.map(x => x[1] / soma4) };
	});
}

// uma roupa vai inteira, e cada ponto fica com os ossos que tinha
export const daRoupa = (M, A, pontos) => pontos.map(q => ({ p: A.metros(q.p), n: q.n, t: q.t, cor: q.cor, j: M.Jo[q.i].map(o => OSSOS.indexOf(M.ossos[o])), w: M.W[q.i] }));

// pontos iguais não se repetem
export function indexar(v) {
	const u = new Map();
	const r = [];
	const I = [];
	for (const q of v) {
		const k = [...q.p, ...q.n, ...q.t, ...(q.olho ?? []), ...q.j, ...q.w, q.cor ?? 9].map(x => x.toFixed(4)).join();
		let i = u.get(k);
		if (i === undefined) {
			u.set(k, i = r.length);
			r.push(q);
		}
		I.push(i);
	}
	return { r, I };
}
