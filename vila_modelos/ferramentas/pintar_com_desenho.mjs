// Repinta um modelo com os desenhos que deram origem a ele: frente, costas e os dois lados. É usado pelo preparar_modelo.mjs.
// O Tripo acerta a forma, mas perde detalhes da pintura, como a boca, e inventa manchas. O desenho é melhor.
// Cada ponto da imagem do modelo recebe a cor da vista que o enxerga mais de frente. O que nenhuma vê copia o ponto pintado mais próximo.
import fs from 'node:fs';
import path from 'node:path';
import { ler } from './animacoes_prontas.mjs';
import { gravar } from './glb.mjs';
import { abrir, fechar } from './png.mjs';

const LADO = 2048;
const DIFERENTE = 30; // quanto uma cor precisa se afastar da do fundo para ser da pessoa
const BEIRADA = 4; // pontos do contorno que não servem, porque se misturam com o fundo
const INCLINACAO = .3; // abaixo disso a vista enxerga a superfície muito de lado
const ATRAS = .012; // uma parte só recebe a cor se não há outra na frente dela, em partes da altura
const ROSTO = .83; // daqui para cima, a frente manda quase sozinha, para os olhos e a boca não borrarem
const CELULA = .03;

// de onde cada vista olha, e para onde fica a direita da imagem
const VISTAS = [
	{ nome: '1_frente', de: [0, 0, 1], direita: [1, 0, 0], peso: 3 },
	{ nome: '2_direita', de: [-1, 0, 0], direita: [0, 0, 1], peso: 1 },
	{ nome: '2_esquerda', de: [1, 0, 0], direita: [0, 0, -1], peso: 1 },
	{ nome: '3_costas', de: [0, 0, -1], direita: [-1, 0, 0], peso: 1 }
];

const vezes = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
const emGrupos = (v, n) => [...Array(v.length / n)].map((_, i) => v.slice(i * n, i * n + n));

// chama f em cada ponto de um triângulo, com o peso dos três cantos
export function preencher([a, b, c], lado, altura, f) {
	const d = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1]);
	if (Math.abs(d) < 1e-9)
		return;
	const de = k => Math.max(0, Math.floor(Math.min(a[k], b[k], c[k])));
	const ate = (k, fim) => Math.min(fim - 1, Math.ceil(Math.max(a[k], b[k], c[k])));
	for (let y = de(1); y <= ate(1, altura); y++)
		for (let x = de(0); x <= ate(0, lado); x++) {
			const p = ((b[1] - c[1]) * (x + .5 - c[0]) + (c[0] - b[0]) * (y + .5 - c[1])) / d;
			const q = ((c[1] - a[1]) * (x + .5 - c[0]) + (a[0] - c[0]) * (y + .5 - c[1])) / d;
			if (p >= -.02 && q >= -.02 && p + q <= 1.02)
				f(y * lado + x, [p, q, 1 - p - q]);
		}
}

