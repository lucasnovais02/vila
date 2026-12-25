// Gera construções, móveis e o que se leva na mão, em low poly, no estilo do npc04 e do npc05: peças tortas e chanfradas, cores sóbrias e sombra pintada.
// Uso, a partir da raiz do projeto: node vila_modelos/ferramentas/gerar_lowpoly.mjs
// Medidas em metros. A frente é +Z, e o chão é y=0.
import { gravar } from './glb.mjs';
const CORES = { madeira: '#7d5a3c', tabua: '#99704a', porta: '#6a4a33', galho: '#6b4f38', ferro: '#3f3833', aco: '#a9adb0', barro: '#a8623f', bebida: '#5b3420', pedra: '#857f78', reboco: '#a3957c', telha: '#8a4b38', vidro: '#2f3a40', metal: '#a08a5a', chama: '#f2b84b', caule: '#5f7a3f', petala: '#e6ddca', miolo: '#d39a2f' };
const rgb = h => [1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16) / 255);
const lin = c => c <= .04045 ? c / 12.92 : ((c + .055) / 1.055) ** 2.4;
const sorteio = s => () => {
	s = s * 1664525 + 1013904223 >>> 0;
	return s / 2 ** 32;
};

function Modelo(semente) {
	const P = [];
	const N = [];
	const C = [];
	const ao = sorteio(semente);
	const vai = (a, b) => a + (b - a) * ao();
	// um polígono plano, virado para longe do centro da peça
	const lado = (v, centro, cor, tom) => {
		const s = (a, b) => a.map((x, i) => x - b[i]);
		const x = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
		let n = x(s(v[1], v[0]), s(v[2], v[0]));
		const t = Math.hypot(...n);
		if (t < 1e-9)
			return;
		n = n.map(a => a / t);
		if (n.reduce((r, a, i) => r + a * (v[0][i] - centro[i]), 0) < 0) {
			v = [v[0], ...v.slice(1).reverse()];
			n = n.map(a => -a);
		}
		const f = tom * vai(.95, 1.05);
		for (let i = 1; i < v.length - 1; i++)
			for (const p of [v[0], v[i], v[i + 1]]) {
				P.push(p);
				N.push(n);
				const perto = .74 + .26 * Math.min(1, Math.max(0, p[1]) / 1.1);
				C.push(cor.map(c => lin(Math.min(1, c * f * perto))));
			}
	};
	// peça chanfrada. torto: quanto os cantos saem do lugar. giro: em radianos, nos três eixos
	const peca = (cor, [x, y, z], [w, h, d], { chanfro = .02, torto = .012, giro = [0, 0, 0], tom = vai(.88, 1.1) } = {}) => {
		const m = [w / 2, h / 2, d / 2];
		const r = Math.min(chanfro, ...m.map(a => a * .45));
		const c = rgb(CORES[cor]);
		const [sx, sy, sz] = giro.map(Math.sin);
		const [cx, cy, cz] = giro.map(Math.cos);
		const leva = ([a, b, e]) => {
			[b, e] = [b * cx - e * sx, b * sx + e * cx];
			[a, e] = [a * cy + e * sy, -a * sy + e * cy];
			[a, b] = [a * cz - b * sz, a * sz + b * cz];
			return [a + x, b + y, e + z];
		};
		const q = {};
		for (let i = 0; i < 8; i++) {
			const s = [i & 1 ? 1 : -1, i & 2 ? 1 : -1, i & 4 ? 1 : -1];
			const t = s.map(() => vai(-torto, torto));
			for (let k = 0; k < 3; k++)
				q[i + '.' + k] = leva(s.map((a, j) => a * (m[j] - (j == k ? 0 : r)) + t[j]));
		}
		const centro = [x, y, z];
		for (let k = 0; k < 3; k++) {
			const [u, v] = [1 << (k + 1) % 3, 1 << (k + 2) % 3];
			for (const b of [0, 1 << k]) {
				lado([b, b | u, b | u | v, b | v].map(i => q[i + '.' + k]), centro, c, tom);
			}
			for (const i of [0, u, v, u | v]) {
				const j = i | 1 << k;
				lado([q[i + '.' + (k + 1) % 3], q[j + '.' + (k + 1) % 3], q[j + '.' + (k + 2) % 3], q[i + '.' + (k + 2) % 3]], centro, c, tom * 1.07);
			}
		}
		for (let i = 0; i < 8; i++)
			lado([0, 1, 2].map(k => q[i + '.' + k]), centro, c, tom * 1.07);
	};
	const solido = (cor, faces, centro) => {
		for (const f of faces)
			lado(f, centro, rgb(CORES[cor]), 1);
	};
	return { peca, solido, vai,
		// blocos: [centro, tamanho] de cada bloco invisível que barra as pessoas
		salvar(nome, blocos, pasta = 'cenario') {
			const J = { asset: { version: '2.0', generator: 'gerar_lowpoly.mjs' }, scene: 0, scenes: [{ nodes: [0] }], nodes: [{ name: nome, children: [1] }, { name: 'modelo', mesh: 0 }], meshes: [], materials: [{ name: 'lowpoly', pbrMetallicRoughness: { metallicFactor: 0, roughnessFactor: 1 } }], accessors: [], bufferViews: [] };
			const B = [];
			let fim = 0;
			const acc = v => {
				const b = Buffer.from(new Float32Array(v.flat()).buffer);
				J.bufferViews.push({ buffer: 0, byteOffset: fim, byteLength: b.length, target: 34962 });
				B.push(b);
				fim += b.length;
				return J.accessors.push({ bufferView: J.bufferViews.length - 1, componentType: 5126, count: v.length, type: 'VEC3', min: [0, 1, 2].map(k => v.reduce((a, p) => Math.min(a, Math.fround(p[k])), 1 / 0)), max: [0, 1, 2].map(k => v.reduce((a, p) => Math.max(a, Math.fround(p[k])), -1 / 0)) }) - 1;
			};
			J.meshes.push({ name: nome, primitives: [{ attributes: { POSITION: acc(P), NORMAL: acc(N), COLOR_0: acc(C) }, material: 0 }] });
			blocos.forEach(([c, t], i) => {
				const v = [[0, 2, 3, 1], [4, 5, 7, 6], [0, 1, 5, 4], [2, 6, 7, 3], [0, 4, 6, 2], [1, 3, 7, 5]].flatMap(([a, b, e, d]) => [a, b, e, a, e, d]).map(n => c.map((x, k) => x + (n >> k & 1 ? .5 : -.5) * t[k]));
				J.nodes[0].children.push(J.nodes.length);
				J.nodes.push({ name: 'solido' + i + '-convcolonly', mesh: J.meshes.length });
				J.meshes.push({ name: 'solido', primitives: [{ attributes: { POSITION: acc(v) } }] });
			});
			const tam = gravar(`vila_modelos/${pasta}/${nome}.glb`, J, B);
			console.log(nome, P.length / 3, 'triângulos,', (tam / 1024 | 0) + ' KB');
		} };
}

