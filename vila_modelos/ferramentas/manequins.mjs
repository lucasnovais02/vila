// Passa para .glb os personagens parados que o dono guardou em arquivos do Maya (.ma), só para comparar proporções com os nossos.
// Uso: node vila_modelos/ferramentas/manequins.mjs
// Quais, e que peças de cada um: tabelas/manequins.json. Os originais ficam em _Arquivo e só são lidos.
import fs from 'node:fs';
import path from 'node:path';
import { gravar } from './glb.mjs';
import { BIBLIOTECA } from './tabelas.mjs';

const RAIZ = path.join(import.meta.dirname, '../..');
const TABELA = JSON.parse(fs.readFileSync(path.join(RAIZ, 'vila_modelos/tabelas/manequins.json'), 'utf8'));
const PARA_METROS = 0.01;

// Cada malha com os números dela: pontos, arestas, pintura e faces. Vale a primeira que tem pontos, a de antes do esqueleto
function lerMalhas(arquivo, querem) {
	const malhas = {};
	for (const no of fs.readFileSync(arquivo, 'utf8').split(/^createNode /m)) {
		const de = no.match(/^mesh -n "[^"]+" -p "([^"]+)"/)?.[1];
		if (!querem.includes(de) || malhas[de])
			continue;
		const m = { vt: [], ed: [], uvsp: [], fc: [] };
		for (const [, nome, resto] of no.matchAll(/setAttr[^"\n]* "\.(?:uvst\[0\]\.)?(vt|ed|uvsp|fc)\[[\d:]+\]"([^;]*);/g))
			m[nome].push(...resto.replace(/-type "\w+"/, '').trim().split(/\s+/));
		if (m.vt.length && m.fc.length)
			malhas[de] = { pontos: m.vt.map(Number), arestas: m.ed.map(Number), uv: m.uvsp.map(Number), faces: lerFaces(m.fc) };
	}
	return malhas;
}

// "f 4 0 1 -3 2" são arestas, negativas se ao contrário. "mu 0 4 ..." são os pontos da pintura
function lerFaces(palavras) {
	const faces = [];
	for (let i = 0; i < palavras.length;) {
		const tipo = palavras[i++];
		if (tipo === 'mu')
			i++;
		const quantos = Number(palavras[i++]);
		const numeros = palavras.slice(i, i += quantos).map(Number);
		if (tipo === 'f')
			faces.push({ arestas: numeros });
		else if (tipo === 'mu')
			faces.at(-1).uv ??= numeros;
		else
			throw new Error(`Face desconhecida: ${tipo}`);
	}
	return faces;
}

function triangulos({ pontos, arestas, uv, faces }) {
	const normais = new Float64Array(pontos.length);
	const cantos = [];
	for (const face of faces) {
		const p = face.arestas.map(a => a >= 0 ? arestas[a * 3] : arestas[(-a - 1) * 3 + 1]);
		for (let i = 1; i < p.length - 1; i++) {
			const [a, b, c] = [p[0], p[i], p[i + 1]].map(v => pontos.slice(v * 3, v * 3 + 3));
			const [u, v] = [b, c].map(q => q.map((n, k) => n - a[k]));
			const n = [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]];
			for (const k of [0, i, i + 1]) {
				n.forEach((valor, eixo) => normais[p[k] * 3 + eixo] += valor);
				cantos.push([p[k], face.uv?.[k] ?? 0]);
			}
		}
	}
	const juntos = new Map();
	const saida = { posicoes: [], normais: [], uvs: [], indices: [] };
	for (const [ponto, pintura] of cantos) {
		const chave = `${ponto}_${pintura}`;
		if (!juntos.has(chave)) {
			juntos.set(chave, juntos.size);
			const n = normais.slice(ponto * 3, ponto * 3 + 3);
			const tamanho = Math.hypot(...n) || 1;
			saida.posicoes.push(...pontos.slice(ponto * 3, ponto * 3 + 3).map(v => v * PARA_METROS));
			saida.normais.push(...n.map(v => v / tamanho));
			saida.uvs.push(uv[pintura * 2], 1 - uv[pintura * 2 + 1]);
		}
		saida.indices.push(juntos.get(chave));
	}
	return saida;
}

function montar(pecas, malhas) {
	const J = { asset: { version: '2.0' }, scene: 0, scenes: [{ nodes: [] }], nodes: [], meshes: [], materials: [], textures: [], images: [], accessors: [], bufferViews: [] };
	const B = [];
	let tamanho = 0;
	const guardar = (lista, tipo, extra = {}) => {
		const b = Buffer.from(lista.buffer);
		J.bufferViews.push({ buffer: 0, byteOffset: tamanho, byteLength: b.length });
		J.accessors.push({ bufferView: J.bufferViews.length - 1, componentType: lista instanceof Uint32Array ? 5125 : 5126, count: lista.length / { SCALAR: 1, VEC2: 2, VEC3: 3 }[tipo], type: tipo, ...extra });
		B.push(b);
		tamanho += b.length;
		return J.accessors.length - 1;
	};
	const pinturas = [...new Set(Object.values(pecas))];
	for (const pintura of pinturas) {
		J.images.push({ uri: pintura + '.png' });
		J.textures.push({ source: J.images.length - 1 });
		J.materials.push({ name: pintura, doubleSided: true, alphaMode: 'MASK', alphaCutoff: 0.5, pbrMetallicRoughness: { baseColorTexture: { index: J.textures.length - 1 }, metallicFactor: 0, roughnessFactor: 1 } });
	}
	const [baixo, alto] = [[Infinity, Infinity, Infinity], [-Infinity, -Infinity, -Infinity]];
	for (const [nome, pintura] of Object.entries(pecas)) {
		if (!malhas[nome])
			throw new Error(`Peça que não está no arquivo: ${nome}`);
		const t = triangulos(malhas[nome]);
		const limites = [0, 1, 2].map(e => t.posicoes.filter((_, i) => i % 3 === e).reduce(([a, b], v) => [Math.min(a, v), Math.max(b, v)], [Infinity, -Infinity]));
		limites.forEach(([a, b], e) => { baixo[e] = Math.min(baixo[e], a); alto[e] = Math.max(alto[e], b); });
		J.meshes.push({ name: nome, primitives: [{ material: pinturas.indexOf(pintura), indices: guardar(new Uint32Array(t.indices), 'SCALAR'), attributes: { POSITION: guardar(new Float32Array(t.posicoes), 'VEC3', { min: limites.map(l => Math.fround(l[0])), max: limites.map(l => Math.fround(l[1])) }), NORMAL: guardar(new Float32Array(t.normais), 'VEC3'), TEXCOORD_0: guardar(new Float32Array(t.uvs), 'VEC2') } }] });
		J.nodes.push({ name: nome, mesh: J.meshes.length - 1 });
		J.scenes[0].nodes.push(J.nodes.length - 1);
	}
	return { J, B, baixo, alto };
}

for (const [nome, linha] of Object.entries(TABELA.modelos)) {
	const origem = path.join(BIBLIOTECA, TABELA.pasta);
	const destino = path.join(RAIZ, TABELA.sai_em);
	const { J, B, baixo, alto } = montar(linha.pecas, lerMalhas(path.join(origem, linha.arquivo), Object.keys(linha.pecas)));
	gravar(path.join(destino, nome + '.glb'), J, B);
	for (const pintura of new Set(Object.values(linha.pecas)))
		fs.copyFileSync(path.join(origem, linha.pinturas, pintura + '.png'), path.join(destino, pintura + '.png'));
	console.log(nome, 'de', baixo.map(v => v.toFixed(2)).join(' '), 'a', alto.map(v => v.toFixed(2)).join(' '));
}