// lê um desenho, acha a pessoa nele e casa com o tamanho da malha
function abrirVista(vista, pasta, P, I) {
	const { w, h, rgb } = abrir(fs.readFileSync(path.join(pasta, vista.nome + '.png')));
	const dentro = new Uint8Array(w * h);
	const colunas = new Array(w).fill(0);
	const linhas = new Array(h).fill(0);
	for (let y = 0; y < h; y++)
		for (let x = 0; x < w; x++) {
			const i = (y * w + x) * 3;
			const fundo = (y * w + 3) * 3;
			if ([0, 1, 2].reduce((s, k) => s + Math.abs(rgb[i + k] - rgb[fundo + k]), 0) >= DIFERENTE) {
				dentro[y * w + x] = BEIRADA;
				colunas[x]++;
				linhas[y]++;
			}
		}
	const limites = v => [v.findIndex(n => n > 3), v.findLastIndex(n => n > 3)];
	const [esquerda, direita] = limites(colunas);
	const [alto, baixo] = limites(linhas);
	// a distância até o fundo, contada só até a beirada
	for (let r = 1; r < BEIRADA; r++)
		for (let y = 1; y < h - 1; y++)
			for (let x = 1; x < w - 1; x++) {
				const i = y * w + x;
				dentro[i] = Math.min(dentro[i], 1 + Math.min(dentro[i - 1], dentro[i + 1], dentro[i - w], dentro[i + w]));
			}
	const eixo = P.map(p => vezes(p, vista.direita));
	const [a, b] = [Math.min(...eixo), Math.max(...eixo)];
	const alturaDaPessoa = baixo - alto;
	// de lado, a largura depende de como o braço caiu, e a altura é mais confiável
	const escala = vista.de[2] ? (direita - esquerda) / (b - a) : alturaDaPessoa;
	// de lado, a cabeça se centra por ela mesma: o pé e o peito do desenho não ficam no mesmo lugar que os da malha, e o olho caía na bochecha
	const meioDoDesenho = ate => {
		const x = [];
		for (let y = alto; y < ate; y++)
			for (let k = 0; k < w; k++)
				if (dentro[y * w + k])
					x.push(k);
		return limitesDe(x).reduce((s, k) => s + k) / 2;
	};
	const limitesDe = v => v.reduce((r, k) => [Math.min(r[0], k), Math.max(r[1], k)], [1 / 0, -1 / 0]);
	const daCabeca = limitesDe(eixo.filter((_, i) => P[i][1] > ROSTO));
	const desvio = vista.de[2] ? 0 : meioDoDesenho(baixo - ROSTO * alturaDaPessoa) - ((esquerda + direita) / 2 + ((daCabeca[0] + daCabeca[1]) / 2 - (a + b) / 2) * escala);
	const naCabeca = y => Math.min(1, Math.max(0, (y - ROSTO + .04) / .04));
	const onde = p => [(esquerda + direita) / 2 + (vezes(p, vista.direita) - (a + b) / 2) * escala + desvio * naCabeca(p[1]), baixo - p[1] * alturaDaPessoa];
	const perto = new Float32Array(w * h).fill(-9);
	for (let i = 0; i < I.length; i += 3) {
		const v = [P[I[i]], P[I[i + 1]], P[I[i + 2]]];
		preencher(v.map(onde), w, h, (k, u) => perto[k] = Math.max(perto[k], v.reduce((s, p, j) => s + vezes(p, vista.de) * u[j], 0)));
	}
	// a cor que esta vista dá a um ponto, ou nada se não o enxerga
	const cor = p => {
		const [x, y] = onde(p);
		const X = Math.floor(x - .5);
		const Y = Math.floor(y - .5);
		if (X < 0 || Y < 0 || X >= w - 1 || Y >= h - 1)
			return null;
		const k = Math.round(y) * w + Math.round(x);
		if (dentro[k] < BEIRADA || perto[k] > vezes(p, vista.de) + ATRAS)
			return null;
		const fx = x - .5 - X;
		const fy = y - .5 - Y;
		const i = (Y * w + X) * 3;
		return [0, 1, 2].map(c => (rgb[i + c] * (1 - fx) + rgb[i + 3 + c] * fx) * (1 - fy) + (rgb[i + w * 3 + c] * (1 - fx) + rgb[i + w * 3 + 3 + c] * fx) * fy);
	};
	return { ...vista, cor };
}

// o que nenhuma vista enxergou: mistura os pontos pintados em volta, de preferência os que olham para o mesmo lado
function completar(falta, pintados, tem, rgb) {
	const celula = p => p.map(v => Math.floor(v / CELULA));
	const cesto = new Map();
	for (const q of pintados) {
		const k = celula(q.p).join();
		(cesto.get(k) ?? cesto.set(k, []).get(k)).push(q);
	}
	for (const { o, p, n } of falta) {
		if (tem[o] == 2)
			continue;
		const [a, b, c] = celula(p);
		const s = [0, 0, 0];
		let total = 0;
		for (let r = 1; r < 4 && !total; r++)
			for (let x = -r; x <= r; x++)
				for (let y = -r; y <= r; y++)
					for (let z = -r; z <= r; z++)
						for (const q of cesto.get([a + x, b + y, c + z].join()) ?? []) {
							const d = (q.p[0] - p[0]) ** 2 + (q.p[1] - p[1]) ** 2 + (q.p[2] - p[2]) ** 2;
							const peso = (vezes(q.n, n) > 0 ? 1 : .05) / (d * d + 1e-10);
							q.cor.forEach((v, k) => s[k] += v * peso);
							total += peso;
						}
		if (total)
			s.forEach((v, k) => rgb[o * 3 + k] = v / total);
	}
}

