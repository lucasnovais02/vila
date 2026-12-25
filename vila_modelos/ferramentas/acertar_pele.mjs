// Acerta a pele de um corpo: achata relevos pequenos e suaviza as sombras pintadas nos músculos. É usado pelo preparar_modelo.mjs.
// Cada conjunto é uma entrada de tabelas/acertos.json. Lugares em partes da altura da pessoa; o que tem um lado só vale para os dois.
import fs from 'node:fs';
import path from 'node:path';
import { emPng } from './abrir_pessoa.mjs';
import { ler } from './animacoes_prontas.mjs';
import { corDaPele, ehPele, encherFundo } from './acabar_pintura.mjs';
import { preencher, trocarImagem } from './pintar_com_desenho.mjs';
import { abrir } from './png.mjs';
import { escondidos } from './pintar_sombras.mjs';
import { tabela } from './tabelas.mjs';

const EM_VOLTA = 2.5; // o relevo é achatado até o plano da pele em volta: até quantos raios ela é olhada
// "clareia", em acertos.json: a sombra que o gerador pinta onde um membro encosta no corpo, axila e virilha, fica marrom quando ele abre.
// Na pele escondida, o que é mais escuro que esta parte da pele só guarda este tanto da diferença, e a cor volta a ser a da pele
const SOBRA_DA_SOMBRA = .2;
const SOMBRA_CHEIA = .4; // a partir de quanto a pele está escondida, vale por inteiro
const luz = c => c[0] * .2126 + c[1] * .7152 + c[2] * .0722;

// o plano z = a + b x + c y que melhor passa pelos pontos
function plano(pontos) {
	const M = [0, 1, 2].map(() => [0, 0, 0, 0]);
	for (const [x, y, z] of pontos)
		[1, x, y].forEach((u, i) => [1, x, y, z].forEach((v, j) => M[i][j] += u * v));
	for (let i = 0; i < 3; i++)
		for (let j = 0; j < 3; j++)
			if (i != j) {
				const f = M[j][i] / M[i][i];
				M[j] = M[j].map((v, k) => v - f * M[i][k]);
			}
	const [a, b, c] = M.map((l, i) => l[3] / l[i]);
	return { z: (x, y) => a + b * x + c * y, normal: [-b, -c, 1].map(v => v / Math.hypot(b, c, 1)) };
}

// Devolve quem escreve três números de um ponto no lugar dele, no arquivo já lido
function escrever(J, bruto) {
	const bin = 28 + bruto.readUInt32LE(12);
	return (acessor, i, v) => {
		const a = J.accessors[acessor];
		const b = J.bufferViews[a.bufferView];
		v.forEach((x, k) => bruto.writeFloatLE(x, bin + (b.byteOffset ?? 0) + (a.byteOffset ?? 0) + i * (b.byteStride ?? 12) + k * 4));
	};
}

// A maior peça da malha é a pele. Devolve quem diz, para um ponto de outra peça, a distância da pele ao eixo do corpo naquele rumo, e a normal dela
function peleEmbaixo(P, N, I) {
	const pai = [...Array(P.length / 3).keys()];
	const raiz = i => {
		while (pai[i] != i)
			i = pai[i] = pai[pai[i]];
		return i;
	};
	const lugares = new Map();
	pai.forEach((_, i) => {
		const lugar = [0, 1, 2].map(c => P[i * 3 + c].toFixed(5)).join();
		lugares.has(lugar) ? pai[raiz(i)] = raiz(lugares.get(lugar)) : lugares.set(lugar, i);
	});
	for (let t = 0; t < I.length; t += 3)
		[1, 2].forEach(k => pai[raiz(I[t + k])] = raiz(I[t]));
	const conta = new Map();
	pai.forEach((_, i) => conta.set(raiz(i), (conta.get(raiz(i)) ?? 0) + 1));
	const aPele = [...conta].sort((a, b) => b[1] - a[1])[0][0];
	return p => {
		if (raiz(p.i) == aPele)
			return null;
		// no plano do rumo: "s" para o lado, que deve dar zero, e "y"
		const [c, l] = [Math.cos(p.giro), Math.sin(p.giro)];
		for (let t = 0; t < I.length; t += 3) {
			const v = [I[t], I[t + 1], I[t + 2]];
			if (raiz(v[0]) != aPele)
				continue;
			const q = v.map(i => [P[i * 3] * c - P[i * 3 + 2] * l, P[i * 3 + 1] - p.y, P[i * 3] * l + P[i * 3 + 2] * c]);
			const area = (a, b) => a[0] * b[1] - a[1] * b[0];
			const u = [area(q[1], q[2]), area(q[2], q[0]), area(q[0], q[1])];
			const soma = u[0] + u[1] + u[2];
			if (!soma || u.some(x => x / soma < 0) || q[0][2] < 0)
				continue;
			const n = [0, 1, 2].map(k => v.reduce((s, i, j) => s + N[i * 3 + k] * u[j] / soma, 0));
			return { r: q.reduce((s, a, j) => s + a[2] * u[j] / soma, 0), n: n.map(x => x / Math.hypot(...n)) };
		}
		return null;
	};
}

