// Gera os personagens e a caixa em .glb, sem dependências.
// Uso, a partir da raiz do projeto: node vila_modelos/ferramentas/gerar_modelos.mjs
// Para criar um NPC novo, acrescente um item no fim de "pessoas", em tabelas/voxel.json, e rode de novo.
// A posição na lista é o número do personagem: 1-rapaz, 2-moca, 3-velho.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { tabela } from './tabelas.mjs';
const RAIZ = path.join(path.dirname(fileURLToPath(import.meta.url)), '..');
const CUBO = .0275; // metros. 64 cubos = 1,76 m. O cenário usa o dobro, 0,055
const D = [[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]];
const rgb = h => {
	h = h.slice(1);
	if (h.length == 3)
		h = [...h].map(c => c + c).join('');
	return [0, 2, 4].map(i => parseInt(h.substr(i, 2), 16) / 255);
};

const mix = (a, b, t) => {
	const p = rgb(a);
	const q = rgb(b);
	return '#' + p.map((v, i) => Math.floor((v + (q[i] - v) * t) * 255).toString(16).padStart(2, '0')).join('');
};

const lin = c => {
	c = Math.min(1, c);
	return c <= .04045 ? c / 12.92 : ((c + .055) / 1.055) ** 2.4;
};

const K = (x, y, z) => (x + 512) + (y + 512) * 1024 + (z + 512) * 1048576;
const rnd = (x, y, z) => {
	const s = Math.sin(x * 12.99 + y * 78.23 + z * 37.72) * 43758.5;
	return s - Math.floor(s);
};

const sm = (x, y, z) => {
	const X = Math.floor(x);
	const Y = Math.floor(y);
	const Z = Math.floor(z);
	const f = t => t * t * (3 - 2 * t);
	const a = f(x - X);
	const b = f(y - Y);
	const c = f(z - Z);
	const l = (p, q, t) => p + (q - p) * t;
	const g = (i, j, k) => rnd(X + i, Y + j, Z + k);
	return l(l(l(g(0, 0, 0), g(1, 0, 0), a), l(g(0, 1, 0), g(1, 1, 0), a), b), l(l(g(0, 0, 1), g(1, 0, 1), a), l(g(0, 1, 1), g(1, 1, 1), a), b), c);
};

// q = cubos por unidade. Formas são descritas em unidades e amostradas na resolução escolhida.
const V = q => {
	const m = new Map();
	return { m, q,
		put(x, y, z, c) {
			c == null ? m.delete(K(x, y, z)) : m.set(K(x, y, z), c);
		},
		fill(x0, x1, y0, y1, z0, z1, f) {
			for (let x = Math.floor(x0 * q); x < x1 * q; x++)
				for (let y = Math.floor(y0 * q); y < y1 * q; y++)
					for (let z = Math.floor(z0 * q); z < z1 * q; z++) {
						const c = f((x + .5) / q, (y + .5) / q, (z + .5) / q);
						if (c)
							m.set(K(x, y, z), c);
					}
			return this;
		},
		// seções [y, meia largura, meia profundidade, centro z]
		loft(cx, k, col, e = 2.5) {
			let W = 0;
			let d0 = 9e9;
			let d1 = -9e9;
			for (const a of k) {
				W = Math.max(W, a[1]);
				const c = a[3] || 0;
				d0 = Math.min(d0, c - a[2]);
				d1 = Math.max(d1, c + a[2]);
			}
			return this.fill(cx - W - 1, cx + W + 1, k[0][0], k[k.length - 1][0], d0 - 1, d1 + 1, (x, y, z) => {
				let i = 0;
				while (i < k.length - 2 && y > k[i + 1][0])
					i++;
				const a = k[i];
				const b = k[i + 1];
				const t = Math.min(1, Math.max(0, (y - a[0]) / (b[0] - a[0])));
				const l = j => (a[j] || 0) + ((b[j] || 0) - (a[j] || 0)) * t;
				return Math.pow(Math.abs(x - cx) / l(1), e) + Math.pow(Math.abs(z - l(3)) / l(2), e) <= 1 ? (typeof col == 'function' ? col(x, y, z) : col) : 0;
			});
		},
		box(x, y, z, w, h, d, c) {
			return this.fill(x, x + w, y, y + h, z, z + d, typeof c == 'function' ? c : () => c);
		},
		// pinta o cubo mais à frente
		face(x, y, w, h, c, out = 0) {
			const n = a => Math.max(1, Math.round(a * q));
			const X = Math.round(x * q);
			const Y = Math.round(y * q);
			for (let i = 0; i < n(w); i++)
				for (let j = 0; j < n(h); j++)
					for (let z = 40; z > -40; z--)
						if (m.has(K(X + i, Y + j, z))) {
							for (let o = 0; o <= out; o++)
								m.set(K(X + i, Y + j, z + o), c);
							break;
						}
			return this;
		} };
};

// tecido com dobras largas e barra escura
const cloth = (c, k = .16) => {
	const a = [0, 1, 2, 3].map(i => mix(c, '#1c1418', k * i / 3));
	return (x, y, z) => a[Math.min(3, sm(x * .45 + 9, y * .22, z * .45) * 4 | 0)];
};

// ---------- malha
function mesh(v, noise = .03) {
	const P = [];
	const N = [];
	const C = [];
	const I = [];
	const m = v.m;
	for (const [k, col] of m) {
		const p = [(k & 1023) - 512, (k >> 10 & 1023) - 512, (k >> 20) - 512];
		const c = rgb(col);
		const r = 1 - noise + rnd(...p) * noise * 2;
		for (const n of D) {
			if (m.has(K(p[0] + n[0], p[1] + n[1], p[2] + n[2])))
				continue;
			const a = n.findIndex(e => e);
			const u = (a + 1) % 3;
			const w = (a + 2) % 3;
			const b = P.length / 3;
			const ao = [];
			const o = p.map((e, i) => e + n[i]);
			const at = (i, j) => {
				const z = [...o];
				z[u] += i;
				z[w] += j;
				return m.has(K(...z)) ? 1 : 0;
			};
			for (const [s, t] of [[0, 0], [1, 0], [1, 1], [0, 1]]) {
				const e = [...p];
				e[a] += n[a] > 0 ? 1 : 0;
				e[u] += s;
				e[w] += t;
				P.push(e[0] / v.q, e[1] / v.q, e[2] / v.q);
				N.push(...n);
				const x = at(s ? 1 : -1, 0);
				const y = at(0, t ? 1 : -1);
				const z = at(s ? 1 : -1, t ? 1 : -1);
				const f = 1 - .085 * (x && y ? 3 : x + y + z);
				ao.push(f);
				C.push(...c.map(e => lin(e * r * f)));
			}
			const i = ao[0] + ao[2] >= ao[1] + ao[3] ? [0, 1, 2, 0, 2, 3] : [1, 2, 3, 1, 3, 0];
			if (n[a] < 0)
				i.reverse();
			for (const e of i)
				I.push(e + b);
		}
	}
	return { P, N, C, I };
}

const part = (p, v, x, y, z) => {
	const g = { pos: [x, y, z], filhos: [], mesh: v ? mesh(v) : null };
	p.filhos.push(g);
	return g;
};

