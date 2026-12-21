// Faz o cabelo como peça, que serve em qualquer cabeça careca. É usado pelo fazer_pecas.mjs.
// Cada cabelo é uma linha em tabelas/cabelos.json, de um de dois jeitos:
// - "modelo": tirado de um modelo com cabelo. "atras" aumenta só a metade de trás, se o crânio aparecer ali: 1.3 é 30% mais fundo.
// - "arquivo": gerado sozinho, sem cabeça. "tamanho" é a largura, a altura e a fundura, e "lugar", onde fica a base dele, em metros. "cabeca" é a careca em que foi provado.
// "facetas", de 0 a 1, dá a cada plano a sua luz, para uma pintura lisa demais.
// No fim, diz quanto do crânio ficou para fora. O certo é zero.
import fs from 'node:fs';
import path from 'node:path';
import { encherFundo } from './acabar_pintura.mjs';
import { ler } from './animacoes_prontas.mjs';
import { abrir } from './png.mjs';
import { BIBLIOTECA, tabela } from './tabelas.mjs';
import { abrirModelo, brilho, emPng, parecida } from './abrir_pessoa.mjs';
import { ajustar, OSSOS, peca } from './cortar_pecas.mjs';

export const CABELOS = tabela('cabelos');
const PARECE = [.1, 4]; // quanto a cor pode mudar, e quanto a luz, e ainda ser cabelo
const MAIORIA = .5;
const CARECA = 'careca_mulher';
// o rosto: da sobrancelha para baixo, entre as têmporas. A boca, os cílios e a pálpebra também são escuros
const ROSTO = { acima_do_olho: .025, meia_largura: .046, frente: .02 };
// metros acima do corte do pescoço: o meio da cabeça, e de onde para cima o couro cabeludo tem de estar coberto, no alto e atrás
const COURO = { meio: .17, alto: .26, atras: .19 };

export function cortarCabelo(M, A, linha) {
	const pontos = linha.arquivo ? sozinho(M, linha) : tirado(M, A, linha);
	conferir(pontos.map(q => q.p.map((v, k) => v - A.meio[k])), linha.cabeca ?? CARECA);
	return pontos;
}

function tirado(M, A, { atras = 1 }) {
	const { lugar } = M.linha.olhos;
	const daCor = t => t.fio || M.fios.some(([cor, ate]) => t.y > ate && parecida(t.c, cor, ...PARECE));
	const noRosto = t => {
		const [x, y, z] = [0, 1, 2].map(k => t.v.reduce((s, i) => s + M.P[i][k], 0) / 3);
		return y < lugar[1] + ROSTO.acima_do_olho && Math.abs(x) < ROSTO.meia_largura && z > M.corte.z + ROSTO.frente;
	};
	// pele que veio no mesmo recorte, como a da nuca
	const ehPele = t => parecida(t.c, M.pele, .05, 1.6);
	const quase = (l, f) => l.filter(f).length / l.length > MAIORIA;
	M.tri = Object.values(Object.groupBy(M.tri, t => t.r)).filter(l => quase(l, daCor) && !quase(l, noRosto)).flat().filter(t => !ehPele(t)).map(t => ({ ...t, fio: true, cor: 0 }));
	const meio = A.meio[2];
	return peca(M, A, true).map(q => q.p[2] < meio ? { ...q, p: [q.p[0], q.p[1], meio + (q.p[2] - meio) * atras] } : q);
}

// Um cabelo que veio sem cabeça. M é a careca, e passa a ter a pintura dele
function sozinho(M, { arquivo, tamanho, lugar }) {
	const arq = path.join(BIBLIOTECA, arquivo);
	const m = ler(arq);
	const J = m.j;
	const { attributes, indices } = J.meshes[0].primitives[0];
	const [P, N, T] = ['POSITION', 'NORMAL', 'TEXCOORD_0'].map(k => m.dados(attributes[k]));
	const I = m.dados(indices);
	const b = fs.readFileSync(arq);
	const v = J.bufferViews[J.images[0].bufferView];
	const ini = 28 + b.readUInt32LE(12) + (v.byteOffset ?? 0);
	M.img = abrir(emPng(b.subarray(ini, ini + v.byteLength), path.basename(arq, '.glb')));
	encherFundo(M.img, T, I);
	const luz = [...I].map(i => {
		const o = (Math.min(M.img.h - 1, T[i * 2 + 1] * M.img.h | 0) * M.img.w + Math.min(M.img.w - 1, T[i * 2] * M.img.w | 0)) * 3;
		return brilho([M.img.rgb[o], M.img.rgb[o + 1], M.img.rgb[o + 2]]);
	}).sort((a, c) => a - c);
	M.brilhos = [luz[luz.length >> 1], 0, 0];
	const tres = (L, i) => [...L.slice(i * 3, i * 3 + 3)];
	const naCabeca = { j: [OSSOS.indexOf('Head'), 0, 0, 0], w: [1, 0, 0, 0], cor: 0 };
	return [...I].map(i => ({ p: tres(P, i).map((x, k) => x * tamanho[k] + lugar[k]), n: tres(N, i), t: [...T.slice(i * 2, i * 2 + 2)], ...naCabeca }));
}

// do meio da cabeça para fora, o cabelo tem de estar depois do crânio. Vale para o alto e para trás: a testa e as orelhas ficam livres
// No jogo, as peças se juntam pelo osso da cabeça, então tudo é medido a partir dele
function conferir(cabelo, careca) {
	const C = abrirModelo(careca);
	const A = ajustar(C);
	const meio = [0, COURO.meio, 0];
	const couro = peca(C, A, true).map(q => q.p.map((v, k) => v - A.meio[k])).filter(p => p[1] > COURO.alto || p[1] > COURO.atras && p[2] < 0);
	let fora = 0;
	let pior = 0;
	for (const p of couro) {
		const d = p.map((v, k) => v - meio[k]);
		let longe = 0; // 1 é na altura do crânio
		for (let i = 0; i < cabelo.length; i += 3)
			longe = Math.max(longe, toque(meio, d, cabelo[i], cabelo[i + 1], cabelo[i + 2]));
		if (longe < 1) {
			fora++;
			pior = Math.max(pior, (1 - longe) * Math.hypot(...d));
		}
	}
	console.log(`  crânio para fora: ${(fora / couro.length * 100).toFixed(1)}%, o pior com ${(pior * 1000).toFixed(0)} mm`);
}

// a que distância a linha que sai de o na direção d fura o triângulo, ou zero
function toque(o, d, a, b, c) {
	const menos = (x, y) => x.map((v, k) => v - y[k]);
	const cruz = (x, y) => [x[1] * y[2] - x[2] * y[1], x[2] * y[0] - x[0] * y[2], x[0] * y[1] - x[1] * y[0]];
	const vezes = (x, y) => x.reduce((s, v, k) => s + v * y[k], 0);
	const [e, f] = [menos(b, a), menos(c, a)];
	const h = cruz(d, f);
	const det = vezes(e, h);
	if (Math.abs(det) < 1e-12)
		return 0;
	const s = menos(o, a);
	const u = vezes(s, h) / det;
	const q = cruz(s, e);
	const v = vezes(d, q) / det;
	return u < 0 || v < 0 || u + v > 1 ? 0 : Math.max(0, vezes(f, q) / det);
}