// O gerador faz a sobrancelha e a boca como tiras coladas por cima da pele, e com expressão a tira antiga aparece.
// Cada linha de "faixas" é uma: em x e em y, onde ela está; "acima" e "abaixo", em y, a pele boa das duas beiras. A tira desce até a linha entre as duas.
// "solta": a tira é uma peça separada da pele, e a altura dela é medida na pele que está embaixo, sem as beiras. A ponta que entra na pele fica como está.
// Não encosta de todo: o que estava por cima continua por cima, e a pintura não pisca
const SOBRA_DO_RELEVO = .12;
const SOBRA_DA_SOLTA = .35; // a tira é mais reta que a pele: rente demais, a pele aparecia no meio dela
const VIZINHO = .003; // em volta de que ângulo se olha a pele boa, em partes da altura
const FUNDO_DEMAIS = .003; // a pele boa não está mais longe que isto da do meio: o que está é o olho ou o cabelo
function encostar(arq, J, dados, faixas) {
	const { attributes: A, indices } = J.meshes[0].primitives[0];
	const P = dados(A.POSITION);
	const N = dados(A.NORMAL);
	const bruto = fs.readFileSync(arq);
	const por = escrever(J, bruto);
	const ponto = i => ({ i, x: P[i * 3], y: P[i * 3 + 1], r: Math.hypot(P[i * 3], P[i * 3 + 2]), giro: Math.atan2(P[i * 3], P[i * 3 + 2]), n: N.slice(i * 3, i * 3 + 3) });
	const pontos = [...Array(P.length / 3).keys()].filter(i => P[i * 3 + 2] > 0).map(ponto);
	let mudou = 0;
	for (const { x, y, acima, abaixo, solta, sobra = SOBRA_DA_SOLTA } of faixas) {
		const entre = (v, [a, b]) => v >= a && v <= b;
		const daFaixa = pontos.filter(p => entre(Math.abs(p.x), x) && entre(p.y, y));
		if (solta) {
			const embaixo = peleEmbaixo(P, N, dados(indices));
			for (const p of daFaixa) {
				const pele = embaixo(p);
				if (!pele || p.r < pele.r)
					continue;
				const r = pele.r + (p.r - pele.r) * sobra;
				por(A.POSITION, p.i, [Math.sin(p.giro) * r, p.y, Math.cos(p.giro) * r]);
				por(A.NORMAL, p.i, pele.n);
				mudou++;
			}
			continue;
		}
		const beiras = [abaixo, acima].map(b => {
			const l = pontos.filter(p => entre(p.y, b) && Math.abs(p.x) <= x[1] + VIZINHO * 3);
			const meio = l.map(p => p.r).sort((a, c) => a - c)[l.length >> 1];
			return l.filter(p => Math.abs(p.r - meio) < FUNDO_DEMAIS);
		});
		for (const p of daFaixa) {
			const [baixo, alto] = beiras.map(l => {
				const s = { peso: 0, r: 0, y: 0, n: [0, 0, 0] };
				for (const q of l) {
					const peso = Math.exp(-(((q.giro - p.giro) * p.r / VIZINHO) ** 2) / 2) + 1e-9;
					s.peso += peso;
					s.r += q.r * peso;
					s.y += q.y * peso;
					s.n = s.n.map((v, k) => v + q.n[k] * peso);
				}
				return { r: s.r / s.peso, y: s.y / s.peso, n: s.n.map(v => v / s.peso) };
			});
			const u = Math.min(1, Math.max(0, (p.y - baixo.y) / (alto.y - baixo.y)));
			const pele = baixo.r + (alto.r - baixo.r) * u;
			const r = pele + (p.r - pele) * SOBRA_DO_RELEVO;
			const n = baixo.n.map((v, k) => v + (alto.n[k] - v) * u);
			por(A.POSITION, p.i, [Math.sin(p.giro) * r, p.y, Math.cos(p.giro) * r]);
			por(A.NORMAL, p.i, n.map(v => v / Math.hypot(...n)));
			mudou++;
		}
	}
	fs.writeFileSync(arq, bruto);
	return mudou;
}

