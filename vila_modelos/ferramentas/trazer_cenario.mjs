// Traz peças de cenário feitas por outras pessoas: centraliza, põe no chão, dá tamanho e colisão, e cria a cena em cenas/objetos/.
// Os originais ficam em _Arquivo e só são lidos. O resultado vai para vila_modelos/de_fora/cenario/.
// Uso, a partir da raiz do projeto: node vila_modelos/ferramentas/trazer_cenario.mjs        (todas, ou só os nomes informados)
// Peça nova é uma linha em tabelas/cenario.json. A cena que já existe não é refeita.
import fs from 'node:fs';
import path from 'node:path';
import { RAIZ, tabela } from './tabelas.mjs';
import { ler, rot, som } from './animacoes_prontas.mjs';
import { gravar } from './glb.mjs';
// Cada peça é uma linha em vila_modelos/tabelas/cenario.json. As colunas estão em _Docs/estrutura.md
const { pasta: PASTA, pecas: PECAS } = tabela('cenario');

// ---------- leitura: o mesmo formato para os dois tipos de arquivo
const achar = f => f.includes('/') ? f : PASTA + f + '.glb'; // só o nome quer dizer a pasta de sempre

// cada parte é uma lista solta de triângulos, com a imagem que a colore
function partes(f) {
	const abs = path.join(RAIZ, f);
	if (f.endsWith('.obj')) {
		const v = [];
		const vt = [];
		const vn = [];
		const P = [];
		const N = [];
		const T = [];
		for (const l of fs.readFileSync(abs, 'utf8').split('\n')) {
			const [t, ...r] = l.trim().split(/\s+/);
			if (t == 'v')
				v.push(r.map(Number));
			else if (t == 'vt')
				vt.push(r.map(Number));
			else if (t == 'vn')
				vn.push(r.map(Number));
			else if (t == 'f')
				for (let i = 1; i < r.length - 1; i++)
					for (const c of [r[0], r[i], r[i + 1]]) {
						const [a, b, n] = c.split('/').map(x => x - 1);
						P.push(v[a]);
						T.push([vt[b][0], 1 - vt[b][1]]);
						N.push(vn[n]);
					}
		}
		return [{ P, N, T, imagem: fs.readFileSync(abs.replace(/obj$/, 'png')), nitida: true }];
	}
	const m = ler(abs);
	const b = fs.readFileSync(abs);
	const bin = b.subarray(28 + b.readUInt32LE(12));
	const em3 = (a, k) => [...Array(a.length / k)].map((_, i) => a.slice(i * k, i * k + k));
	const r = [];
	for (const x of Object.values(m.no))
		if (x.n.mesh !== undefined)
			for (const p of m.j.meshes[x.n.mesh].primitives) {
				if (x.n.scale)
					throw Error(f + ' tem escala: ainda não sei ler');
				const ix = m.dados(p.indices);
				const pos = em3(m.dados(p.attributes.POSITION), 3);
				const nor = em3(m.dados(p.attributes.NORMAL), 3);
				const uv = em3(m.dados(p.attributes.TEXCOORD_0), 2);
				const mat = m.j.materials[p.material].pbrMetallicRoughness;
				const img = m.j.images[m.j.textures[mat.baseColorTexture.index].source];
				const bv = m.j.bufferViews[img.bufferView];
				r.push({ P: ix.map(i => som(x.P, rot(x.Q, pos[i]))), N: ix.map(i => rot(x.Q, nor[i])), T: ix.map(i => uv[i]), imagem: bin.subarray(bv.byteOffset ?? 0, (bv.byteOffset ?? 0) + bv.byteLength), nitida: m.j.samplers?.[0]?.magFilter == 9728 });
			}
	return r;
}

const limites = P => [0, 1, 2].map(k => P.reduce(([a, b], v) => [Math.min(a, v[k]), Math.max(b, v[k])], [Infinity, -Infinity]));

// um bloco fechado, só para a colisão
const bloco = l => {
	const c = [...Array(8)].map((_, i) => l.map((m, k) => m[i >> k & 1]));
	return { P: c, I: [0, 2, 1, 1, 2, 3, 4, 5, 6, 5, 7, 6, 0, 1, 4, 1, 5, 4, 2, 6, 3, 3, 6, 7, 0, 4, 2, 2, 4, 6, 1, 3, 5, 3, 7, 5] };
};