// ---------- personagem, em unidades de 64 de altura, frente para +Z
function npc(o, q) {
	const root = { pos: [0, 0, 0], filhos: [], mesh: null };
	const hip = part(root, 0, 0, 32, 0);
	const sk = o.pele;
	const sk2 = mix(sk, '#7a2f22', .22);
	const sh = cloth(o.camisa);
	const pa = cloth(o.calca);
	const bo = cloth(o.bota, .25);
	const w = o.larg || 1;
	const leg = X => {
		const t = part(hip, V(q).loft(0, [[-17, 2.3, 2.4], [-15, 2.5, 2.6], [-6, 3, 3.2], [1.5, 2.5, 2.7]], pa), X, 0, 0);
		t.mesh.afina = .955;
		const s = part(t, V(q).loft(0, [[-13, 1.8, 2, -.1], [-6, 2.4, 2.6, -.4], [0, 2.4, 2.5], [1.6, 2, 2.1]], pa).loft(0, [[-14, 2, 2.3, -.1], [-6.2, 2.7, 2.9, -.4]], bo).loft(0, [[-7.2, 2.9, 3.1, -.4], [-6, 2.9, 3.1, -.4]], mix(o.bota, '#e8d2a8', .18)), 0, -15, 0);
		const f = part(s, V(q).loft(0, [[-3, 2.3, 4, 1.6], [-1.4, 2.2, 3.7, 1.4], [0, 2, 2.5, .2], [1.6, 1.9, 2.2, -.1]], bo).loft(0, [[-3, 2.5, 4.3, 1.6], [-2.1, 2.5, 4.3, 1.6]], mix(o.bota, '#120c0c', .55)), 0, -14, 0);
		return { t, s, f };
	};
	const L = leg(-3);
	const R = leg(3);
	const up = part(hip, 0, 0, 0, 0);
	const B = o.barriga || 0;
	const tor = [[-2, 5.9 * w, 3.8], [2, 5.7 * w, 3.7 + B * .6, B * .5], [6, 5.2 * w, 3.4 + B, B * .8], [11, 6.3 * w, 3.8 + B * .4, B * .2], [15, 7 * w, 3.9], [18, 6.6 * w, 3.2, -.2], [19.6, 3.6, 2.4, -.3]];
	const fat = (k, d) => k.map(a => [a[0], a[1] + d, a[2] + d, a[3] || 0]);
	const t = V(q).loft(0, tor, pa).loft(0, tor, (x, y, z) => y > 1.5 ? sh(x, y, z) : 0);
	if (o.saia)
		t.loft(0, [[-7, 7.4, 7.4], [-3, 6.9, 6.7], [0, 6.2, 5], [2, 5.8, 4]], (x, y, z) => y < -5.9 ? mix(o.camisa, '#f0d9a0', .45) : sh(x, y, z));
	else
		t.loft(0, [[-3.4, 6.4 * w, 4.3 + B * .5, B * .4], [2, 5.9 * w, 3.9 + B * .6, B * .5]], (x, y, z) => Math.abs(x) > .6 || z < 0 ? sh(x, y, z) : 0);
	if (o.colete) {
		const cl = cloth(o.colete, .22);
		t.loft(0, [[-(o.casaco || 1), 6.7 * w, 4.6 + B * .5, B * .4], ...fat(tor.slice(1), .6)], (x, y, z) => (z < 0 || Math.abs(x) > 1.1 + Math.max(0, y - 9) * .28) && (Math.abs(x) < 6.2 * w || y < 12) ? cl(x, y, z) : 0);
	}
	t.loft(0, [[1.3, 6.4 * w, 4.4 + B * .7, B * .5], [2.9, 6.3 * w, 4.3 + B * .75, B * .55]], o.cinto).face(-1, 1.4, 2, 1.4, '#b99a55');
	// gola aberta
	t.fill(-2, 2, 15, 20, 0, 6, (x, y, z) => 0);
	if (o.lenco)
		t.loft(0, [[17.6, 3.6, 3.4, .1], [19.4, 3.2, 3.1, 0], [20.6, 2.7, 2.8, 0]], cloth(o.lenco, .2)).box(.2, 14.6, 3.2, 1.8, 3.4, 1.2, o.lenco);
	else
		t.face(-1.5, 16, 3, 2.4, sk).face(-.5, 14.6, 1, 1.4, sk);
	part(up, t, 0, 0, 0);
	const arm = S => {
		const a = part(up, V(q).loft(0, [[-11.8, 1.7, 1.8], [-10, 1.8, 1.9], [-4, 2.2, 2.3], [0, 2.5, 2.6], [1.6, 1.9, 2]], sh), S * 7.9 * w, 17.2, -.1);
		const f = part(a, V(q).loft(0, [[-9, 1.15, 1.35], [-3, 1.7, 1.8], [1.4, 1.6, 1.7]], sk).loft(0, o.manga ? [[-8.6, 1.6, 1.7], [1.5, 1.8, 1.9]] : [[-2.4, 2.1, 2.2], [1.5, 1.9, 2]], sh)
			.loft(0, [[-12.4, .8, 1.3, .3], [-11, 1, 1.7, .3], [-9, 1, 1.5, .1], [-8.4, .9, 1.2]], sk).box(-S * 1.2 - .6, -11, 1.2, 1.2, 2, 1.1, sk), 0, -10.5, 0);
		return { a, f };
	};
	const aL = arm(-1);
	const aR = arm(1);
	// cabeça
	const hd = [[1.2, 2.3, 2.5, 1.2], [2.4, 3.1, 3.6, .7], [4.6, 3.8, 4.4, .2], [8, 4.05, 4.7, 0], [10, 3.7, 4.3, -.2], [11.3, 2.7, 3.2, -.4], [12, 1.4, 1.8, -.5]];
	const c = o.cabelo;
	const hc = (() => {
		const a = [c, mix(c, '#1a1014', .18), mix(c, '#1a1014', .34), mix(c, '#fff0d0', .12)];
		return (x, y, z) => a[sm(x * .9, y * .25, z * .9 + 3) * 4 | 0];
	})();
	const h = V(q).loft(0, [[-2.5, 2.2, 2.2, -.3], [3, 2.1, 2.3, -.2]], mix(sk, '#5a2a20', .12), 2).loft(0, hd, sk, 2.4);
	h.box(-4.7, 5, -.8, 1.1, 2.4, 1.7, sk2).box(3.6, 5, -.8, 1.1, 2.4, 1.7, sk2);
	if (q == 1)
		h.face(-3, 6, 1, 1, '#efe6da').face(2, 6, 1, 1, '#efe6da').face(-2, 6, 1, 1, o.olho).face(1, 6, 1, 1, o.olho).face(-3, 7, 2, 1, mix(sk, '#4a2018', .3)).face(1, 7, 2, 1, mix(sk, '#4a2018', .3)).face(-3, 8, 2, 1, o.sobr || c).face(1, 8, 2, 1, o.sobr || c);
	else
		h.face(-3, 8, 2, 1, o.sobr || c).face(1, 8, 2, 1, o.sobr || c);
	h.face(-1, 4.4, 2, 1.6, mix(sk, '#b0523c', .12), 1).face(-1.5, 3, 3, .8, mix(sk, '#7c2a26', .5));
	const eyes = () => {
		if (q < 1) {
			const y = Math.round(6 * q);
			for (const x of [-2, 1])
				for (let z = 20; z > 0; z--)
					if (h.m.has(K(x, y, z))) {
						h.put(x, y, z, o.olho);
						break;
					}
		}
	};
	const cap = d => hd.map(a => [a[0] + (a[0] > 9 ? d : 0), a[1] + d, a[2] + d, a[3]]);
	if (o.tipo == 'curto')
		h.loft(0, cap(.8), (x, y, z) => y > 9.4 - (x > 0 ? .9 : 0) && z > 0 || z <= 0 && y > 5 + (z + 4) * .35 && !(Math.abs(x) > 3.5 && y < 7.4 && z > -1.2) || z < 1.6 && y > 7.6 ? hc(x, y, z) : 0, 2.4).loft(-.6, [[11, 3.6, 3.6, .6], [12.6, 2.8, 2.8, .9], [13.4, 1.5, 1.8, 1.2]], hc).loft(1.5, [[9, 1.8, 1.2, 4], [11.4, 1.8, 1.5, 3.6]], hc);
	if (o.tipo == 'longo')
		h.loft(0, cap(.9), (x, y, z) => y > 9.6 + Math.abs(x + 1) * -.35 && z > 0 || z <= .8 && y > 3 ? hc(x, y, z) : 0, 2.4).loft(0, [[-9, 2, 1.1, -4.6], [-5, 3.3, 1.7, -4.4], [1, 4.2, 2.2, -3.6], [6, 4.7, 2.6, -2.8]], hc, 2.2).loft(-4.1, [[-1.5, .7, 1.1, .2], [3, .9, 1.5, 0], [8, .9, 1.7, 0]], hc, 2).loft(4.1, [[-1.5, .7, 1.1, .2], [3, .9, 1.5, 0], [8, .9, 1.7, 0]], hc, 2).loft(0, [[-1.4, 3.9, 2.1, -4], [-.3, 4, 2.2, -3.9]], o.fita);
	if (o.tipo == 'careca')
		h.loft(0, cap(.7), (x, y, z) => z < .4 && y > 3.4 && y < 8.6 - (z > -2 ? .6 : 0) && !(Math.abs(x) > 3.5 && z > -1.2 && y < 7.4) ? hc(x, y, z) : 0, 2.4).loft(0, [[-5, 1.1, 1, 3.4], [-2.5, 2.5, 1.7, 3.2], [1, 3.5, 2.6, 2.6], [4.4, 4.1, 3.3, 1.9]], (x, y, z) => z > .3 && !(Math.abs(x) < 1.5 && y > 3 && y < 3.9) ? hc(x, y, z) : 0, 2.2).face(-2, 3.9, 4, .9, c, 1);
	eyes();
	const H = part(up, h, 0, 20, 0);
	const carga = part(up, null, 0, 4.2, 11.2);
	const topo = part(H, null, 0, 9.6, -.3); // onde assenta um chapéu
	return { root, hip, up, L, R, aL, aR, H, carga, topo, curva: o.curva || 0 };
}

