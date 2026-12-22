// Último acerto da pintura de um modelo que veio de um gerador. É usado pelo preparar_modelo.mjs.
// Tira as linhas finas das emendas, esticando a cor para fora de cada recorte da imagem. E, se pedido, leva a pele ao tom de outra peça.
import fs from 'node:fs';
import path from 'node:path';
import { emPng } from './abrir_pessoa.mjs';
import { ler } from './animacoes_prontas.mjs';
import { esticar, preencher, trocarImagem } from './pintar_com_desenho.mjs';
import { abrir } from './png.mjs';

// Enche o fundo da imagem com a cor dos recortes. Devolve onde havia pintura
export function encherFundo(imagem, T, I) {
	const { w, h, rgb } = imagem;
	const tem = new Uint8Array(w * h);
	for (let i = 0; i < I.length; i += 3)
		preencher([0, 1, 2].map(k => [T[I[i + k] * 2] * w, T[I[i + k] * 2 + 1] * h]), w, h, o => tem[o] = 1);
	const pintado = tem.slice();
	esticar(tem, rgb, w);
	return pintado;
}

const meio = v => v.sort((a, b) => a - b)[v.length >> 1];

// Vermelho dividido por azul: fora disto é pano, olho ou cabelo
const E_PELE = [1.12, 2.2];
export const ehPele = (r, b) => r > b * E_PELE[0] && r < b * E_PELE[1];

// a pele mais comum da imagem. tem: onde há pintura
export function corDaPele(rgb, tem) {
	const amostra = [];
	for (let o = 0; o < tem.length; o += 97)
		if (tem[o] && ehPele(rgb[o * 3], rgb[o * 3 + 2]))
			amostra.push(o);
	return [0, 1, 2].map(k => meio(amostra.map(o => rgb[o * 3 + k])));
}

// Troca a pintura do arquivo, no próprio lugar. Só usar em cópia nossa. pele: a cor que a pele mais comum deve ter, ou nada
export function acabarPintura(arq, pele, nome) {
	const { j: J, dados } = ler(arq);
	const { attributes: A, indices } = J.meshes[0].primitives[0];
	const T = dados(A.TEXCOORD_0);
	const I = dados(indices);
	const bruto = fs.readFileSync(arq);
	const v = J.bufferViews[J.images[0].bufferView];
	const ini = 28 + bruto.readUInt32LE(12) + (v.byteOffset ?? 0);
	const imagem = abrir(emPng(bruto.subarray(ini, ini + v.byteLength), path.basename(nome, '.glb') + '_acabamento'));
	const { rgb } = imagem;
	const tem = encherFundo(imagem, T, I);
	if (pele) {
		const tinha = corDaPele(rgb, tem);
		const ganho = pele.map((x, k) => x / tinha[k]);
		for (let i = 0; i < rgb.length; i++)
			rgb[i] = Math.min(255, rgb[i] * ganho[i % 3]);
	}
	trocarImagem(arq, J, imagem);
}
