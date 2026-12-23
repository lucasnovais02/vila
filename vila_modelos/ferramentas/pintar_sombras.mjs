// Pinta no modelo a sombra que ele faz em si mesmo: axila, entre as pernas, embaixo do busto. É usado pelo preparar_modelo.mjs.
// Sem ela, na sombra do jogo, a mão e a barriga ficam da mesma cor e se misturam.
// O modelo é olhado de muitos lados. Quanto menos lados enxergam um ponto, mais escuro ele fica.
import fs from 'node:fs';
import path from 'node:path';
import { emPng } from './abrir_pessoa.mjs';
import { ler } from './animacoes_prontas.mjs';
import { preencher, trocarImagem } from './pintar_com_desenho.mjs';
import { abrir } from './png.mjs';

const LADOS = 96;
const TELA = 420; // pontos de cada olhada
const FOLGA = .006; // partes da altura que um ponto pode estar atrás sem contar como coberto
const TOM = [.75, 1, .95]; // quanto cada cor escurece: o vermelho menos, para a sombra da pele ficar quente
const LIMITES = [.25, .8]; // parte dos lados que enxergam: abaixo do primeiro é sombra cheia, acima do segundo não há sombra

const vezes = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
const unir = v => v.map(x => x / Math.hypot(...v));

// direções espalhadas por igual em volta
const direcoes = [...Array(LADOS)].map((_, i) => {
	const y = 1 - 2 * (i + .5) / LADOS;
	const r = Math.sqrt(1 - y * y);
	const a = i * Math.PI * (3 - Math.sqrt(5));
	return [r * Math.cos(a), y, r * Math.sin(a)];
});

// Quanto cada ponto da malha fica escondido pelo resto do corpo, de 0 a 1
export function escondidos(J, dados) {
	const { attributes: A, indices } = J.meshes[0].primitives[0];
	const tres = v => [...Array(v.length / 3)].map((_, i) => v.slice(i * 3, i * 3 + 3));
	const P = tres(dados(A.POSITION));
	const N = tres(dados(A.NORMAL));
	const I = dados(indices);
	const visto = new Float64Array(P.length);
	const total = new Float64Array(P.length);
	for (const d of direcoes) {
		const x = unir(Math.abs(d[1]) > .9 ? [0, d[2], -d[1]] : [d[2], 0, -d[0]]);
		const y = [d[1] * x[2] - d[2] * x[1], d[2] * x[0] - d[0] * x[2], d[0] * x[1] - d[1] * x[0]];
		const tela = P.map(p => {
			const q = [p[0], p[1] - .5, p[2]];
			return [(vezes(q, x) * .85 + .5) * TELA, (vezes(q, y) * .85 + .5) * TELA, vezes(q, d)];
		});
		const perto = new Float32Array(TELA * TELA).fill(-9);
		for (let i = 0; i < I.length; i += 3) {
			const v = [tela[I[i]], tela[I[i + 1]], tela[I[i + 2]]];
			preencher(v, TELA, TELA, (k, u) => perto[k] = Math.max(perto[k], v[0][2] * u[0] + v[1][2] * u[1] + v[2][2] * u[2]));
		}
		P.forEach((_, i) => {
			const c = vezes(N[i], d);
			if (c <= .05)
				return;
			// a luz do céu conta mais que a do chão
			const peso = c * (.65 + .35 * d[1]);
			total[i] += peso;
			const k = Math.floor(tela[i][1]) * TELA + Math.floor(tela[i][0]);
			if (perto[k] < tela[i][2] + FOLGA + .012 * (1 - c))
				visto[i] += peso;
		});
	}
	const sombra = P.map((_, i) => {
		const t = Math.min(1, Math.max(0, (visto[i] / (total[i] || 1) - LIMITES[0]) / (LIMITES[1] - LIMITES[0])));
		return 1 - t * t * (3 - 2 * t);
	});
	// pontos no mesmo lugar ficam iguais, e cada um se mistura com os vizinhos, para a sombra ser macia
	const lugar = new Map();
	const dono = P.map(p => {
		const k = p.map(v => v.toFixed(4)).join();
		if (!lugar.has(k))
			lugar.set(k, lugar.size);
		return lugar.get(k);
	});
	let macia = new Float64Array(lugar.size);
	const quantos = new Float64Array(lugar.size);
	dono.forEach((k, i) => {
		macia[k] += sombra[i];
		quantos[k]++;
	});
	macia = macia.map((v, k) => v / quantos[k]);
	const viz = macia.reduce((r, _, k) => (r[k] = new Set(), r), []);
	for (let i = 0; i < I.length; i += 3)
		for (const [a, b] of [[0, 1], [1, 2], [2, 0]]) {
			viz[dono[I[i + a]]].add(dono[I[i + b]]);
			viz[dono[I[i + b]]].add(dono[I[i + a]]);
		}
	for (let r = 0; r < 3; r++)
		macia = macia.map((v, k) => viz[k].size ? v * .5 + [...viz[k]].reduce((s, q) => s + macia[q], 0) / viz[k].size * .5 : v);
	return P.map((_, i) => macia[dono[i]]);
}

// Troca a pintura do arquivo, no próprio lugar. Só usar em cópia nossa. forca: de 0 a 1
export function pintarSombras(arq, forca, nome) {
	const { j: J, dados } = ler(arq);
	const { attributes: A, indices } = J.meshes[0].primitives[0];
	const [T, I] = [A.TEXCOORD_0, indices].map(dados);
	const sombra = escondidos(J, dados);
	const bruto = fs.readFileSync(arq);
	const v = J.bufferViews[J.images[0].bufferView];
	const ini = 28 + bruto.readUInt32LE(12) + (v.byteOffset ?? 0);
	const imagem = abrir(emPng(bruto.subarray(ini, ini + v.byteLength), path.basename(nome, '.glb') + '_sombras'));
	const feito = new Uint8Array(imagem.w * imagem.h);
	for (let i = 0; i < I.length; i += 3) {
		const k = [I[i], I[i + 1], I[i + 2]];
		preencher(k.map(a => [T[a * 2] * imagem.w, T[a * 2 + 1] * imagem.h]), imagem.w, imagem.h, (o, u) => {
			if (feito[o])
				return;
			feito[o] = 1;
			const s = k.reduce((r, a, j) => r + sombra[a] * u[j], 0) * forca;
			for (let c = 0; c < 3; c++)
				imagem.rgb[o * 3 + c] *= 1 - s * TOM[c];
		});
	}
	trocarImagem(arq, J, imagem);
}