const { pessoas: PESSOAS, chao: CHAO } = tabela('voxel');

// ---------- poses. wf = andando, cf = carregando, ph = fase do passo, br = respiração
function pose(m, wf, cf, ph, br) {
	const A = (m.saia ? .38 : cf ? .4 : .5) * wf;
	const r = new Map();
	const set = (n, x = 0, y = 0, z = 0) => r.set(n, [x, y, z]);
	let up = 0;
	for (const [l, f] of [[m.L, ph], [m.R, ph + Math.PI]]) {
		const t = -A * Math.sin(f) - .06 * wf;
		const n = (.1 + .85 * Math.max(0, Math.cos(f))) * wf + cf * .06;
		set(l.t, t - cf * .03);
		set(l.s, n);
		set(l.f, -(t + n) * .75);
		up = Math.max(up, 15 * Math.cos(t) + 14 * Math.cos(t + n));
	}
	set(m.hip, 0, Math.sin(ph) * .07 * wf);
	set(m.up, m.curva + .04 * wf - cf * .09, -Math.sin(ph) * .14 * wf * (1 - cf * .7));
	for (const [a, f, S] of [[m.aL, ph + Math.PI, -1], [m.aR, ph, 1]]) {
		set(a.a, (-A * .9 * Math.sin(f) + .04) * (1 - cf) - .62 * cf, 0, S * (.07 * (1 - cf) + .02 * cf + br * .006));
		set(a.f, (-.18 - wf * (.22 + .18 * Math.sin(f))) * (1 - cf) - .95 * cf);
	}
	set(m.H, -m.curva * .7 + cf * .05 + br * .012, Math.sin(ph) * .06 * wf);
	return { r, y: up + 3 };
}

// ---------- poses em que o pé é que manda: diz-se onde ele está e o joelho é calculado
const quadro = m => {
	const r = new Map();
	return { r, set: (n, x = 0, y = 0, z = 0) => r.set(n, [x, y, z]),
		// z = frente, h = altura do tornozelo, p = ponta do pé para baixo, Y = altura do quadril
		perna(l, z, h, p, Y) {
			const y = h - Y;
			const d = Math.min(28.9, Math.hypot(y, z));
			const n = Math.acos(Math.max(-1, Math.min(1, (d * d - 421) / 420)));
			const t = Math.atan2(-z, -y) - Math.atan2(14 * Math.sin(n), 15 + 14 * Math.cos(n));
			r.set(l.t, [t, 0, 0]);
			r.set(l.s, [n, 0, 0]);
			r.set(l.f, [p - t - n, 0, 0]);
		} };
};

// Corrida: no chão o pé recua em velocidade constante, para não deslizar.
// passada = quanto o pé recua no chão, em cubos. CONTATO = parte do ciclo com o pé no chão. Abaixo de 0,5 há voo.
const CONTATO = .34;
const PONTA = 5.4;
const velocidadeCorrida = o => o.passada / (CONTATO * o.ritmo) * CUBO * (o.alt || 1);

function corrida(m, o, ph) {
	const { r, set, perna } = quadro(m);
	const S = o.passada;
	const g = o.garra || 1;
	const saia = m.saia ? .85 : 1;
	const Y = 29 - 1.7 * Math.cos(2 * ph + .25); // baixa logo depois de pisar, alta no voo
	const apoio = k => {
		const p = .95 * Math.max(0, (k - .45) / .55) ** 1.6;
		const bola = S * (.42 - k) + PONTA; // ponta do pé fixa, calcanhar sobe no fim
		return { z: bola - (PONTA * Math.cos(p) - 3 * Math.sin(p)), h: 3 * Math.cos(p) + PONTA * Math.sin(p), p };
	};
	const pe = (l, f) => {
		let u = f / (2 * Math.PI) - .5 + CONTATO / 2;
		u -= Math.floor(u);
		let e;
		if (u < CONTATO)
			e = apoio(u / CONTATO);
		else {
			const s = (u - CONTATO) / (1 - CONTATO);
			const a = apoio(1);
			const b = apoio(0);
			const v = -S / CONTATO * (1 - CONTATO);
			const s2 = s * s;
			const s3 = s2 * s;
			// o calcanhar sobe atrás e o joelho vem alto na frente
			e = { z: (2 * s3 - 3 * s2 + 1) * a.z + (s3 - 2 * s2 + s) * v * .75 + (3 * s2 - 2 * s3) * b.z + (s3 - s2) * v * .95, h: a.h + (b.h - a.h) * s + 16.5 * g * saia * Math.sin(Math.PI * s ** .85), p: a.p * (1 - s) ** 1.5 + .5 * Math.sin(Math.PI * s) - .35 * Math.sin(Math.PI * s ** 3) };
		}
		perna(l, e.z, e.h, e.p, Y);
	};
	pe(m.L, ph);
	pe(m.R, ph + Math.PI);
	const giro = Math.sin(ph);
	set(m.hip, 0, giro * .14);
	set(m.up, m.curva + .2 * g + .03 * Math.cos(2 * ph), -giro * .36 * g, 0);
	// cotovelo fecha quando o braço vem à frente e abre atrás; a mão cruza um pouco para o meio
	for (const [a, f, s] of [[m.aL, ph + Math.PI, -1], [m.aR, ph, 1]]) {
		const b = Math.sin(f - .15);
		set(a.a, (-.85 * b + .22) * g, 0, s * (.16 - .1 * b));
		set(a.f, -1.55 - .45 * b, 0, -s * .22);
	}
	set(m.H, -m.curva * .7 - .16 * g, giro * .2 * g);
	return { r, y: Y };
}

// Passa pelos valores da lista [momento de 0 a 1, ...valores], com entrada e saída suaves
const passar = (k, s) => {
	let i = 0;
	while (i < k.length - 2 && s > k[i + 1][0])
		i++;
	const a = k[i];
	const b = k[i + 1];
	const u = Math.min(1, Math.max(0, (s - a[0]) / (b[0] - a[0])));
	const e = u * u * (3 - 2 * u);
	return a.slice(1).map((v, j) => v + (b[j + 1] - v) * e);
};

// Pulo: quem sobe é o código do jogo. Aqui o corpo estica, recolhe as pernas e prepara a descida.
function pulo(m, s) {
	const { r, set, perna } = quadro(m);
	//                      quadril  perna direita   perna esquerda  tronco braço  abre cotovelo
	const [Y, z1, h1, p1, z2, h2, p2, tr, br, ab, co] = passar([[0, 31, -1, 4, .35, -3, 4.5, .5, .12, -.5, .25, -.5], [.2, 32, -4, 4.5, .75, -6, 5, .8, .02, -1.5, .35, -.7], [.5, 31, 7, 14, .25, -4, 11, .5, .14, -1.15, .75, -.8], [.82, 31, 4, 5, 0, -1, 5.5, .1, .12, -.7, .8, -.6], [1, 30.5, 3, 3.4, 0, -2, 3.6, 0, .16, -.5, .6, -.6]], s);
	perna(m.L, z1, h1, p1, Y);
	perna(m.R, z2, h2, p2, Y);
	set(m.hip);
	set(m.up, m.curva + tr);
	for (const [a, d] of [[m.aL, -1], [m.aR, 1]]) {
		set(a.a, br, 0, d * ab);
		set(a.f, co);
	}
	set(m.H, -m.curva * .7 - tr * .6);
	return { r, y: Y };
}

