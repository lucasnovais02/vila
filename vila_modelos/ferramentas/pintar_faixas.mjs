// Cobre defeitos da pintura de um modelo com faixas de uma cor só, em volta do tronco. É usado pelo preparar_modelo.mjs.
// Uma faixa diz de que altura a que altura vai, em partes da altura da pessoa, até onde se afasta do meio, e a cor.
import fs from 'node:fs';
import path from 'node:path';
import { emPng } from './abrir_pessoa.mjs';
import { ler } from './animacoes_prontas.mjs';
import { preencher, trocarImagem } from './pintar_com_desenho.mjs';
import { abrir } from './png.mjs';

// Troca a pintura do arquivo, no próprio lugar. Só usar em cópia nossa
export function pintarFaixas(arq, faixas, nome) {
	const { j: J, dados } = ler(arq);
	const { attributes: A, indices } = J.meshes[0].primitives[0];
	const P = dados(A.POSITION);
	const T = dados(A.TEXCOORD_0);
	const I = dados(indices);
	const bruto = fs.readFileSync(arq);
	const v = J.bufferViews[J.images[0].bufferView];
	const ini = 28 + bruto.readUInt32LE(12) + (v.byteOffset ?? 0);
	const imagem = abrir(emPng(bruto.subarray(ini, ini + v.byteLength), path.basename(nome, '.glb') + '_faixas'));
	for (let i = 0; i < I.length; i += 3) {
		const k = [I[i], I[i + 1], I[i + 2]];
		preencher(k.map(a => [T[a * 2] * imagem.w, T[a * 2 + 1] * imagem.h]), imagem.w, imagem.h, (o, u) => {
			const [x, y] = [0, 1].map(c => k.reduce((s, a, j) => s + P[a * 3 + c] * u[j], 0));
			const faixa = faixas.find(f => y > f.de && y < f.ate && Math.abs(x) < f.meia_largura);
			faixa?.cor.forEach((c, j) => imagem.rgb[o * 3 + j] = c);
		});
	}
	trocarImagem(arq, J, imagem);
}
