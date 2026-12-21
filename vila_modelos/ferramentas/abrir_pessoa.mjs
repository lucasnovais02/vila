// Lê um modelo da biblioteca e descobre o que é cada parte dele: cabelo, pele, tecidos, chapéu e onde cortar o pescoço.
// É usado pelo cortar_pecas.mjs e pelo fazer_pecas.mjs. O que muda de um modelo para outro está em tabelas/modelos.json.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { BIBLIOTECA, tabela } from './tabelas.mjs';
import { ler } from './animacoes_prontas.mjs';
import { abrir } from './png.mjs';
import { converter } from './godot.mjs';
import { separarChapeu } from './separar_chapeu.mjs';

const CORPOS = tabela('corpos');
export const MODELOS = tabela('modelos');

const mediana = v => [0, 1, 2].map(k => v.map(c => c[k]).sort((a, b) => a - b)[v.length >> 1]);
const soma = c => c[0] + c[1] + c[2] || 1;

// duas cores são do mesmo material se a proporção entre vermelho, verde e azul é parecida, mesmo na sombra
export const parecida = (a, b, tom, luz) => Math.abs(a[0] / soma(a) - b[0] / soma(b)) < tom && Math.abs(a[2] / soma(a) - b[2] / soma(b)) < tom && soma(a) / soma(b) > 1 / luz && soma(a) / soma(b) < luz;
export const brilho = c => {
	const l = c.map(v => (v /= 255) <= .04045 ? v / 12.92 : ((v + .055) / 1.055) ** 2.4);
	return .2126 * l[0] + .7152 * l[1] + .0722 * l[2];
};

// ossos que só alguns têm viram o osso em que estão presos
const A_MAIS = { Tail: 'Hips', TailTip: 'Hips' };

// metade dos modelos guarda a imagem em .jpg
export function emPng(b, nome) {
	if (b[0] != 0xFF)
		return b;
	const jpg = path.join(os.tmpdir(), 'vila_' + nome + '.jpg');
	if (!fs.existsSync(jpg) || fs.statSync(jpg).size != b.length)
		fs.writeFileSync(jpg, b);
	return fs.readFileSync(converter(jpg, nome + '.png'));
}

