// Tira o chapéu de um modelo em que ele faz parte do corpo. O chapéu vira um objeto, e a cabeça, que é oca embaixo dele, ganha cabelo.
// É usado pelo fazer_pecas.mjs. Os recortes da imagem com mais palha e fita do que outra coisa são o chapéu.
import path from 'node:path';
import { RAIZ, tabela } from './tabelas.mjs';
import { gravar } from './glb.mjs';
import { abrir } from './png.mjs';
// Onde o chapéu assenta, e o osso da cabeça, na escala do modelo. PADRAO é quanto aumentar para o tamanho que serve em todos
const ASSENTO = [0, .885, 0];
const PADRAO = 1.87;
const CHAPEUS = tabela('chapeus');
const lin = c => {
	c /= 255;
	return c <= .04045 ? c / 12.92 : ((c + .055) / 1.055) ** 2.4;
};

const palha = ([r, g, b]) => r > 105 && g > r * .6 && b < g * .62;
const fita = ([r, g, b]) => b >= r && b < 110;

function malha(P, N, C, nome) {
	const B = [];
	const J = { accessors: [], bufferViews: [] };
	let fim = 0;
	for (const v of [P, N, C]) {
		const b = Buffer.from(new Float32Array(v.flat()).buffer);
		J.bufferViews.push({ buffer: 0, byteOffset: fim, byteLength: b.length, target: 34962 });
		fim += b.length;
		B.push(b);
		const f = v.map(p => p.map(Math.fround));
		J.accessors.push({ bufferView: J.bufferViews.length - 1, componentType: 5126, count: v.length, type: 'VEC3', min: [0, 1, 2].map(k => f.reduce((a, p) => Math.min(a, p[k]), 1 / 0)), max: [0, 1, 2].map(k => f.reduce((a, p) => Math.max(a, p[k]), -1 / 0)) });
	}
	return { J, B, nome };
}

const normal = ([a, b, c]) => {
	const e = b.map((v, k) => v - a[k]);
	const f = c.map((v, k) => v - a[k]);
	const n = [e[1] * f[2] - e[2] * f[1], e[2] * f[0] - e[0] * f[2], e[0] * f[1] - e[1] * f[0]];
	const t = Math.hypot(...n) || 1;
	return n.map(v => v / t);
};

// M: o modelo lido. objeto: uma linha de tabelas/chapeus.json. Devolve os triângulos que ficam, o ponto da cabeça e a malha do cabelo, na escala do modelo
export function separarChapeu(M, bin, objeto) {
	const { cabelo, cabeca } = CHAPEUS[objeto];
	const J = M.j;
	const pr = J.meshes[0].primitives[0];
	const P = M.dados(pr.attributes.POSITION);
	const T = M.dados(pr.attributes.TEXCOORD_0);
	const I = M.dados(pr.indices);
	const bv = J.bufferViews[J.images[0].bufferView];
	const { w, h, rgb } = abrir(bin.subarray(bv.byteOffset ?? 0, (bv.byteOffset ?? 0) + bv.byteLength));
	const cor = (u, v) => {
		const k = (Math.min(h - 1, Math.max(0, v * h | 0)) * w + Math.min(w - 1, Math.max(0, u * w | 0))) * 3;
		return [rgb[k], rgb[k + 1], rgb[k + 2]];
	};
	const ponto = (a, k, v) => v.slice(a * k, a * k + k);
	const grupo = [...Array(P.length / 3).keys()];
	const dono = x => {
		while (grupo[x] != x)
			x = grupo[x] = grupo[grupo[x]];
		return x;
	};
	for (let i = 0; i < I.length; i += 3) {
		grupo[dono(I[i])] = dono(I[i + 1]);
		grupo[dono(I[i])] = dono(I[i + 2]);
	}
	const conta = {};
	for (let i = 0; i < I.length; i += 3) {
		const v = [I[i], I[i + 1], I[i + 2]];
		const y = v.reduce((s, a) => s + P[a * 3 + 1], 0) / 3;
		const q = conta[dono(v[0])] ??= [0, 0];
		if (y < .8)
			q[0] += 9;
		const c = cor(...[0, 1].map(k => v.reduce((s, a) => s + T[a * 2 + k], 0) / 3));
		q[0]++;
		if (palha(c) || fita(c))
			q[1]++;
	}
	const eChapeu = a => conta[a][1] / conta[a][0] > .6;
	const osso = M.no.Head.P;
	const assento = ASSENTO.map((v, k) => osso[k] + (v - osso[k]) * cabeca);
	const ficam = [];
	const p = [];
	const n = [];
	const c = [];
	for (let i = 0; i < I.length; i += 3) {
		const v = [I[i], I[i + 1], I[i + 2]];
		if (!eChapeu(dono(v[0]))) {
			// o que fica acima da linha do chapéu sai também: o cabelo novo cobre, e ali há retalhos de palha
			const y = v.reduce((s, a) => s + P[a * 3 + 1], 0) / 3;
			if (y < assento[1] - .014 * cabeca)
				ficam.push(...v);
			continue;
		}
		// cada triângulo tem a sua cor, sem precisar da imagem. Onde a cor muda, como na borda da fita, ele vira quatro
		const X = v.map(a => ponto(a, 3, P).map((x, k) => (x - assento[k]) / cabeca * PADRAO));
		const U = v.map(a => ponto(a, 2, T));
		const m = (a, b) => a.map((x, k) => (x + b[k]) / 2);
		const E = [m(X[0], X[1]), m(X[1], X[2]), m(X[2], X[0])];
		const F = [m(U[0], U[1]), m(U[1], U[2]), m(U[2], U[0])];
		const partes = [[[X[0], E[0], E[2]], [U[0], F[0], F[2]]], [[E[0], X[1], E[1]], [F[0], U[1], F[1]]], [[E[2], E[1], X[2]], [F[2], F[1], U[2]]], [E, F]];
		const tons = partes.map(([, b]) => cor(...[0, 1].map(k => (b[0][k] + b[1][k] + b[2][k]) / 3)));
		const igual = tons.every(q => q.every((x, k) => Math.abs(x - tons[3][k]) < 26));
		for (const [i, [a]] of (igual ? [[3, [X]]] : partes.entries())) {
			const q = tons[i].map(lin);
			const z = normal(a);
			for (const x of a) {
				p.push(x);
				n.push(z);
				c.push(q);
			}
		}
	}
	const { J: H, B } = malha(p, n, c);
	gravar(path.join(RAIZ, `vila_modelos/objetos/${objeto}.glb`), { asset: { version: '2.0', generator: 'separar_chapeu.mjs' }, scene: 0, scenes: [{ nodes: [0] }], nodes: [{ name: objeto, mesh: 0 }], meshes: [{ name: objeto, primitives: [{ attributes: { POSITION: 0, NORMAL: 1, COLOR_0: 2 }, material: 0 }] }], materials: [{ name: 'palha', doubleSided: true, pbrMetallicRoughness: { metallicFactor: 0, roughnessFactor: 1 } }], ...H }, B);
	return { ficam, assento, tamanho: cabeca / PADRAO, cabelo: topo(cabelo, osso, cabeca) };
}

