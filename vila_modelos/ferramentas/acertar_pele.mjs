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

// Muda os pontos e as normais no próprio arquivo, na frente do corpo
function achatar(arq, J, dados, relevos) {
	const A = J.meshes[0].primitives[0].attributes;
	const P = dados(A.POSITION);
	const N = dados(A.NORMAL);
	const bruto = fs.readFileSync(arq);
	const bin = 28 + bruto.readUInt32LE(12);
	const por = (acessor, i, v) => {
		const a = J.accessors[acessor];
		const b = J.bufferViews[a.bufferView];
		v.forEach((x, k) => bruto.writeFloatLE(x, bin + (b.byteOffset ?? 0) + (a.byteOffset ?? 0) + i * (b.byteStride ?? 12) + k * 4));
	};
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
	const { relevos, sombras, clareia } = tabela('acertos')[conjunto];
	const antes = ler(arq);
	const mudou = achatar(arq, antes.j, antes.dados, relevos);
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
