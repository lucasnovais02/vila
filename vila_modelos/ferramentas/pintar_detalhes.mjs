// Pinta no corpo os detalhes que a malha não tem: clavícula, umbigo, joelho, costura da roupa. É usado pelo preparar_modelo.mjs.
// Sem eles, a pele é uma cor só, e a pessoa parece uma boneca. Cada conjunto é uma entrada de tabelas/detalhes.json.
// Um traço é uma linha de pontos [x, y], em partes da altura da pessoa, vista de frente ou de costas. Vale para os dois lados do corpo.
import fs from 'node:fs';
import path from 'node:path';
import { emPng } from './abrir_pessoa.mjs';
import { ler } from './animacoes_prontas.mjs';
import { preencher, trocarImagem } from './pintar_com_desenho.mjs';
import { abrir } from './png.mjs';
import { tabela } from './tabelas.mjs';

const DE_LADO = .35; // até quanto a superfície pode estar virada e ainda receber o traço inteiro

// distância de um ponto até uma linha de vários pontos
function ate(p, linha) {
	let menor = 9;
	for (let i = 0; i < Math.max(1, linha.length - 1); i++) {
		const a = linha[i];
		const b = linha[i + 1] ?? a;
		const d = [b[0] - a[0], b[1] - a[1]];
		const t = Math.min(1, Math.max(0, ((p[0] - a[0]) * d[0] + (p[1] - a[1]) * d[1]) / (d[0] ** 2 + d[1] ** 2 || 1)));
		menor = Math.min(menor, Math.hypot(p[0] - a[0] - d[0] * t, p[1] - a[1] - d[1] * t));
	}
	return menor;
}

// manchas largas e suaves, de -1 a 1, como as de um pincel
const onda = (p, tamanho) => [[1, 0, .6], [-.5, .9, .3], [.2, -.7, 1]].reduce((s, d, i) => s + Math.sin((p[0] * d[0] + p[1] * d[1] + p[2] * d[2]) / tamanho * 6.28 + i * 2), 0) / 3;

// Troca a pintura do arquivo, no próprio lugar. Só usar em cópia nossa
export function pintarDetalhes(arq, conjunto, nome) {
	const { tracos, tons, variacao } = tabela('detalhes')[conjunto];
	const { j: J, dados } = ler(arq);
	const { attributes: A, indices } = J.meshes[0].primitives[0];
	const P = dados(A.POSITION);
	const N = dados(A.NORMAL);
	const T = dados(A.TEXCOORD_0);
	const I = dados(indices);
	const bruto = fs.readFileSync(arq);
	const v = J.bufferViews[J.images[0].bufferView];
	const ini = 28 + bruto.readUInt32LE(12) + (v.byteOffset ?? 0);
	const imagem = abrir(emPng(bruto.subarray(ini, ini + v.byteLength), path.basename(nome, '.glb') + '_detalhes'));
	const feito = new Uint8Array(imagem.w * imagem.h);
	for (let i = 0; i < I.length; i += 3) {
		const k = [I[i], I[i + 1], I[i + 2]];
		preencher(k.map(a => [T[a * 2] * imagem.w, T[a * 2 + 1] * imagem.h]), imagem.w, imagem.h, (o, u) => {
			if (feito[o])
				return;
			feito[o] = 1;
			const em = (L, c) => k.reduce((s, a, j) => s + L[a * 3 + c] * u[j], 0);
			const p = [Math.abs(em(P, 0)), em(P, 1), em(P, 2)];
			if (p[1] > variacao.ate)
				return;
			const z = em(N, 2);
			const cor = [1, 1, 1].map((x, c) => x + onda([em(P, 0), p[1], p[2]], variacao.tamanho) * variacao.cor[c]);
			for (const t of tracos) {
				const vira = t.vista == 'tudo' ? 1 : Math.min(1, Math.max(0, (t.vista == 'costas' ? -z : z) / DE_LADO));
				const perto = vira && 1 - ate(p, t.linha) / t.raio;
				if (perto <= 0 || !vira)
					continue;
				const quanto = perto * perto * (3 - 2 * perto) * vira * t.forca;
				tons[t.tom].forEach((x, c) => cor[c] *= 1 + (x - 1) * quanto);
			}
			for (let c = 0; c < 3; c++)
				imagem.rgb[o * 3 + c] = Math.min(255, imagem.rgb[o * 3 + c] * cor[c]);
		});
	}
	trocarImagem(arq, J, imagem);
}