// O alto da cabeça: mechas chapadas que descem de um redemoinho, com a ponta por cima do cabelo que já existe
function topo(cor, osso, cabeca) {
	let s = 77;
	const ao = () => (s = (s * 16807) % 2147483647) / 2147483647;
	const P = [];
	const N = [];
	const C = [];
	const L = 20;
	const A = 8;
	const centro = [0, .872, -.012];
	const R = [.094, .094, .104];
	const linha = [];
	for (let a = 0; a <= A; a++) {
		const f = a / A;
		const g = f * 1.62;
		linha.push([...Array(L)].map((_, l) => {
			const t = (l + (a % 2) * .5 + f * .8) / L * 2 * Math.PI;
			const q = a == A ? (l % 2 ? 1.03 : 1.1) : 1 + (ao() - .5) * .07;
			const baixa = a == A ? (l % 2 ? .012 : -.018) * 1 : 0;
			return [centro[0] + Math.sin(t) * Math.sin(g) * R[0] * q, centro[1] + Math.cos(g) * R[1] * (a ? 1 : .97) + baixa, centro[2] + .012 * (1 - f) * -1 + Math.cos(t) * Math.sin(g) * R[2] * q];
		}));
	}
	const poe = v => {
		v = v.map(x => x.map((y, k) => osso[k] + (y - osso[k]) * cabeca));
		let n = normal(v);
		const m = [0, 1, 2].map(k => (v[0][k] + v[1][k] + v[2][k]) / 3 - osso[k] - (centro[k] - osso[k]) * cabeca);
		if (n.reduce((r, x, k) => r + x * m[k], 0) < 0) {
			v = [v[0], v[2], v[1]];
			n = n.map(x => -x);
		}
		const q = .82 + ao() * .4;
		for (const x of v) {
			P.push(x);
			N.push(n);
			C.push(cor.map(y => lin(Math.min(255, y * q))));
		}
	};
	for (let a = 0; a < A; a++)
		for (let l = 0; l < L; l++) {
			const m = (l + 1) % L;
			const k = a % 2;
			poe(k ? [linha[a][l], linha[a][m], linha[a + 1][m]] : [linha[a][l], linha[a][m], linha[a + 1][l]]);
			poe(k ? [linha[a][l], linha[a + 1][m], linha[a + 1][l]] : [linha[a][m], linha[a + 1][m], linha[a + 1][l]]);
		}
	return { P, N, C };
}