function casinha() {
	const m = Modelo(7);
	const { peca, solido, vai } = m;
	const X = 2.3;
	const Z = 1.8;
	const H = 2.64;
	const T = 4.65;
	const fundo = .06;
	// paredes e empenas
	{
		const a = X - fundo;
		const b = Z - fundo;
		const c = [0, 2, 0];
		const v = (x, y, z) => [x, y, z];
		for (const s of [-1, 1]) {
			solido('reboco', [[v(-a, 0, s * b), v(a, 0, s * b), v(a, H, s * b), v(-a, H, s * b)], [v(s * a, 0, -b), v(s * a, 0, b), v(s * a, H, b), v(s * a, T - .12, 0), v(s * a, H, -b)]], c);
		}
	}
	// base de pedras, em duas fiadas
	for (const [n, fixo, eixo] of [[X, Z, 0], [X, -Z, 0], [Z, X, 1], [Z, -X, 1]])
		for (const fiada of [0, 1])
			for (let p = -n; p < n - .05;) {
				let w = vai(.28, .5);
				if (n - p - w < .2)
					w = n - p;
				const c = p + w / 2;
				const h = .25;
				const g = [w - .015, h, .18];
				if (!(eixo == 0 && fixo > 0 && Math.abs(c) < .62))
					peca('pedra', eixo ? [fixo, .125 + fiada * .25, c] : [c, .125 + fiada * .25, fixo], eixo ? [g[2], g[1], g[0]] : g, { chanfro: .05, torto: .02 });
				p += w;
			}
	// vigas
	const pau = (c, t, giro) => peca('madeira', c, t, { chanfro: .025, torto: .018, giro });
	for (const s of [-1, 1]) {
		for (const x of [-X + .02, X - .02])
			pau([x, 1.42, s * (Z - .02)], [.24, 1.9, .24]);
		for (const x of [-.82, .82])
			pau([x, 1.5, s * (Z - .02)], [.18, 2.05, .14]);
		pau([0, H - .27, s * Z], [2 * X + .2, .22, .18]);
		pau([s * (X - .01), H - .1, 0], [.18, .22, 2 * Z + .2]);
		pau([s * (X - .01), 3.45, 0], [.14, 1.7, .18]);
		pau([s * (X - .01), 1.5, 0], [.14, 2.05, .18]);
		for (const z of [-1, 1])
			pau([s * (X - .01), 1.5, z * .92], [.12, 2.1, .15], [z * .62, 0, 0]);
	}
	// porta, com tábuas, ferragem e degrau
	for (let i = 0; i < 5; i++)
		peca('porta', [-.4 + i * .2, 1.1, Z + .02], [.19, 2.1, .08], { torto: .006 });
	for (const y of [.5, 1.7])
		peca('ferro', [-.08, y, Z + .075], [.8, .08, .03]);
	peca('metal', [.34, 1.05, Z + .1], [.07, .12, .07], { chanfro: .03 });
	for (const x of [-.58, .58])
		pau([x, 1.1, Z + .03], [.17, 2.25, .2]);
	pau([0, 2.27, Z + .04], [1.42, .2, .24]);
	peca('pedra', [0, .045, Z + .28], [1.35, .09, .5], { chanfro: .04, torto: .02 });
	// janelas, com venezianas
	for (const x of [-1.55, 1.55]) {
		peca('vidro', [x, 1.55, Z - .02], [.66, .72, .06], { tom: 1 });
		for (const y of [1.16, 1.95])
			pau([x, y, Z + .03], [.86, .11, .16]);
		for (const d of [-.38, .38])
			pau([x + d, 1.55, Z + .03], [.1, .8, .15]);
		pau([x, 1.55, Z + .03], [.05, .72, .07]);
		pau([x, 1.55, Z + .03], [.66, .05, .07]);
		for (const d of [-.56, .56])
			peca('porta', [x + d * .98, 1.55, Z + .06], [.24, .8, .05], { giro: [0, -Math.sign(d) * .25, 0] });
	}
	// telhado: forro e telhas soltas, com a cumeeira um pouco caída
	const beira = .42;
	const subida = T - H + .08;
	const larg = Math.hypot(Z + beira, subida * (Z + beira) / Z);
	const ang = Math.atan2(subida, Z);
	const cai = x => -.07 * (1 - (x / X) ** 2);
	for (const s of [-1, 1]) {
		peca('madeira', [0, T - .02 - Math.sin(ang) * larg / 2, s * Math.cos(ang) * larg / 2], [2 * X + .62, .08, larg], { giro: [s * ang, 0, 0], torto: 0, tom: .8 });
		const F = 9;
		const C = 13;
		const fw = (2 * X + .8) / C;
		const fl = larg / F;
		for (let f = 0; f < F; f++)
			for (let i = 0; i < C + (f % 2); i++) {
				let x = -X - .4 + (i + .5 - (f % 2) * .5) * fw;
				x = Math.max(-X - .36, Math.min(X + .36, x));
				const ao = larg - (f + .5) * fl;
				peca('telha', [x, T + .1 + cai(x) - Math.sin(ang) * ao, s * Math.cos(ang) * ao], [fw * .97, .075, fl * 1.35], { chanfro: .025, torto: .016, giro: [s * (ang - .09), 0, vai(-.02, .02)], tom: vai(.82, 1.14) });
			}
	}
	for (let i = 0; i < 9; i++) {
		const x = -X - .2 + i * (2 * X + .4) / 8;
		peca('telha', [x, T + .17 + cai(x), 0], [.6, .16, .34], { chanfro: .06, giro: [0, 0, vai(-.03, .03)] });
	}
	// chaminé
	for (let f = 0; f < 9; f++)
		for (const [a, b] of [[-1, -1], [1, -1], [-1, 1], [1, 1]])
			peca('pedra', [1.55 + a * .16 + (f % 2 ? .02 : -.02), 3.1 + f * .235, -.65 + b * .16], [.33, .23, .33], { chanfro: .05, torto: .02 });
	peca('pedra', [1.55, 5.24, -.65], [.82, .13, .82], { chanfro: .04, torto: .02, tom: .8 });
	m.salvar('casinha_lowpoly', [[[0, 1.35, 0], [2 * X + .15, 2.7, 2 * Z + .15]]]);
}