// Devolve o modelo com os triângulos marcados: "fio" é cabelo, "cor" é o que pode ser tingido, e "corte" é o pescoço
export function abrirModelo(nome) {
	const linha = MODELOS[nome];
	if (!linha)
		throw Error(nome + ' não está em modelos.json');
	const arq = path.join(BIBLIOTECA, linha.arquivo);
	const m = ler(arq);
	const A = m.j.meshes[0].primitives[0].attributes;
	const em = (k, n) => {
		const v = m.dados(A[k]);
		return [...Array(v.length / n)].map((_, i) => v.slice(i * n, i * n + n));
	};
	const b = fs.readFileSync(arq);
	const bin = b.subarray(28 + b.readUInt32LE(12));
	const bv = m.j.bufferViews[m.j.images[0].bufferView];
	const img = abrir(emPng(bin.subarray(bv.byteOffset ?? 0, (bv.byteOffset ?? 0) + bv.byteLength), path.basename(arq, '.glb')));
	const ossos = m.j.skins[0].joints.map(i => A_MAIS[m.j.nodes[i].name] ?? m.j.nodes[i].name);
	const M = { nome, linha, tipo: CORPOS[linha.corpo], m, img, ossos, P: em('POSITION', 3), N: em('NORMAL', 3), T: em('TEXCOORD_0', 2), Jo: em('JOINTS_0', 4), W: em('WEIGHTS_0', 4), I: m.dados(m.j.meshes[0].primitives[0].indices) };
	M.cor = (u, v) => {
		const k = (Math.min(img.h - 1, Math.max(0, v * img.h | 0)) * img.w + Math.min(img.w - 1, Math.max(0, u * img.w | 0))) * 3;
		return [img.rgb[k], img.rgb[k + 1], img.rgb[k + 2]];
	};
	M.peso = (i, re) => M.W[i].reduce((s, w, k) => s + (re.test(ossos[M.Jo[i][k]]) ? w : 0), 0);
	M.tri = [];
	for (let i = 0; i < M.I.length; i += 3) {
		const v = [M.I[i], M.I[i + 1], M.I[i + 2]];
		M.tri.push({ v, c: M.cor(...[0, 1].map(k => v.reduce((s, a) => s + M.T[a][k], 0) / 3)), y: v.reduce((s, a) => s + M.P[a][1], 0) / 3, cab: v.reduce((s, a) => s + M.peso(a, /^Head/), 0) / 3 });
	}
	if (linha.chapeu) {
		const s = separarChapeu(m, bin, linha.chapeu);
		const fica = new Set();
		for (let i = 0; i < s.ficam.length; i += 3)
			fica.add(s.ficam.slice(i, i + 3).join());
		M.tri = M.tri.filter(t => fica.has(t.v.join()));
		M.chapeu = s;
	}
	const H = m.no.Head.P;
	M.fios = linha.cabelos.map(c => [c.cor, c.desce_ate, c.sombra]);
	const eFio = (c, y) => M.fios.some(([cor, ate, luz]) => y > ate && parecida(c, cor, luz > 2 ? .12 : .055, luz));
	const rosto = M.tri.filter(t => t.cab > .8 && t.v.every(a => M.N[a][2] > .5 && Math.abs(M.P[a][0]) < .035) && t.y > H[1] - .01 && t.y < H[1] + .05 && !eFio(t.c, t.y));
	M.pele = linha.pele ?? mediana(rosto.map(t => t.c));
	// a imagem é feita de recortes. Um recorte é cabelo se a maior parte dele for, e aí vai inteiro
	const g = [...Array(M.P.length).keys()];
	const dono = x => {
		while (g[x] != x)
			x = g[x] = g[g[x]];
		return x;
	};
	for (const { v } of M.tri) {
		g[dono(v[0])] = dono(v[1]);
		g[dono(v[0])] = dono(v[2]);
	}
	const conta = {};
	for (const t of M.tri) {
		t.r = dono(t.v[0]);
		const q = conta[t.r] ??= [0, 0];
		q[0]++;
		if (eFio(t.c, t.y))
			q[1]++;
	}
	for (const t of M.tri) {
		const q = conta[t.r];
		const f = q[1] / q[0];
		t.fio = f > .6 || f > .25 && t.cab > .3 && eFio(t.c, t.y);
	}
	// o pescoço é o corte de pele mais estreito entre o peito e o queixo
	let melhor = null;
	// em uma cabeça sozinha a malha acaba logo abaixo, e a ponta aberta parece um pescoço fino
	const embaixo = linha.so_cabeca ? M.P.reduce((r, p) => Math.min(r, p[1]), 1) + .03 : 0;
	for (let y = Math.max(embaixo, m.no.Neck.P[1] - .02); y < H[1] + .02; y += .002) {
		const x = [];
		const z = [];
		for (const t of M.tri)
			if (!t.fio && parecida(t.c, M.pele, .06, 3))
				for (const [a, b] of [[0, 1], [1, 2], [2, 0]]) {
					const p = M.P[t.v[a]];
					const q = M.P[t.v[b]];
					if ((p[1] - y) * (q[1] - y) < 0) {
						const s = (y - p[1]) / (q[1] - p[1]);
						const px = p[0] + (q[0] - p[0]) * s;
						if (Math.abs(px) < .07) {
							x.push(px);
							z.push(p[2] + (q[2] - p[2]) * s);
						}
					}
				}
		if (x.length < 8)
			continue;
		const l = Math.max(...x) - Math.min(...x);
		const f = Math.max(...z) - Math.min(...z);
		if (l < .03 || f < .03)
			continue;
		if (!melhor || l + f < melhor.l + melhor.f)
			melhor = { y, l, f, x: (Math.max(...x) + Math.min(...x)) / 2, z: (Math.max(...z) + Math.min(...z)) / 2 };
	}
	M.corte = melhor;
	// o que pode mudar de cor: 0 é o cabelo, e 1 e 2 são os dois primeiros tecidos da tabela
	const tinge = [[], [], []];
	for (const t of M.tri) {
		if (t.fio && parecida(t.c, M.fios[0][0], .12, 4) && (M.fios.length < 2 || !parecida(t.c, M.fios[1][0], .05, 1.9)))
			t.cor = 0;
		else if (!t.fio && t.cab < .5 && !parecida(t.c, M.pele, .03, 1.5)) {
			const k = linha.tecidos.findIndex(x => t.y > (x.de ?? 0) && t.y <= (x.ate ?? 9) && parecida(t.c, x.cor, .045, 2.8));
			if (k >= 0 && k < 2)
				t.cor = k + 1;
		}
		if (t.cor != null)
			tinge[t.cor].push(brilho(t.c));
	}
	M.brilhos = tinge.map(v => v.length ? v.sort((a, b) => a - b)[v.length >> 1] : 0);
	return M;
}