// Chegada ao chão: os joelhos amortecem e ele se levanta
function pouso(m, s) {
	const { r, set, perna } = quadro(m);
	const [Y, tr, br, ab, co] = passar([[0, 30.5, .16, -.5, .6, -.6], [.35, 25, .36, .25, .4, -.7], [1, 32, 0, .04, .07, -.18]], s);
	const a = 1 - s;
	perna(m.L, 3 * a, 3, 0, Y);
	perna(m.R, -2 * a, 3, 0, Y);
	set(m.hip);
	set(m.up, m.curva + tr);
	for (const [b, d] of [[m.aL, -1], [m.aR, 1]]) {
		set(b.a, br, 0, d * ab);
		set(b.f, co);
	}
	set(m.H, -m.curva * .7 - tr * .5);
	return { r, y: Y };
}

// Sentado em assento de 0,44 m, com as mãos nas coxas. A origem fica no chão, embaixo do quadril.
function sentado(m, s) {
	const { r, set, perna } = quadro(m);
	const v = Math.sin(s * 2 * Math.PI);
	const Y = .44 / (CUBO * m.alt) + 2.6;
	perna(m.L, 15.5, 3, 0, Y);
	perna(m.R, 14, 3, 0, Y);
	set(m.hip);
	set(m.up, m.curva * .6 - .04 + .008 * v);
	for (const [a, d] of [[m.aL, -1], [m.aR, 1]]) {
		set(a.a, -.42, 0, d * (.1 + .006 * v));
		set(a.f, -.85, 0, -d * .12);
	}
	set(m.H, -m.curva * .5 + .04 + .012 * v);
	return { r, y: Y };
}

// Fazendo força em algo pesado que está no chão: pernas firmes, corpo para a frente e as mãos nele
function segurar(m, s) {
	const { r, set, perna } = quadro(m);
	const t = Math.sin(s * 2 * Math.PI);
	const f = Math.sin(s * 2 * Math.PI * 6) * .012;
	const Y = 27.5 - .5 * t;
	perna(m.L, 3.5, 3, 0, Y);
	perna(m.R, -6, 3.6, .12, Y);
	set(m.hip);
	set(m.up, m.curva * .5 + .5 + .03 * t + f);
	for (const [a, d] of [[m.aL, -1], [m.aR, 1]]) {
		set(a.a, -1.25 - .03 * t, 0, d * .12);
		set(a.f, -.22 + f * 2, 0, 0);
	}
	set(m.H, -m.curva * .5 - .32 + f);
	return { r, y: Y };
}

// Gestos: mexem só nas partes que aparecem aqui, para valer parado, andando ou sentado.
// As de _direita e _esquerda são poses paradas: o jogo as mantém enquanto uma pessoa leva a outra pela mão.
// Cada um diz a duração e a pose no momento s, de 0 a 1. Gesto novo entra aqui e já aparece na roda do jogo.
const onda = (s, vezes) => Math.sin(s * 2 * Math.PI * vezes);

// Uma pose para cada braço: _direita é o aL, que fica em -X, porque a frente é +Z.
const lados = (nome, pose) => ({ [nome + '_direita']: [1, (m, s, set) => pose(m.aL, -1, set)], [nome + '_esquerda']: [1, (m, s, set) => pose(m.aR, 1, set)] });
const GESTOS = {
	acenar: [1.5, (m, s, set) => {
			const v = onda(s, 3);
			set(m.aL.a, -.25, 0, -2.35 - .07 * v);
			set(m.aL.f, -.12, 0, -.45 + .42 * v);
			set(m.H, -m.curva * .7 - .06, 0, -.07);
		}],
	chamar: [1.5, (m, s, set) => {
			const v = onda(s, 3);
			set(m.aL.a, -1.25, 0, -.25);
			set(m.aL.f, -1.15 - .65 * v, 0, 0);
			set(m.H, -m.curva * .7 + .05 * v);
		}],
	apontar: [1.6, (m, s, set) => {
			set(m.aL.a, -1.5, 0, -.05);
			set(m.aL.f, -.04);
			set(m.H, -m.curva * .7 - .04);
		}],
	concordar: [1.1, (m, s, set) => set(m.H, -m.curva * .7 + .14 + .24 * onda(s, 2))],
	negar: [1.2, (m, s, set) => set(m.H, -m.curva * .7 + .04, .5 * onda(s, 2))],
	// poses de levar alguém pela mão: o braço do lado de quem está junto. d diz para que lado é fora.
	...lados('mao', (b, d, set) => {
		set(b.a, .06, 0, d * .24);
		set(b.f, -.3, 0, -d * .05);
	}),
	...lados('puxar', (b, d, set) => {
		set(b.a, .55, 0, d * .12);
		set(b.f, -.15);
	}),
	...lados('ser_puxado', (b, d, set) => {
		set(b.a, -.9, 0, -d * .1);
		set(b.f, -.25);
	}),
	comemorar: [1.5, (m, s, set) => {
			const v = onda(s, 4);
			for (const [b, d] of [[m.aL, -1], [m.aR, 1]]) {
				set(b.a, -.1, 0, d * (2.6 + .18 * v));
				set(b.f, -.15, 0, d * (.25 - .2 * v));
			}
			set(m.H, -m.curva * .7 - .18);
		}]
};

const poseDoGesto = (m, nome, s) => {
	const { r, set } = quadro(m);
	GESTOS[nome][1](m, s, set);
	return { r };
};

// partes do corpo de cada gesto: vai dentro do modelo, para o jogo saber o que não mexer
const partesDosGestos = m => Object.fromEntries(Object.keys(GESTOS).map(n => [n, [...poseDoGesto(m, n, 0).r.keys()].map(p => p.nome)]));

// nome, duração e pose. As de uma vez só não repetem.
const acoes = (m, o) => [{ nome: 'correr', dur: o.ritmo, m, quadro: s => corrida(m, o, 2 * Math.PI * s) }, { nome: 'sentado', dur: 4, m, quadro: s => sentado(m, s) }, { nome: 'segurar', dur: 2.4, m, quadro: s => segurar(m, s) }, { nome: 'pular', dur: .6, m, unica: 1, quadro: s => pulo(m, s) }, { nome: 'pousar', dur: .3, m, unica: 1, quadro: s => pouso(m, s) }, ...Object.entries(GESTOS).map(([nome, [dur]]) => ({ nome, dur, m, unica: 1, quadro: s => poseDoGesto(m, nome, s) }))];
const quat = ([x, y, z]) => {
	const [a, b, c] = [x, y, z].map(v => Math.cos(v / 2));
	const [s, t, u] = [x, y, z].map(v => Math.sin(v / 2));
	return [s * b * c + a * t * u, a * t * c - s * b * u, a * b * u + s * t * c, a * b * c - s * t * u];
};