function mesa() {
	const m = Modelo(21);
	const { peca, vai } = m;
	for (const x of [-.58, .58])
		for (const z of [-.28, .28])
			peca('madeira', [x, .34, z], [.12, .68, .12], { chanfro: .02, giro: [z * .2, 0, -x * .1] });
	for (const z of [-.27, .27])
		peca('madeira', [0, .58, z], [1.12, .13, .06]);
	for (const x of [-.59, .59])
		peca('madeira', [x, .2, 0], [.07, .09, .5]);
	for (let i = 0; i < 4; i++)
		peca('tabua', [vai(-.015, .015), .72, -.33 + i * .22], [1.52, .085, .21], { chanfro: .018, torto: .01, tom: vai(.9, 1.1) });
	m.salvar('mesa_lowpoly', [[[0, .38, 0], [1.52, .76, .88]]]);
}

// ---------- o que se leva na mão: em pé, com o cabo em x=0 e z=0, e a frente em +Z. Os cabos das cenas contam com estas medidas

function graveto() {
	const m = Modelo(3);
	const { peca } = m;
	const pau = (c, t, giro) => peca('galho', c, t, { chanfro: .008, torto: .003, giro, tom: 1 });
	pau([0, .16, 0], [.032, .34, .032]);
	pau([.004, .45, .006], [.028, .3, .028], [.05, 0, -.03]);
	pau([.016, .7, .008], [.021, .26, .021], [-.04, 0, -.06]);
	pau([-.02, .58, .02], [.014, .14, .014], [.3, 0, .45]);
	m.salvar('graveto', [], 'objetos');
}