// Muda os pontos e as normais no próprio arquivo, na frente do corpo
function achatar(arq, J, dados, relevos) {
	const A = J.meshes[0].primitives[0].attributes;
	const P = dados(A.POSITION);
	const N = dados(A.NORMAL);
	const bruto = fs.readFileSync(arq);
	const por = escrever(J, bruto);
	let mudou = 0;
	for (const { lugar: [x0, y0], raio } of relevos)
		for (const lado of [1, -1]) {
			const perto = [];
			for (let i = 0; i < P.length / 3; i++) {
				const d = Math.hypot(P[i * 3] - lado * x0, P[i * 3 + 1] - y0);
				if (d < raio * EM_VOLTA && N[i * 3 + 2] > 0)
					perto.push([i, d]);
			}
			const fora = perto.filter(([, d]) => d >= raio).map(([i]) => [...P.slice(i * 3, i * 3 + 3)]);
			const dentro = perto.filter(([, d]) => d < raio);
			if (!dentro.length || fora.length < 4)
				continue;
			const { z, normal } = plano(fora);
			for (const [i] of dentro) {
				por(A.POSITION, i, [P[i * 3], P[i * 3 + 1], z(P[i * 3], P[i * 3 + 1])]);
				por(A.NORMAL, i, normal);
				mudou++;
			}
		}
	fs.writeFileSync(arq, bruto);
	return mudou;
}

// Troca a malha e a pintura do arquivo, no próprio lugar. Só usar em cópia nossa
export function acertarPele(arq, conjunto, nome) {
	const { relevos = [], faixas, sombras, clareia } = tabela('acertos')[conjunto];
	const antes = ler(arq);
	const mudou = achatar(arq, antes.j, antes.dados, relevos) + (faixas ? encostar(arq, antes.j, antes.dados, faixas) : 0);
	if (!sombras) // só a malha
		return console.log('acerto da pele:', mudou, 'pontos');
	const { j: J, dados } = ler(arq);
	const { attributes: A, indices } = J.meshes[0].primitives[0];
	const [T, I] = [A.TEXCOORD_0, indices].map(dados);
	const bruto = fs.readFileSync(arq);
	const v = J.bufferViews[J.images[0].bufferView];
	const ini = 28 + bruto.readUInt32LE(12) + (v.byteOffset ?? 0);
	const imagem = abrir(emPng(bruto.subarray(ini, ini + v.byteLength), path.basename(nome, '.glb') + '_acerto'));
	const { w, h, rgb } = imagem;
	const pele = corDaPele(rgb, encherFundo(imagem, T, I));
	const feito = new Uint8Array(w * h);
	const escondido = clareia && escondidos(J, dados);
	for (let i = 0; i < I.length; i += 3)
		preencher([0, 1, 2].map(k => [T[I[i + k] * 2] * w, T[I[i + k] * 2 + 1] * h]), w, h, (o, u) => {
			const cor = [0, 1, 2].map(c => rgb[o * 3 + c]);
			const escuro = luz(cor) / luz(pele);
			if (feito[o] || escuro >= 1 || !ehPele(cor[0], cor[2]))
				return;
			feito[o] = 1;
			const suave = cor.map(c => Math.min(255, c * escuro ** (sombras - 1)));
			const sobra = luz(suave) / luz(pele);
			const quanto = clareia && sobra < clareia ? Math.min(1, [0, 1, 2].reduce((r, k) => r + escondido[I[i + k]] * u[k], 0) / SOMBRA_CHEIA) : 0;
			suave.forEach((c, j) => {
				const clara = pele[j] * clareia + (c - pele[j] * clareia) * SOBRA_DA_SOMBRA;
				rgb[o * 3 + j] = quanto ? c + (clara - c) * quanto : c;
			});
		});
	trocarImagem(arq, J, imagem);
	console.log('acerto da pele:', mudou, 'pontos achatados');
}