function trazer(nome) {
	const { arquivo, colisao = '', aumento = 1 } = PECAS[nome];
	const ps = [arquivo].flat().flatMap(f => partes(achar(f)));
	for (const p of ps)
		p.P = p.P.map(v => v.map(x => x * aumento));
	const tudo = ps.flatMap(p => p.P);
	const l = limites(tudo);
	const meio = [(l[0][0] + l[0][1]) / 2, l[1][0], (l[2][0] + l[2][1]) / 2];
	for (const p of ps)
		p.P = p.P.map(v => v.map((x, k) => x - meio[k]));
	const J = { asset: { version: '2.0', generator: 'trazer_cenario.mjs' }, scene: 0, scenes: [{ nodes: [0] }], nodes: [{ name: nome, children: [1] }, { name: 'modelo', mesh: 0 }], meshes: [{ name: nome, primitives: [] }], materials: [], textures: [], images: [], samplers: [{ magFilter: 9728, minFilter: 9986 }, { magFilter: 9729, minFilter: 9987 }], accessors: [], bufferViews: [] };
	const B = [];
	let fim = 0;
	const guardar = (b, target) => {
		J.bufferViews.push({ buffer: 0, byteOffset: fim, byteLength: b.length, ...(target ? { target } : {}) });
		const f = Buffer.concat([b, Buffer.alloc((4 - b.length % 4) % 4)]);
		B.push(f);
		fim += f.length;
		return J.bufferViews.length - 1;
	};
	const acc = (v, type, ct = 5126) => {
		const k = { SCALAR: 1, VEC2: 2, VEC3: 3 }[type];
		const a = { bufferView: guardar(Buffer.from((ct == 5126 ? new Float32Array(v.flat()) : new Uint32Array(v)).buffer), ct == 5126 ? 34962 : 34963), componentType: ct, count: v.length, type };
		if (type == 'VEC3') {
			const f = new Float32Array(v.flat());
			a.min = [1 / 0, 1 / 0, 1 / 0];
			a.max = [-1 / 0, -1 / 0, -1 / 0];
			f.forEach((x, i) => {
				a.min[i % k] = Math.min(a.min[i % k], x);
				a.max[i % k] = Math.max(a.max[i % k], x);
			});
		}
		return J.accessors.push(a) - 1;
	};
	// partes com a mesma imagem viram uma só, e vértices iguais não se repetem
	const imagens = new Map();
	for (const p of ps) {
		const c = p.imagem.toString('base64');
		const g = imagens.get(c) ?? imagens.set(c, { ...p, P: [], N: [], T: [] }).get(c);
		for (const k of ['P', 'N', 'T'])
			for (const x of p[k])
				g[k].push(x);
	}
	let tri = 0;
	for (const g of imagens.values()) {
		const u = new Map();
		const P = [];
		const N = [];
		const T = [];
		const I = [];
		g.P.forEach((v, i) => {
			const c = [...v, ...g.N[i], ...g.T[i]].map(x => x.toFixed(4)).join();
			if (!u.has(c)) {
				u.set(c, P.length);
				P.push(v);
				N.push(g.N[i]);
				T.push(g.T[i]);
			}
			I.push(u.get(c));
		});
		tri += I.length / 3;
		const i = J.materials.length;
		J.images.push({ bufferView: guardar(g.imagem), mimeType: 'image/png', name: nome + (i || '') });
		J.textures.push({ source: i, sampler: g.nitida ? 0 : 1 });
		J.materials.push({ name: nome + (i || ''), pbrMetallicRoughness: { baseColorTexture: { index: i }, metallicFactor: 0, roughnessFactor: 1 } });
		J.meshes[0].primitives.push({ attributes: { POSITION: acc(P, 'VEC3'), NORMAL: acc(N, 'VEC3'), TEXCOORD_0: acc(T, 'VEC2') }, indices: acc(I, 'SCALAR', 5125), material: i });
	}
	// A Godot lê o fim do nome: -colonly vira a forma exata, -convcolonly vira um bloco, e nenhum dos dois aparece
	if (colisao == 'malha')
		J.nodes.push({ name: 'solido-colonly', mesh: 0 });
	else if (colisao) {
		const P = ps.flatMap(p => p.P);
		// o tronco é medido rente ao chão e um pouco acima, e vale o mais fino: embaixo pode haver folhas, e em cima, a copa
		const fatia = (a, b) => limites(P.filter(v => v[1] >= a && v[1] < b));
		const area = l => l[0][1] - l[0][0] <= 0 || !isFinite(l[0][0]) ? 1 / 0 : (l[0][1] - l[0][0]) * (l[2][1] - l[2][0]);
		const lim = colisao == 'tronco' ? [fatia(0, .15), fatia(.25, .9)].sort((a, b) => area(a) - area(b))[0] : limites(P);
		lim[1] = [0, colisao == 'tronco' ? 2 : lim[1][1]];
		const b = bloco(lim);
		J.meshes.push({ name: 'solido', primitives: [{ attributes: { POSITION: acc(b.P, 'VEC3') }, indices: acc(b.I, 'SCALAR', 5125) }] });
		J.nodes.push({ name: 'solido-convcolonly', mesh: 1 });
		globalThis.pe = lim;
	}
	if (colisao)
		J.nodes[0].children.push(2);
	const tam = gravar(path.join(RAIZ, `vila_modelos/de_fora/cenario/${nome}.glb`), J, B);
	const cena = path.join(RAIZ, `cenas/objetos/${nome}.tscn`);
	const titulo = nome.split('_').map(p => p[0].toUpperCase() + p.slice(1)).join('');
	if (!fs.existsSync(cena))
		fs.writeFileSync(cena, `[gd_scene format=3]\n\n[ext_resource type="PackedScene" path="res://vila_modelos/de_fora/cenario/${nome}.glb" id="modelo"]\n\n[node name="${titulo}" type="Node3D"]\n\n[node name="Modelo" parent="." instance=ExtResource("modelo")]\n`);
	console.log(nome.padEnd(24), l.map(([a, b]) => (b - a).toFixed(1)).join(' x ') + ' m,', tri, 'triângulos,', (tam / 1024 | 0) + ' KB', colisao, colisao == 'tronco' ? globalThis.pe.map(([a, b]) => (b - a).toFixed(2)).join('x') : '');
}

const pedidos = process.argv.slice(2);
for (const n of pedidos.length ? pedidos : Object.keys(PECAS))
	trazer(n);