function caneca() {
	const m = Modelo(5);
	const { peca } = m;
	const LADOS = 10;
	const R = .043;
	const lado = 2 * R * Math.tan(Math.PI / LADOS) + .004;
	const faixa = (y, h, r, t) => {
		for (let i = 0; i < LADOS; i++) {
			const a = 2 * Math.PI * i / LADOS;
			peca('barro', [Math.sin(a) * r, y, Math.cos(a) * r], [lado, h, .008], { chanfro: .002, torto: 0, giro: [0, a, 0], tom: t });
		}
	};
	faixa(.052, .1, R, 1);
	faixa(.1, .012, R + .001, 1.15);
	peca('barro', [0, .006, 0], [R * 1.75, .012, R * 1.75], { chanfro: .02, torto: 0, tom: .8 });
	peca('bebida', [0, .084, 0], [R * 1.72, .004, R * 1.72], { chanfro: .002, torto: 0, tom: 1 });
	// a asa, para -X, em volta dos dedos
	peca('barro', [-.092, .055, 0], [.012, .062, .018], { chanfro: .004, torto: 0, tom: 1 });
	for (const [y, g] of [[.09, -.2], [.02, .2]])
		peca('barro', [-.07, y, 0], [.052, .012, .018], { chanfro: .004, torto: 0, tom: 1, giro: [0, 0, -g] });
	m.salvar('caneca', [], 'objetos');
}

function enxada() {
	const m = Modelo(9);
	const { peca } = m;
	peca('tabua', [0, .7, 0], [.03, 1.4, .03], { chanfro: .008, torto: .002, tom: 1 });
	peca('ferro', [0, 1.37, .01], [.05, .06, .06], { chanfro: .01, torto: .002, tom: 1.3 });
	peca('ferro', [0, 1.32, .11], [.15, .014, .17], { chanfro: .005, torto: .003, giro: [.45, 0, 0], tom: 1.5 });
	m.salvar('enxada', [], 'objetos');
}

