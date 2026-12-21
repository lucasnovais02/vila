// Corta uma folha com as vistas lado a lado em uma imagem quadrada por vista, como o Tripo pede. A folha fica como está.
// Uso, a partir da raiz do projeto: node vila_modelos/ferramentas/recortar_folha.mjs _Docs/material_corpos/mulher/careca
// A pasta precisa ter a 0_folha.png, de fundo liso, com as vistas nesta ordem: frente, lado esquerdo, costas e lado direito.
// No lado esquerdo a pessoa olha para a esquerda da imagem, e no direito, para a direita.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { converter } from './godot.mjs';
import { abrir, fechar } from './png.mjs';
import { RAIZ } from './tabelas.mjs';

const VISTAS = ['1_frente', '2_esquerda', '3_costas', '2_direita'];
const DIFERENTE = 45; // quanto uma cor precisa se afastar da do fundo para ser do desenho
const POUCO = 6; // pontos soltos, por coluna ou linha, que não contam
const MENOR_VISTA = 60; // pontos de largura. Menos que isso é sujeira
const MARGEM = 1.12; // o quadrado é um pouco maior que o desenho

// os sites às vezes entregam WebP com nome de PNG. A Godot converte
function lerFolha(arq) {
	const b = fs.readFileSync(arq);
	if (b.subarray(8, 12).toString() != 'WEBP')
		return abrir(b);
	const webp = path.join(os.tmpdir(), 'vila_folha.webp');
	fs.writeFileSync(webp, b);
	return abrir(fs.readFileSync(converter(webp, 'folha.png')));
}

const pasta = path.resolve(RAIZ, process.argv[2]);
const { w, h, rgb } = lerFolha(path.join(pasta, '0_folha.png'));
const cor = (x, y) => [0, 1, 2].map(k => rgb[(y * w + x) * 3 + k]);
const fundo = cor(5, 5);
const desenho = (x, y) => cor(x, y).reduce((s, v, k) => s + Math.abs(v - fundo[k]), 0) > DIFERENTE;
const contar = (quantos, f) => [...Array(quantos).keys()].filter(f).length;

const colunas = [...Array(w).keys()].map(x => contar(h, y => desenho(x, y)) > POUCO);
const trechos = [];
for (let x = 0, ini = -1; x <= w; x++)
	if (colunas[x] && ini < 0)
		ini = x;
	else if (!colunas[x] && ini >= 0) {
		if (x - ini > MENOR_VISTA)
			trechos.push([ini, x]);
		ini = -1;
	}
if (trechos.length != VISTAS.length)
	throw Error(`achei ${trechos.length} vistas separadas, e preciso de ${VISTAS.length}. Elas não podem encostar uma na outra`);

// todas com o mesmo tamanho e a mesma altura, para o site não achar que são pessoas diferentes
const linhas = [...Array(h).keys()].filter(y => contar(w, x => desenho(x, y)) > POUCO);
const [alto, baixo] = [linhas[0], linhas.at(-1)];
const lado = Math.round(Math.max(baixo - alto, ...trechos.map(([a, b]) => b - a)) * MARGEM);
const y0 = Math.round((alto + baixo - lado) / 2);
trechos.forEach(([a, b], i) => {
	const x0 = Math.round((a + b - lado) / 2);
	const vista = Buffer.alloc(lado * lado * 3);
	for (let y = 0; y < lado; y++)
		for (let x = 0; x < lado; x++) {
			const [X, Y] = [x0 + x, y0 + y];
			const dentro = X >= a - POUCO && X < b + POUCO && X >= 0 && X < w && Y >= 0 && Y < h;
			vista.set(dentro ? cor(X, Y) : fundo, (y * lado + x) * 3);
		}
	fs.writeFileSync(path.join(pasta, VISTAS[i] + '.png'), fechar({ w: lado, h: lado, rgb: vista }));
});
console.log(VISTAS.join(', '), '-', lado, 'pontos de lado');