// ---------- escrita do .glb
function glb(arq, raiz, esc, anims = []) {
	const J = { asset: { version: '2.0', generator: 'gerar_modelos.mjs' }, scene: 0, scenes: [{ nodes: [0] }], nodes: [], meshes: [], materials: [{ name: 'voxel', pbrMetallicRoughness: { baseColorFactor: [1, 1, 1, 1], metallicFactor: 0, roughnessFactor: 1 } }], accessors: [], bufferViews: [], buffers: [] };
	const B = [];
	let off = 0;
	let tri = 0;
	const acc = (arr, type, n, ct = 5126, target) => {
		const b = Buffer.from((ct == 5126 ? new Float32Array(arr) : new Uint32Array(arr)).buffer);
		J.bufferViews.push({ buffer: 0, byteOffset: off, byteLength: b.length, ...(target ? { target } : {}) });
		B.push(b);
		off += b.length;
		const min = Array(n).fill(Infinity);
		const max = Array(n).fill(-Infinity);
		const f = ct == 5126 ? new Float32Array(arr) : arr;
		for (let i = 0; i < f.length; i++) {
			const k = i % n;
			if (f[i] < min[k])
				min[k] = f[i];
			if (f[i] > max[k])
				max[k] = f[i];
		}
		J.accessors.push({ bufferView: J.bufferViews.length - 1, componentType: ct, count: arr.length / n, type, min, max });
		return J.accessors.length - 1;
	};
	const id = new Map();
	const add = n => {
		const i = J.nodes.length;
		const o = { name: n.nome };
		J.nodes.push(o);
		id.set(n, i);
		o.translation = n.pos.map(v => v * esc);
		if (n.extras)
			o.extras = n.extras;
		if (n.mesh) {
			const g = n.mesh;
			const a = g.afina || 1;
			tri += g.I.length / 3;
			J.meshes.push({ name: n.nome, primitives: [{ attributes: { POSITION: acc(g.P.map((v, k) => v * esc * (k % 3 == 1 ? 1 : a)), 'VEC3', 3, 5126, 34962), NORMAL: acc(g.N, 'VEC3', 3, 5126, 34962), COLOR_0: acc(g.C, 'VEC3', 3, 5126, 34962) }, indices: acc(g.I, 'SCALAR', 1, 5125, 34963), material: 0 }] });
			o.mesh = J.meshes.length - 1;
		}
		if (n.filhos.length)
			o.children = n.filhos.map(add);
		return i;
	};
	add(raiz);
	if (anims.length)
		J.animations = anims.map(({ nome, dur, wf, cf, m, quadro: qd, unica }) => {
			const N = 24;
			const ts = [];
			const fr = [];
			for (let i = 0; i <= N; i++) {
				ts.push(dur * i / N);
				const f = 2 * Math.PI * i / N;
				fr.push(qd ? qd(i / N) : pose(m, wf, cf, wf ? f : 0, wf ? 0 : Math.sin(f)));
			}
			const t = acc(ts, 'SCALAR', 1);
			const A = { name: unica ? nome : nome + '-loop', samplers: [], channels: [] };
			const ch = (n, p, o) => {
				A.samplers.push({ input: t, output: o, interpolation: 'LINEAR' });
				A.channels.push({ sampler: A.samplers.length - 1, target: { node: id.get(n), path: p } });
			};
			for (const n of fr[0].r.keys())
				ch(n, 'rotation', acc(fr.flatMap(f => quat(f.r.get(n))), 'VEC4', 4));
			if (fr[0].y !== undefined)
				ch(m.hip, 'translation', acc(fr.flatMap(f => [0, f.y * esc, 0]), 'VEC3', 3));
			return A;
		});
	J.buffers = [{ byteLength: off }];
	let j = Buffer.from(JSON.stringify(J));
	j = Buffer.concat([j, Buffer.alloc((4 - j.length % 4) % 4, 32)]);
	const b = Buffer.concat(B);
	const h = Buffer.alloc(20);
	const c = Buffer.alloc(8);
	h.write('glTF', 0);
	h.writeUInt32LE(2, 4);
	h.writeUInt32LE(28 + j.length + b.length, 8);
	h.writeUInt32LE(j.length, 12);
	h.writeUInt32LE(0x4E4F534A, 16);
	c.writeUInt32LE(b.length, 0);
	c.writeUInt32LE(0x004E4942, 4);
	const p = path.join(RAIZ, arq);
	fs.mkdirSync(path.dirname(p), { recursive: true });
	fs.writeFileSync(p, Buffer.concat([h, j, c, b]));
	console.log(arq, (tri / 1000).toFixed(1) + ' mil triângulos');
}

for (const [i, o] of PESSOAS.entries()) {
	const m = npc(o, 1);
	m.saia = o.saia;
	m.alt = o.alt || 1;
	// velocidades em que o pé não desliza: vão dentro do modelo, para o jogo se ajustar sozinho ao trocar a aparência
	m.root.extras = { passo_andando: o.saia ? 1.1 : 1.5, passo_carregando: o.saia ? .9 : 1, passo_correndo: +velocidadeCorrida(o).toFixed(2) };
	const n = (g, s) => g.nome = s;
	n(m.root, o.nome);
	n(m.hip, 'quadril');
	n(m.up, 'tronco');
	n(m.H, 'cabeca');
	n(m.carga, 'ponto_carga');
	n(m.topo, 'ponto_cabeca');
	for (const [l, s] of [[m.L, 'd'], [m.R, 'e']]) {
		n(l.t, 'coxa_' + s);
		n(l.s, 'canela_' + s);
		n(l.f, 'pe_' + s);
	}
	for (const [a, s] of [[m.aL, 'd'], [m.aR, 'e']]) {
		n(a.a, 'braco_' + s);
		n(a.f, 'antebraco_' + s);
	}
	m.root.extras.gestos = partesDosGestos(m);
	glb(`personagens/${i + 1}-${o.nome}.glb`, m.root, CUBO * (o.alt || 1), [['parado', 4, 0, 0], ['andar', 1, 1, 0], ['carregar_parado', 4, 0, 1], ['carregar_andar', 1.25, 1, 1]].map(([nome, dur, wf, cf]) => ({ nome, dur, wf, cf, m })).concat(acoes(m, o)));
	console.log('  corrida sem deslizar:', velocidadeCorrida(o).toFixed(2), 'm/s');
}

const wd = cloth('#a3764a', .2);
const caixa = { pos: [0, 0, 0], filhos: [], nome: 'caixa', mesh: mesh(V(1).box(-6, 0, -6, 12, 11, 12, (x, y, z) => {
		const n = [x + 6, y, z + 6].map((a, i) => Math.min(a, (i == 1 ? 11 : 12) - a)).filter(a => a < 1.3).length;
		return n > 1 ? '#6b4a30' : Math.abs(y % 2.75 - .2) < .3 && n == 1 ? '#7b5636' : wd(x * 2, y, z * 2);
	})) };
glb('objetos/caixa.glb', caixa, CUBO);

// ---------- cenário, em cubos de 0,055 m
const CUBO_CENARIO = CUBO * 2;

// O final do nome do nó diz à Godot para criar colisão: -col segue a malha, -convcol é um volume simples.
// ---------- terreno: um arquivo por quadrado de dados/quadrados.json. Topo da grama em y=0, trilhas um cubo abaixo, praça no centro do primeiro
// O desenho é um só, contado do centro do mapa, e cada quadrado é um pedaço dele: a emenda não aparece. As medidas de cada arquivo são contadas do centro do quadrado.
// O arquivo guarda só a forma, com cubos iguais unidos em retângulos. As manchas de cor são feitas em chao_voxel.gdshader
// e o capim, as flores e as pedrinhas vão para o .json ao lado, que enfeites.gd monta quando o jogo abre.
const { lado: LADO, quadrados: QUADRADOS } = JSON.parse(fs.readFileSync(path.join(RAIZ, '../dados/quadrados.json'), 'utf8'));
const META = LADO / 2;
const FUNDO = -18;
const PRACA = CHAO.raio_da_praca;
const ESTRADA = CHAO.meia_largura_da_estrada; // em cubos. PRACA é o raio, e ESTRADA é a meia largura da estrada pavimentada
const trilhaX = x => 55 * Math.sin(x * .0137) + 16 * Math.sin(x * .036 + 1);
const trilhaZ = z => 60 * Math.sin(z * .0112 + 2.6) + 14 * Math.sin(z * .031) - 31;

// distância até a borda da trilha mais próxima, negativa dentro dela
// as curvas atravessam o mapa de quina a quina: são contadas com o mapa virado 45 graus
const ateTrilha = (a, b) => {
	const [x, z] = [(a + b) * Math.SQRT1_2, (b - a) * Math.SQRT1_2];
	const d = (f, p, q) => Math.abs(q - f(p)) / Math.hypot(1, (f(p + 1) - f(p - 1)) / 2);
	return Math.min(d(trilhaX, x, z), d(trilhaZ, z, x)) - 12 - sm(x * .09, 3, z * .09) * 7;
};

const atePraca = (x, z) => Math.hypot(x + .5, z + .5) - PRACA;

// cada estrada de voxel.json vai reta da praça até a beirada do mapa, seja qual for o tamanho dele. Passa por cima das trilhas.
// Norte é para cima na tela, -Z, e leste é para a direita, +X. Em cada rumo, o primeiro número é quanto se está ao lado do meio da estrada, e o segundo, quanto se avançou nela
const aoLeste = x => x + .5;
const aoNorte = z => -z - .5;
const RUMOS = {
	norte: (x, z) => [aoLeste(x), aoNorte(z)],
	sul: (x, z) => [-aoLeste(x), -aoNorte(z)],
	leste: (x, z) => [-aoNorte(z), aoLeste(x)],
	oeste: (x, z) => [aoNorte(z), -aoLeste(x)]
};
// a estrada mais perto: a distância até a beirada, negativa dentro dela, e os dois números do rumo
const naEstrada = (x, z) => CHAO.estradas.map(nome => {
	const [lado, avanco] = RUMOS[nome](x, z);
	return { d: avanco > 0 ? Math.abs(lado) - ESTRADA : 1 / 0, lado, avanco };
}).reduce((a, b) => b.d < a.d ? b : a);

