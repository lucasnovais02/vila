// Corta um modelo em cabeça e corpo que servem em todos os outros. É usado pelo fazer_pecas.mjs, que explica por que tudo encaixa.
import { tabela } from './tabelas.mjs';
import { mul, sub } from './animacoes_prontas.mjs';
import { abrirModelo, parecida } from './abrir_pessoa.mjs';

const ENCAIXE = tabela('encaixe');
const ALTURA = ENCAIXE.altura_da_pessoa;
const ANEL = [ENCAIXE.pescoco_meia_largura, ENCAIXE.pescoco_meia_fundura];
const VOLTA = ENCAIXE.distancia_ate_voltar_ao_normal;
const PESCOCO = ENCAIXE.osso_do_pescoco_abaixo_do_corte;
const SOBRA = ENCAIXE.corpo_entra_na_cabeca / ALTURA;

// separa o que fica acima ou abaixo do corte. O pescoço é cortado no meio dos triângulos, e o resto vai inteiro
function parte(M, queroCabeca) {
	const c = M.corte;
	const y = queroCabeca ? c.y : c.y + SOBRA;
	const fora = [];
	const lado = queroCabeca ? 1 : -1;
	const pontos = i => ({ p: M.P[i], n: M.N[i], t: M.T[i], i });
	const meio = (a, b, s) => ({ cor: a.cor, p: a.p.map((v, k) => v + (b.p[k] - v) * s), n: a.n.map((v, k) => v + (b.n[k] - v) * s), t: a.t.map((v, k) => v + (b.t[k] - v) * s), i: s < .5 ? a.i : b.i });
	for (const t of M.tri) {
		const v = t.v.map(pontos).map(q => ({ ...q, cor: t.cor }));
		const perto = v.every(q => Math.hypot(q.p[0] - c.x, q.p[2] - c.z) < Math.max(c.l, c.f) * 1.1) && Math.abs(t.y - c.y) < .06;
		if (t.fio) {
			if (queroCabeca)
				fora.push(v);
			continue;
		}
		if (!perto) {
			if ((t.cab > .5 || t.y > c.y + .05) == queroCabeca)
				fora.push(v);
			continue;
		}
		const d = v.map(q => (q.p[1] - y) * lado);
		if (d.every(x => x >= 0)) {
			fora.push(v);
			continue;
		}
		if (d.every(x => x <= 0))
			continue;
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
		for (let k = 1; k < r.length - 1; k++)
			fora.push([r[0], r[k], r[k + 1]]);
	}
	return fora;
}

// ---------- ossos: cada um passa a apontar, em relação à carne, para o mesmo lado que o do modelo padrão
const unir = v => {
	const n = Math.hypot(...v);
	return v.map(x => x / n);
};

const arco = (a, b) => {
	a = unir(a);
	b = unir(b);
	return unir([a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0], 1 + a[0] * b[0] + a[1] * b[1] + a[2] * b[2]]);
};

export const PONTA = { UpperArm: 'Forearm', Forearm: 'Hand', Hand: 'Fingers', Thigh: 'Shin', Shin: 'Foot', Foot: 'Toe' };
const SEGUE = { Fingers: 'Hand', Thumb: 'Hand', Toe: 'Foot' };
export const PAI = { Hips: 'Root', Spine: 'Hips', Chest: 'Spine', Neck: 'Chest', Head: 'Neck' };
for (const l of ['.L', '.R'])
	Object.assign(PAI, { ['Clavicle' + l]: 'Chest', ['UpperArm' + l]: 'Clavicle' + l, ['Forearm' + l]: 'UpperArm' + l, ['Hand' + l]: 'Forearm' + l, ['Fingers' + l]: 'Hand' + l, ['Thumb' + l]: 'Hand' + l, ['Thigh' + l]: 'Hips', ['Shin' + l]: 'Thigh' + l, ['Foot' + l]: 'Shin' + l, ['Toe' + l]: 'Foot' + l });
export const OSSOS = ['Root', ...Object.keys(PAI)];
export const padrao = abrirModelo(ENCAIXE.referencia);
const altura = M => {
	const y = M.tri.flatMap(t => t.v.map(i => M.P[i][1])).concat(M.chapeu?.cabelo.P.map(p => p[1]) ?? []);
	return Math.max(...y) - Math.min(...y);
};

const pe = M => Math.min(...M.P.map(p => p[1]));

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

// ---------- uma peça: leva o pescoço à medida padrão e refaz os pesos em volta do corte
export function peca(M, A, cabeca) {
	const c = M.corte;
	const s = cabeca ? A.sc : A.s;
	const fator = [ANEL[0] * 2 / (c.l * s), ANEL[1] * 2 / (c.f * s)];
	const id = o => OSSOS.indexOf(o);
	const tri = parte(M, cabeca);
	return (cabeca ? tri : tapar(M, tri)).flat().map(q => {
		const p = (cabeca ? A.cabeca : A.metros)(q.p);
		const dy = (p[1] - A.meio[1]) * (cabeca ? 1 : -1);
		const dentro = Math.hypot(p[0] - A.meio[0], p[2] - A.meio[2]) < Math.max(c.l, c.f) * s * 1.15;
		const a = dentro ? 1 - Math.min(1, Math.max(0, dy / VOLTA)) : 0;
		// o corpo entra por dentro da cabeça, então o dele é um pouco mais fino
		if (a)
			for (const [i, k] of [[0, 0], [2, 1]])
				p[i] = A.meio[i] + (p[i] - A.meio[i]) * (1 + (fator[k] * (cabeca ? 1.03 : .97) - 1) * a);
		if (cabeca) {
			const solto = Math.min(1, Math.max(0, (A.meio[1] - .04 - p[1]) / .14));
			const t = Math.min(1, Math.max(0, dy / .05));
			return { p, n: q.n, t: q.t, cor: q.cor, j: [id('Head'), id('Neck'), id('Chest'), 0], w: solto ? [1 - solto * .7, 0, solto * .7, 0] : [t, 1 - t, 0, 0] };
		}
		const w = M.W[q.i].map((v, k) => [M.ossos[M.Jo[q.i][k]], v]);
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
		return { p, n: q.n, t: q.t, cor: q.cor, j: l.map(x => id(x[0])), w: l.map(x => x[1] / soma4) };
	});
}

// pontos iguais não se repetem
export function indexar(v) {
	const u = new Map();
	const r = [];
	const I = [];
	for (const q of v) {
		const k = [...q.p, ...q.n, ...q.t, ...q.j, ...q.w, q.cor ?? 9].map(x => x.toFixed(4)).join();
		let i = u.get(k);
		if (i === undefined) {
			u.set(k, i = r.length);
			r.push(q);
		}
		I.push(i);
	}
	return { r, I };
}