function espada() {
	const m = Modelo(11);
	const { peca } = m;
	peca('metal', [0, .015, 0], [.04, .035, .04], { chanfro: .012, torto: 0 });
	peca('porta', [0, .1, 0], [.026, .15, .032], { chanfro: .008, torto: .001 });
	peca('metal', [0, .185, 0], [.03, .026, .17], { chanfro: .008, torto: .001 });
	peca('aco', [0, .5, 0], [.012, .62, .046], { chanfro: .005, torto: 0, tom: 1.1 });
	peca('aco', [0, .83, 0], [.01, .07, .03], { chanfro: .005, torto: 0, tom: 1.15 });
	m.salvar('espada', [], 'objetos');
}

// A alça vai de lado a lado, em cima, e a mão a segura por baixo dela
function lampiao() {
	const m = Modelo(13);
	const { peca } = m;
	peca('ferro', [0, .012, 0], [.12, .024, .12], { chanfro: .008, torto: .001, tom: 1.2 });
	peca('chama', [0, .085, 0], [.076, .118, .076], { chanfro: .012, torto: .001, tom: 1.05 });
	for (const [x, z] of [[-1, -1], [1, -1], [-1, 1], [1, 1]])
		peca('ferro', [x * .045, .085, z * .045], [.012, .124, .012], { chanfro: .003, torto: .001, tom: 1.2 });
	peca('ferro', [0, .155, 0], [.12, .02, .12], { chanfro: .008, torto: .001, tom: 1.2 });
	peca('ferro', [0, .178, 0], [.07, .03, .07], { chanfro: .012, torto: .001, tom: 1.3 });
	for (const x of [-.056, .056])
		peca('ferro', [x, .228, 0], [.009, .15, .012], { chanfro: .003, torto: 0, tom: 1.3 });
	peca('ferro', [0, .3, 0], [.121, .014, .014], { chanfro: .004, torto: 0, tom: 1.3 });
	m.salvar('lampiao', [], 'objetos');
}

function flor() {
	const m = Modelo(15);
	const { peca } = m;
	peca('caule', [0, .13, 0], [.008, .26, .008], { chanfro: .002, torto: 0, tom: 1 });
	peca('caule', [.022, .2, .002], [.044, .004, .018], { chanfro: .0015, torto: .001, giro: [0, 0, .6], tom: 1.15 });
	for (let i = 0; i < 6; i++) {
		const a = Math.PI * i / 3;
		peca('petala', [Math.sin(a) * .027, .268, Math.cos(a) * .027], [.026, .007, .038], { chanfro: .003, torto: .001, giro: [-.35, a, 0], tom: 1 + i % 2 * .06 });
	}
	peca('miolo', [0, .269, 0], [.026, .016, .026], { chanfro: .006, torto: 0, tom: 1.05 });
	m.salvar('flor', [], 'objetos');
}

// A ponta para +Y. As penas são duas lâminas em cruz
function flecha() {
	const m = Modelo(17);
	const { peca } = m;
	peca('tabua', [0, .36, 0], [.018, .72, .018], { chanfro: .005, torto: 0, tom: 1 });
	peca('ferro', [0, .725, 0], [.03, .035, .03], { chanfro: .008, torto: 0, tom: 1.3 });
	peca('aco', [0, .77, 0], [.012, .08, .036], { chanfro: .005, torto: 0, tom: 1.1 });
	peca('aco', [0, .825, 0], [.009, .045, .018], { chanfro: .004, torto: 0, tom: 1.15 });
	for (const giro of [0, Math.PI / 2])
		peca('petala', [0, .08, 0], [.006, .13, .07], { chanfro: .002, torto: 0, giro: [0, giro, 0], tom: 1 });
	m.salvar('flecha', [], 'objetos');
}

// O fio para +Z
function machadinha() {
	const m = Modelo(19);
	const { peca } = m;
	peca('tabua', [0, .25, 0], [.028, .5, .034], { chanfro: .008, torto: .002, tom: 1 });
	peca('ferro', [0, .44, .005], [.045, .075, .06], { chanfro: .01, torto: .001, tom: 1.3 });
	peca('aco', [0, .44, .065], [.026, .09, .07], { chanfro: .006, torto: .001, tom: 1.05 });
	peca('aco', [0, .44, .11], [.01, .13, .035], { chanfro: .004, torto: 0, tom: 1.15 });
	m.salvar('machadinha', [], 'objetos');
}

graveto();
caneca();
enxada();
espada();
lampiao();
flor();
flecha();
machadinha();