// o cubo onde cai um risco da régua, que se repete a cada tantos metros
const noRisco = (cubo, cada) => {
	const metros = Math.round((cubo + .5) * CUBO_CENARIO / cada) * cada;
	return Math.floor(metros / CUBO_CENARIO + 1e-6) == cubo; // a sobra é do arredondamento: 11 m são 200 cubos justos
};
// a área de teste de voxel.json em que o cubo está, se houver. As medidas dela são em metros
const naArea = (x, z) => CHAO.areas_de_teste.find(a =>
	[[x, a.x], [z, a.z]].every(([c, [de, ate]]) => (c + .5) * CUBO_CENARIO > de && (c + .5) * CUBO_CENARIO < ate));

// tipos de cubo: 0 grama, 1 terra, 2 borda da praça e da estrada, 3 a 6 lajes, 7 vão entre lajes, 8 piso de teste, 9 risco da régua, 10 risco forte
const TONS = CHAO.cores;

function tipo(x, z) {
	const p = atePraca(x, z);
	const { d: e, lado, avanco } = naEstrada(x, z);
	if (p < 0 || e < 0) {
		if (p < 0 ? p > -7 : e > -4)
			return 2;
		const L = 14;
		const C = 9;
		const naPraca = p < 0;
		const a = naPraca ? x : lado;
		const b = naPraca ? z : avanco;
		const vao = naPraca ? 1 : 1.3;
		const f = Math.floor(b / C);
		const u = a + (f & 1 ? L / 2 : 0);
		const c = Math.floor(u / L);
		return u - c * L < vao || b - f * C < vao ? 7 : 3 + (rnd(c, 17, f) * 4 | 0);
	}
	const area = naArea(x, z);
	if (area)
		return [x, z].some(c => noRisco(c, area.risco_forte_a_cada)) ? 10 : [x, z].some(c => noRisco(c, area.risco_a_cada)) ? 9 : 8;
	return ateTrilha(x, z) < 0 ? 1 : 0;
}

const temVizinho = (q, dx, dz) => QUADRADOS.some(o => o.x == q.x + dx && o.z == q.z + dz);

function terreno(q) {
	const T = LADO;
	const H = META;
	const tons = TONS.map(c => rgb(c).map(lin));
	const terra = rgb('#6b4d35').map(lin);
	const tipoEm = (x, z) => tipo(x - H + q.x * T, z - H + q.z * T);
	const mapa = new Int8Array(T * T);
	for (let z = 0; z < T; z++)
		for (let x = 0; x < T; x++)
			mapa[z * T + x] = tipoEm(x, z);
	const novo = () => ({ P: [], N: [], C: [], I: [] });
	const chao = novo();
	const praca = novo();
	const alt = c => c == 1 ? -1 : 0;
	const peca = c => c > 1 ? praca : chao;
	const quad = (g, o, u, v, c) => {
		const n = [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]];
		const l = Math.hypot(...n);
		const b = g.P.length / 3;
		for (const [s, t] of [[0, 0], [1, 0], [1, 1], [0, 1]]) {
			for (let i = 0; i < 3; i++)
				g.P.push(o[i] + u[i] * s + v[i] * t);
			g.N.push(...n.map(e => e / l));
			g.C.push(...c);
		}
		g.I.push(b, b + 1, b + 2, b, b + 2, b + 3);
	};
	const feito = new Uint8Array(T * T);
	for (let z = 0; z < T; z++)
		for (let x = 0; x < T; x++) {
			const i = z * T + x;
			const c = mapa[i];
			if (feito[i])
				continue;
			let w = 1;
			let d = 1;
			while (x + w < T && !feito[i + w] && mapa[i + w] == c)
				w++;
			for (; z + d < T; d++) {
				let ok = true;
				for (let k = 0; k < w && ok; k++) {
					const j = i + d * T + k;
					ok = !feito[j] && mapa[j] == c;
				}
				if (!ok)
					break;
			}
			for (let a = 0; a < d; a++)
				feito.fill(1, i + a * T, i + a * T + w);
			quad(peca(c), [x - H, alt(c), z - H], [0, 0, d], [w, 0, 0], tons[c]);
		}
	// degraus até a trilha e beirada do mapa, também unidos quando seguidos. Onde há vizinho, vale o cubo dele
	const passou = c => c < 0 ? -1 : c >= T ? 1 : 0;
	const em = (x, z) => {
		const [dx, dz] = [passou(x), passou(z)];
		return !dx && !dz ? mapa[z * T + x] : temVizinho(q, dx, dz) ? tipoEm(x, z) : 1;
	};
	for (const [dx, dz] of [[1, 0], [-1, 0], [0, 1], [0, -1]])
		for (let l = 0; l < T; l++) {
			let ini = -1;
			let cor = -1;
			for (let k = 0; k <= T; k++) {
				const x = dx ? l : k;
				const z = dx ? k : l;
				const c = k < T && em(x, z) != 1 && em(x + dx, z + dz) == 1 ? mapa[z * T + x] : -1;
				if (c == cor)
					continue;
				if (cor >= 0) {
					const n = k - ini;
					const X = x => x - H;
					if (dx > 0)
						quad(peca(cor), [X(l + 1), -1, X(k)], [0, 0, -n], [0, 1, 0], tons[cor]);
					else if (dx < 0)
						quad(peca(cor), [X(l), -1, X(ini)], [0, 0, n], [0, 1, 0], tons[cor]);
					else if (dz > 0)
						quad(peca(cor), [X(ini), -1, X(l + 1)], [n, 0, 0], [0, 1, 0], tons[cor]);
					else
						quad(peca(cor), [X(k), -1, X(l)], [-n, 0, 0], [0, 1, 0], tons[cor]);
				}
				ini = k;
				cor = c;
			}
		}
	const h = -1 - FUNDO;
	for (const [dx, dz, o, u] of [[1, 0, [H, FUNDO, H], [0, 0, -T]], [-1, 0, [-H, FUNDO, -H], [0, 0, T]], [0, 1, [-H, FUNDO, H], [T, 0, 0]], [0, -1, [H, FUNDO, -H], [-T, 0, 0]]])
		if (!temVizinho(q, dx, dz))
			quad(chao, o, u, [0, h, 0], terra);
	const no = (nome, mesh) => ({ pos: [0, 0, 0], nome, filhos: [], mesh });
	return { pos: [0, 0, 0], nome: 'raiz', filhos: [no('chao-col', chao), no('praca-col', praca)].filter(n => n.mesh.I.length) }; // longe das estradas não há pavimento
}

const arquivoDo = q => 'cenario/quadrados/' + q.nome;

// A Godot simplificaria e comprimiria o chão, e os cubos sairiam do lugar. Ela completa este arquivo ao importar
function importarSemMudar(q) {
	const p = path.join(RAIZ, arquivoDo(q) + '.glb.import');
	if (!fs.existsSync(p))
		fs.writeFileSync(p, '[remap]\n\nimporter="scene"\ntype="PackedScene"\n\n[params]\n\nmeshes/generate_lods=false\nmeshes/force_disable_compression=true\n');
}