// Estica a cor de cada recorte até encher o fundo da imagem. De longe e comprimida, a imagem mistura os pontos vizinhos,
// e qualquer fundo que sobrasse viraria uma linha na emenda
export function esticar(tem, rgb, largura = LADO) {
	const fila = new Uint32Array(tem.length);
	let fim = 0;
	for (let o = 0; o < tem.length; o++)
		if (tem[o])
			fila[fim++] = o;
	for (let i = 0; i < fim; i++) {
		const o = fila[i];
		const x = o % largura;
		for (const v of [x > 0 ? o - 1 : -1, x < largura - 1 ? o + 1 : -1, o - largura, o + largura]) {
			if (v < 0 || v >= tem.length || tem[v])
				continue;
			rgb.copy(rgb, v * 3, o * 3, o * 3 + 3);
			tem[v] = 1;
			fila[fim++] = v;
		}
	}
}

// Troca a pintura do arquivo, no próprio lugar. Só usar em cópia nossa
export function pintarComDesenho(arq, pasta) {
	const m = ler(arq);
	const J = m.j;
	const { attributes: A, indices } = J.meshes[0].primitives[0];
	const P = emGrupos(m.dados(A.POSITION), 3);
	const N = emGrupos(m.dados(A.NORMAL), 3);
	const T = emGrupos(m.dados(A.TEXCOORD_0), 2);
	const I = m.dados(indices);
	const vistas = VISTAS.map(v => abrirVista(v, pasta, P, I));
	const rgb = Buffer.alloc(LADO * LADO * 3);
	const tem = new Uint8Array(LADO * LADO); // 1: falta cor. 2: pintado
	const falta = [];
	const pintados = [];
	for (let i = 0; i < I.length; i += 3) {
		const k = [I[i], I[i + 1], I[i + 2]];
		const mistura = (v, u) => [0, 1, 2].map(c => k.reduce((s, a, j) => s + v[a][c] * u[j], 0));
		preencher(k.map(a => T[a].map(v => v * LADO)), LADO, LADO, (o, u) => {
			const p = mistura(P, u);
			const n = mistura(N, u);
			const s = [0, 0, 0];
			let total = 0;
			for (const v of vistas) {
				const deFrente = vezes(n, v.de);
				const cor = deFrente < INCLINACAO ? null : v.cor(p);
				if (!cor)
					continue;
				const peso = deFrente ** 6 * v.peso * (p[1] > ROSTO && v.nome == '1_frente' && deFrente > .45 ? 17 : 1);
				cor.forEach((x, c) => s[c] += x * peso);
				total += peso;
			}
			if (total) {
				const cor = s.map(v => v / total);
				cor.forEach((v, c) => rgb[o * 3 + c] = v + .5);
				tem[o] = 2;
				if (o % 37 == 0)
					pintados.push({ p, n, cor });
			}
			else if (!tem[o]) {
				tem[o] = 1;
				falta.push({ o, p, n });
			}
		});
	}
	completar(falta, pintados, tem, rgb);
	esticar(tem, rgb);
	trocarImagem(arq, J, { w: LADO, h: LADO, rgb });
}

// regrava o arquivo com outra pintura. J é a descrição dele, e os outros dados ficam iguais
export function trocarImagem(arq, J, imagem) {
	const bruto = fs.readFileSync(arq);
	const bin = bruto.subarray(28 + bruto.readUInt32LE(12));
	const B = [];
	let fim = 0;
	J.bufferViews.forEach((v, i) => {
		const b = i == J.images[0].bufferView ? fechar(imagem) : bin.subarray(v.byteOffset ?? 0, (v.byteOffset ?? 0) + v.byteLength);
		Object.assign(v, { byteOffset: fim, byteLength: b.length });
		B.push(b, Buffer.alloc((4 - b.length % 4) % 4));
		fim += b.length + B.at(-1).length;
	});
	J.images[0].mimeType = 'image/png';
	gravar(arq, J, B);
}
