// Deixa um modelo de fora como os nossos scripts esperam: 1 de altura, pés no chão, no centro, e só com a imagem de cor.
// Se o modelo é só uma cabeça, "base" diz em que altura da pessoa ela começa, e "topo", onde acaba. Sem cabelo, acaba antes do alto da pessoa.
// "margem" é a parte da imagem que fica vazia à direita e embaixo: a mão que pomos precisa de lugar para a pintura dela, e há gerador que enche a imagem toda.
// É usado pelo preparar_modelo.mjs. Se o modelo é pesado, diminui os triângulos. O original só é lido, e o resultado é temporário.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { ler } from './animacoes_prontas.mjs';
import { gravar } from './glb.mjs';
import { reduzir } from './godot.mjs';
import { abrir, fechar } from './png.mjs';

// a mesma imagem, do mesmo tamanho, com a pintura encolhida para o canto de cima, à esquerda
function comMargem(png, margem) {
	const { w, h, rgb } = abrir(png);
	const nova = Buffer.alloc(w * h * 3, 255);
	const cheio = 1 - margem;
	for (let y = 0; y < h * cheio; y++)
		for (let x = 0; x < w * cheio; x++) {
			const [u, v] = [Math.min(w - 1, x / cheio), Math.min(h - 1, y / cheio)];
			const [a, b] = [u | 0, v | 0];
			const [c, d] = [Math.min(w - 1, a + 1), Math.min(h - 1, b + 1)];
			for (let k = 0; k < 3; k++) {
				const em = (i, j) => rgb[(j * w + i) * 3 + k];
				nova[(y * w + x) * 3 + k] = Math.round((em(a, b) * (a + 1 - u) + em(c, b) * (u - a)) * (b + 1 - v) + (em(a, d) * (a + 1 - u) + em(c, d) * (u - a)) * (v - b));
			}
		}
	return fechar({ w, h, rgb: nova });
}

export function arrumarMalha(arq, triangulos, base = 0, topo = 1, margem = 0) {
	const { j: J, dados } = ler(arq);
	const bruto = fs.readFileSync(arq);
	const bin = bruto.subarray(28 + bruto.readUInt32LE(12));
	const { attributes: A, indices, material } = J.meshes[0].primitives[0];
	const P = dados(A.POSITION);
	const limites = v => [0, 1, 2].map(k => {
		let menor = Infinity;
		let maior = -Infinity;
		for (let i = k; i < v.length; i += 3) {
			menor = Math.min(menor, v[i]);
			maior = Math.max(maior, v[i]);
		}
		return [menor, maior];
	});
	const L = limites(P);
	const altura = (L[1][1] - L[1][0]) / (topo - base);
	const lugar = Float32Array.from(P.map((v, i) => (v - (i % 3 == 1 ? L[1][0] : (L[i % 3][0] + L[i % 3][1]) / 2)) / altura + (i % 3 == 1 ? base : 0)));
	let I = dados(indices);
	if (triangulos && I.length / 3 > triangulos)
		I = reduzir(arq, triangulos);
	// pontos que nenhum triângulo usa saem
	const novo = new Map();
	for (const i of I)
		if (!novo.has(i))
			novo.set(i, novo.size);
	const usados = [...novo.keys()];
	const so = (v, n) => Float32Array.from(usados.flatMap(i => [...v.slice(i * n, i * n + n)]));
	const p = so(lugar, 3);
	const textura = J.textures[J.materials[material].pbrMetallicRoughness.baseColorTexture.index];
	const imagem = J.images[textura.source];
	const v = J.bufferViews[imagem.bufferView];
	const original = bin.subarray(v.byteOffset ?? 0, (v.byteOffset ?? 0) + v.byteLength);
	const B = [];
	const bufferViews = [];
	let fim = 0;
	const por = x => {
		const b = Buffer.from(x.buffer, x.byteOffset, x.byteLength);
		bufferViews.push({ buffer: 0, byteOffset: fim, byteLength: b.length });
		B.push(b, Buffer.alloc((4 - b.length % 4) % 4));
		fim += b.length + B.at(-1).length;
		return bufferViews.length - 1;
	};
	const pontos = (dado, type) => ({ bufferView: por(dado), componentType: 5126, count: usados.length, type });
	const fimP = limites(p);
	const saida = path.join(os.tmpdir(), 'vila_arrumado.glb');
	gravar(saida, {
		asset: { version: '2.0', generator: 'arrumar_malha.mjs' }, scene: 0, scenes: [{ nodes: [0] }], nodes: [{ name: 'modelo', mesh: 0 }],
		meshes: [{ primitives: [{ attributes: { POSITION: 0, NORMAL: 1, TEXCOORD_0: 2 }, indices: 3, material: 0 }] }],
		accessors: [{ ...pontos(p, 'VEC3'), min: fimP.map(l => l[0]), max: fimP.map(l => l[1]) }, pontos(so(dados(A.NORMAL), 3), 'VEC3'), pontos(so(dados(A.TEXCOORD_0), 2).map(t => t * (1 - margem)), 'VEC2'), { bufferView: por(Uint32Array.from([...I].map(i => novo.get(i)))), componentType: 5125, count: I.length, type: 'SCALAR' }],
		materials: [{ pbrMetallicRoughness: { baseColorTexture: { index: 0 }, metallicFactor: 0 } }], textures: [{ source: 0 }],
		images: [{ bufferView: por(margem ? comMargem(original, margem) : original), mimeType: imagem.mimeType }], bufferViews
	}, B);
	return saida;
}