// enfeites sem colisão, 5 bytes cada: x, y, z dentro do bloco, altura e cor
function enfeites(q) {
	const BLOCO = 164;
	const cores = CHAO.cores_dos_enfeites;
	const blocos = new Map();
	let total = 0;
	const [ox, oz] = [q.x * LADO, q.z * LADO];
	const por = (x, y, z, a, c) => {
		const X = x - ox + META;
		const Z = z - oz + META;
		const bx = X / BLOCO | 0;
		const bz = Z / BLOCO | 0;
		const k = bx + ',' + bz;
		if (!blocos.has(k))
			blocos.set(k, { x: bx * BLOCO - META, z: bz * BLOCO - META, d: [] });
		blocos.get(k).d.push(X % BLOCO, y + 1, Z % BLOCO, a, c);
		total++;
	};
	const beira = (dx, dz) => temVizinho(q, dx, dz) ? 0 : 2;
	for (let z = oz - META + beira(0, -1); z < oz + META - beira(0, 1); z++)
		for (let x = ox - META + beira(-1, 0); x < ox + META - beira(1, 0); x++) {
			const r = rnd(x, 11, z);
			if (r >= .1 || Math.min(atePraca(x, z), naEstrada(x, z).d) < 1 || naArea(x, z))
				continue;
			const b = ateTrilha(x, z);
			const t = rnd(x, 23, z);
			if (b < -2) {
				if (r < .006)
					por(x, -1, z, 1, 6 + (t * 2 | 0));
				continue;
			}
			if (b < 0)
				continue;
			const m = sm(x * .07 + 40, 5, z * .07);
			const p = b < 5 ? .09 : m > .6 ? .1 : .008;
			if (r < p) {
				const a = 1 + (t * (m > .6 ? 3 : 2) | 0);
				por(x, 0, z, a, rnd(x, 31, z) * 3 | 0);
				if (a > 1 && rnd(x, 37, z) < .1)
					por(x, a, z, 1, 3 + (sm(x * .03, 9, z * .03) * 3 | 0));
			}
		}
	const j = JSON.stringify({ cubo: CUBO_CENARIO, cores, blocos: [...blocos.values()].map(b => ({ x: b.x, z: b.z, dados: Buffer.from(b.d).toString('base64') })) });
	fs.writeFileSync(path.join(RAIZ, arquivoDo(q) + '.json'), j);
	console.log(arquivoDo(q) + '.json', total, 'enfeites');
}

// ---------- objetos da praça
const pedrinha = s => {
	const c = ['#8f877a', '#837b6f', '#9a9284', '#776f64'];
	return (x, y, z) => {
		const f = Math.floor(y / 4);
		const a = Math.floor((Math.atan2(z, x) / Math.PI * 9 + (f & 1 ? .5 : 0)));
		return y - f * 4 < .9 && y > 1 ? '#665e54' : c[rnd(a, f + s, 3) * 4 | 0];
	};
};

function poco() {
	const pc = pedrinha(5);
	const md = cloth('#7d5a3c', .25);
	const telha = ['#8a4b38', '#7c4232', '#965440'];
	const b = V(1);
	const c = V(1);
	b.fill(-15, 15, 0, 14, -15, 15, (x, y, z) => {
		const r = Math.hypot(x, z);
		return r < 14.5 && (r > 10 || y < 8) ? (r < 10 ? '#35505c' : y > 12 ? '#a39a8a' : pc(x, y, z)) : 0;
	});
	for (const x of [-13, 11])
		c.box(x, 14, -1, 2, 24, 2, md);
	c.box(-11, 29, -1, 22, 2, 2, md).box(-1, 20, 0, 1, 9, 1, '#b59a6a').box(-2, 18, 0, 3, 2, 1, '#57504b');
	c.fill(-18, 18, 33, 47, -14, 14, (x, y, z) => {
		const topo = 46 - Math.floor(Math.abs(z)) * .85;
		return y < topo && y > topo - 2.2 ? telha[rnd(Math.floor(x / 4), Math.floor(Math.abs(z) / 3), 8) * 3 | 0] : 0;
	});
	const no = (nome, v) => ({ pos: [0, 0, 0], nome, filhos: [], mesh: mesh(v) });
	return { pos: [0, 0, 0], nome: 'raiz', filhos: [no('poco', b), no('telhado', c)] };
}

// Objetos com interação têm a colisão na cena da Godot, em cenas/objetos: aqui vai só o visual.
// Banco de dois lugares. Assento a 8 cubos (0,44 m), medida padrão de todo lugar de sentar
function banco() {
	const v = V(1);
	const ferro = (x, y, z) => rnd(x, y, z) < .25 ? '#453a33' : '#3b312b';
	const tab = s => {
		const c = cloth(['#99704a', '#8d6542', '#a27a52', '#936b47'][s], .2);
		return (x, y, z) => c(x * .5 + s * 9, y * 3, z * 3);
	};
	for (const x of [-16, -1, 14]) {
		const w = 2;
		v.box(x, 0, 2, w, 7, 2, ferro).box(x, 0, -5, w, 7, 2, ferro).box(x, 5, -5, w, 2, 9, ferro);
		if (x != -1)
			v.box(x, 7, -6, w, 11, 2, ferro).box(x, 11, -5, w, 1, 9, ferro).box(x, 7, 3, w, 4, 1, ferro).box(x, 12, -4, w, 1, 8, tab(1));
	}
	for (const [i, z] of [[0, 2], [1, -1], [2, -4]])
		v.box(-17, 7, z, 34, 1, i ? 2 : 3, tab(i)); // três tábuas do assento, com fresta
	v.box(-17, 10, -5, 34, 3, 1, tab(3)).box(-17, 14, -5, 34, 3, 1, tab(0)); // duas tábuas do encosto
	return { pos: [0, 0, 0], nome: 'raiz', filhos: [{ pos: [0, 0, 0], nome: 'banco', filhos: [], mesh: mesh(v) }] };
}

// Tapete que marca um lugar: 40 x 40 cubos, quase sem altura. Cinza, porque a cor vem do jogo
function tapete() {
	const g = { P: [], N: [], C: [], I: [] };
	const H = 20;
	const alto = .35;
	const quad = (o, u, v, n, c) => {
		const b = g.P.length / 3;
		for (const [s, t] of [[0, 0], [1, 0], [1, 1], [0, 1]]) {
			for (let i = 0; i < 3; i++)
				g.P.push(o[i] + u[i] * s + v[i] * t);
			g.N.push(...n);
			g.C.push(c, c, c);
		}
		g.I.push(b, b + 1, b + 2, b, b + 2, b + 3);
	};
	for (let x = -H; x < H; x++)
		for (let z = -H; z < H; z++) {
			const d = Math.max(Math.abs(x + .5), Math.abs(z + .5));
			const trama = d > 18 ? .6 : d > 16 ? 1.2 : d > 15 ? .6 : ((x + z) & 3) == 0 ? .86 : 1;
			quad([x, alto, z], [0, 0, 1], [1, 0, 0], [0, 1, 0], trama * (.94 + rnd(x, 3, z) * .12) * .8);
		}
	for (const [o, u, n] of [[[-H, 0, H], [2 * H, 0, 0], [0, 0, 1]], [[H, 0, -H], [-2 * H, 0, 0], [0, 0, -1]], [[H, 0, H], [0, 0, -2 * H], [1, 0, 0]], [[-H, 0, -H], [0, 0, 2 * H], [-1, 0, 0]]])
		quad(o, u, [0, alto, 0], n, .45);
	return { pos: [0, 0, 0], nome: 'raiz', filhos: [{ pos: [0, 0, 0], nome: 'tapete', filhos: [], mesh: g }] };
}

// Caixa grande, para duas pessoas ou mais: tábuas, cantoneiras e uma alça de corda em cada lado
function caixaGrande() {
	const v = V(1);
	const R = 19;
	const A = 27;
	const md = cloth('#8f683f', .22);
	const pe = '#4f3a28';
	const ferro = '#5b534c';
	v.box(-R, 0, -R, 2 * R, A, 2 * R, (x, y, z) => {
		const b = [x + R, y, z + R].map((a, i) => Math.min(a, (i == 1 ? A : 2 * R) - a));
		const n = b.filter(a => a < 3).length;
		if (b.filter(a => a < 4.5).length == 3 && n > 1)
			return ferro;
		if (n > 1)
			return pe;
		const face = b.indexOf(Math.min(...b));
		const lado = face == 0 ? z : x;
		if (face != 1 && Math.abs(Math.abs(lado) / R - (y / A)) < .07)
			return pe;
		return Math.abs(y % 5.4 - .4) < .5 && face != 1 ? '#6f4f30' : md(x, y * 2, z);
	});
	for (let k = 0; k <= 20; k++) {
		const g = Math.PI * k / 20;
		const x = Math.round(Math.cos(g) * 6 - .5);
		const y = Math.round(17 - Math.sin(g) * 4);
		for (const e of [0, 1])
			for (const [a, b] of [[x, R + e], [x, -R - 1 - e]]) {
				v.put(a, y, b, '#c2a877');
				v.put(b, y, a, '#b59a6a');
			}
	}
	return { pos: [0, 0, 0], nome: 'caixa_grande', filhos: [], mesh: mesh(v) };
}

// Balde de madeira, na escala do que se carrega. A água é um nó à parte, que o jogo mostra ou esconde
function balde() {
	const v = V(1);
	const agua = V(1);
	const md = cloth('#96704c', .25);
	v.fill(-7, 7, 0, 11, -7, 7, (x, y, z) => {
		const r = Math.hypot(x, z);
		const R = 4.6 + y * .1;
		if (r > R || (r < R - 1.3 && y > 1))
			return 0;
		return y > 2 && y < 3.1 || y > 8 && y < 9.1 ? '#57504b' : md(Math.round(Math.atan2(z, x) * 3) * 3, y * .4, 0);
	});
	for (let k = 0; k <= 24; k++) {
		const g = Math.PI * k / 24;
		v.put(Math.round(Math.cos(g) * 5.4 - .5), Math.round(10 + Math.sin(g) * 5), 0, '#4a423d');
	}
	agua.fill(-7, 7, 7, 8, -7, 7, (x, y, z) => Math.hypot(x, z) < 4 ? (rnd(x, y, z) < .2 ? '#6f9db0' : '#5a8a9f') : 0);
	const no = (nome, v) => ({ pos: [0, 0, 0], nome, filhos: [], mesh: mesh(v) });
	return { pos: [0, 0, 0], nome: 'raiz', filhos: [no('balde', v), no('agua', agua)] };
}

// pedra: volume arredondado com relevo. As medidas são metade da largura, altura e metade da profundidade
function pedra(rx, ry, rz, semente) {
	const s = semente * 31;
	const cinza = ['#857f78', '#78736e', '#938c82', '#6c6865'];
	const musgo = ['#66743c', '#5c6a38'];
	const v = V(1).fill(-rx - 3, rx + 3, -3, ry + 3, -rz - 3, rz + 3, (x, y, z) => {
		const r = Math.abs(x / rx) ** 2.6 + Math.abs(Math.max(0, y) / ry) ** 2.6 + Math.abs(z / rz) ** 2.6;
		const n = sm(x * .16 + s, y * .16, z * .16) * .75 + sm(x * .4, y * .4 + s, z * .4) * .2;
		if (r > 1.25 - n)
			return 0;
		const m = sm(x * .13, s, z * .13) * .6 + y / ry * .5;
		return m > .78 ? musgo[rnd(x, y, z) * 2 | 0] : cinza[sm(x * .22, y * .5 + s, z * .22) * 4 | 0];
	});
	return { pos: [0, 0, 0], nome: 'raiz', filhos: [{ pos: [0, 0, 0], nome: 'pedra-convcol', filhos: [], mesh: mesh(v) }] };
}

// Casinha de 4,6 x 3,6 m, com a porta na frente. Por dentro é maciça: só existe o que se vê.
function casinha() {
	const v = V(1);
	const cp = ['#8f877a', '#837b6f', '#9a9284', '#776f64'];
	const pc = (x, y, z) => {
		const f = Math.floor(y / 4.5);
		const p = Math.abs(Math.abs(z) - 33) < 3 ? x : z;
		const a = (p + f * 3.7 + 200) / 7;
		return y - f * 4.5 < .9 && y > 1 || a % 1 < .13 ? '#665e54' : cp[rnd(Math.floor(a), f, 3) * 4 | 0];
	};
	const md = cloth('#7d5a3c', .25);
	const porta = cloth('#6a4a33', .2);
	const telha = ['#8a4b38', '#7c4232', '#965440'];
	const X = 42;
	const Z = 33;
	const H = 48;
	const reboco = (x, y, z) => ['#a3957c', '#9b8d75', '#aa9c83'][sm(x * .12, y * .12, z * .12) * 3 | 0];
	const ponta = z => H + 38 - Math.abs(z) * 1.02; // altura do telhado em cada ponto
	v.fill(-X, X, 0, H + 40, -Z, Z, (x, y, z) => y > ponta(z) ? 0 : y < 9 ? pc(x, y, z) : reboco(x, y, z));
	for (const z of [-Z - 1, Z - 1]) {
		for (const x of [-X, -15, 11, X - 4])
			v.box(x, 9, z, 4, H - 9, 2, md);
		for (const y of [9, H - 5])
			v.box(-X, y, z, 2 * X, 4, 2, md);
	}
	for (const x of [-X - 1, X - 1]) {
		for (const z of [-Z, -2, Z - 4])
			v.fill(x, x + 2, 9, H + 40, z, z + 4, (a, y, b) => y < ponta(b) - 2 ? md(a, y, b) : 0);
		for (const y of [9, H - 5])
			v.box(x, y, -Z, 2, 4, 2 * Z, md);
	}
	v.box(-11, 0, Z, 22, 42, 2, md).box(-9, 0, Z - 1, 18, 40, 2, (x, y, z) => Math.abs((x + 9) % 4.5) < 1 ? '#4b3426' : y > 30 && y < 33 || y > 7 && y < 10 ? '#3f3833' : porta(x * 3, y * .4, z)).box(5, 19, Z + 1, 2, 2, 1, '#a08a5a').box(-13, 0, Z, 26, 2, 7, pc);
	const janela = (x, y) => {
		v.box(x - 9, y - 1, Z, 18, 17, 2, md).box(x - 7, y + 1, Z - 1, 14, 13, 3, (a, b) => Math.abs(a - x) < 1 || Math.abs(b - y - 7.5) < 1 ? '#5d432e' : '#2f3a40').box(x - 10, y - 3, Z, 20, 2, 4, md);
		for (const s of [x - 15, x + 9])
			v.box(s, y, Z, 6, 15, 2, porta);
	};
	janela(-28, 20);
	janela(28, 20);
	v.fill(-X - 6, X + 6, H - 8, H + 44, -Z - 8, Z + 8, (x, y, z) => {
		const fiada = Math.floor(Math.abs(z) / 4);
		const topo = H + 41 - fiada * 4.08 - (Math.abs(z) % 4) * .5;
		return y < topo && y > topo - 4 ? x < -X - 4 || x > X + 4 ? md(x, y, z) : telha[rnd(Math.floor((x + fiada % 2 * 3) / 6), fiada, z > 0 ? 1 : 2) * 3 | 0] : 0;
	});
	v.box(22, H + 20, -18, 13, 24, 13, (x, y, z) => y > H + 41 ? '#57504b' : pc(x, y, z));
	return { pos: [0, 0, 0], nome: 'raiz', filhos: [{ pos: [0, 0, 0], nome: 'casinha', filhos: [], mesh: mesh(v) }] };
}

// Mesa de 1,5 x 0,8 m, com 0,77 m de altura
function mesa() {
	const v = V(1);
	const md = cloth('#7d5a3c', .25);
	for (const x of [-12, 9])
		for (const z of [-6, 3])
			v.box(x, 0, z, 3, 12, 3, md);
	for (const z of [-5, 4])
		v.box(-10, 8, z, 20, 3, 1, md);
	for (const x of [-11, 10])
		v.box(x, 3, -4, 1, 2, 8, md);
	for (let i = 0; i < 4; i++) {
		const c = cloth(['#99704a', '#8d6542', '#a27a52', '#936b47'][i], .2);
		v.box(-14, 12, -8 + i * 4, 28, 2, 4, (x, y, z) => c(x * .5 + i * 9, y * 3, z * 3));
	}
	return { pos: [0, 0, 0], nome: 'raiz', filhos: [{ pos: [0, 0, 0], nome: 'mesa', filhos: [], mesh: mesh(v) }] };
}

// o que tem "chao" foi feito à mão
for (const q of QUADRADOS.filter(q => !q.chao)) {
	glb(arquivoDo(q) + '.glb', terreno(q), CUBO_CENARIO);
	importarSemMudar(q);
	enfeites(q);
}
glb('cenario/casinha_voxel.glb', casinha(), CUBO_CENARIO);
glb('cenario/mesa_voxel.glb', mesa(), CUBO_CENARIO);
glb('cenario/poco.glb', poco(), CUBO_CENARIO);
glb('cenario/banco.glb', banco(), CUBO_CENARIO);
glb('cenario/pedra_1.glb', pedra(17, 19, 14, 1), CUBO_CENARIO);
glb('cenario/pedra_2.glb', pedra(24, 15, 17, 2), CUBO_CENARIO);
glb('cenario/pedra_3.glb', pedra(13, 27, 12, 3), CUBO_CENARIO);
glb('objetos/balde.glb', balde(), CUBO);
glb('cenario/tapete.glb', tapete(), CUBO_CENARIO);
glb('objetos/caixa_grande.glb', caixaGrande(), CUBO);
