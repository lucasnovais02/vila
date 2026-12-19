// Prepara as peças de pessoa: de cada modelo saem uma cabeça e um corpo que servem em todos os outros.
// Cada modelo é preparado uma vez só. Quem junta as peças é o jogo, em montagem.gd, lendo dados/npcs.json.
// Uso, a partir da raiz do projeto: node vila_modelos/ferramentas/fazer_pecas.mjs        (todos, ou só os nomes informados)
//
// O que torna as peças iguais, e por que tudo encaixa:
// - O pescoço é cortado no ponto mais fino e levado à mesma medida, a do encaixe.json, com o osso da cabeça bem no centro do corte.
// - Os ossos têm a mesma direção em todos, então a cabeça de um se mexe certo no corpo de outro.
// - Os movimentos são do corpo, acertados para o tamanho dele por animar_pecas.mjs: braço curto ou comprido, a mão chega na caixa.
// - O pescoço e o osso do quadril ficam na altura do tipo de corpo, masculino ou feminino. O encaixe é o mesmo nos dois.
// - Peso, barriga e outras medidas são deformações guardadas no corpo. O pescoço nunca muda, para o encaixe não se perder.
// - A pele é marcada na imagem, e o cabelo e os tecidos, na malha. O jogo muda as cores na hora.
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { RAIZ, tabela } from './tabelas.mjs';
import { mul, inv, rot, sub, matriz } from './animacoes_prontas.mjs';
import { abrirModelo, brilho, MODELOS, parecida } from './abrir_pessoa.mjs';
import { ajustar, indexar, OSSOS, padrao, PAI, peca, PONTA } from './cortar_pecas.mjs';
import { gravar } from './glb.mjs';
import { deslocamentos } from './medidas.mjs';
import { fechar } from './png.mjs';

const LADO_DA_IMAGEM = tabela('encaixe').lado_da_imagem;
const MEDIDAS = tabela('medidas');

// a imagem no tamanho do jogo, com a pele marcada na quarta cor
function imagemComPele(M) {
	// onde há pele, a quarta cor é cheia. Onde não há, não chega a zero, porque a Godot mexe nas cores do que é transparente
	const { w, h, rgb } = M.img;
	const quarta = Buffer.alloc(w * h);
	let n = 0;
	for (let i = 0; i < w * h; i++) {
		const e = parecida([rgb[i * 3], rgb[i * 3 + 1], rgb[i * 3 + 2]], M.pele, .035, 1.75);
		quarta[i] = e ? 255 : 64;
		n += e;
	}
	const passo = Math.max(1, w / LADO_DA_IMAGEM | 0);
	const W = w / passo;
	const H = h / passo;
	const menor = { w: W, h: H, rgb: Buffer.alloc(W * H * 3), quarta: Buffer.alloc(W * H) };
	for (let y = 0; y < H; y++)
		for (let x = 0; x < W; x++) {
			const s = [0, 0, 0, 0];
			for (let b = 0; b < passo; b++)
				for (let a = 0; a < passo; a++) {
					const i = (y * passo + b) * w + x * passo + a;
					for (let q = 0; q < 3; q++)
						s[q] += rgb[i * 3 + q];
					s[3] += quarta[i];
				}
			const n = passo * passo;
			for (let q = 0; q < 3; q++)
				menor.rgb[(y * W + x) * 3 + q] = s[q] / n + .5;
			menor.quarta[y * W + x] = s[3] / n;
		}
	return menor;
}

// monta o arquivo: ossos, corpo, cabeça, o cabelo de baixo do chapéu e a imagem
function fazer(nome) {
	const M = nome == padrao.nome ? padrao : abrirModelo(nome);
	const A = ajustar(M);
	const { G } = A;
	const J = { asset: { version: '2.0', generator: 'fazer_pecas.mjs' }, scene: 0, scenes: [{ nodes: [0] }], nodes: [], meshes: [], skins: [], materials: [{ name: 'pessoa', pbrMetallicRoughness: { baseColorTexture: { index: 0 }, metallicFactor: 0 } }], textures: [{ source: 0 }], images: [], accessors: [], bufferViews: [] };
	const B = [];
	let fim = 0;
	const por = (x, target) => {
		J.bufferViews.push({ buffer: 0, byteOffset: fim, byteLength: x.length, ...(target ? { target } : {}) });
		const c = Buffer.concat([x, Buffer.alloc((4 - x.length % 4) % 4)]);
		B.push(c);
		fim += c.length;
		return J.bufferViews.length - 1;
	};
	const acc = (v, type, ct = 5126, target = 34962, limites, normal) => {
		const n = { SCALAR: 1, VEC2: 2, VEC3: 3, VEC4: 4, MAT4: 16 }[type];
		const f = v.flat();
		const a = { bufferView: por(Buffer.from({ 5126: Float32Array, 5125: Uint32Array, 5121: Uint8Array }[ct].from(f).buffer), target), componentType: ct, count: f.length / n, type, ...(normal ? { normalized: true } : {}) };
		if (limites)
			for (const [q, g] of [['min', Math.min], ['max', Math.max]])
				a[q] = [0, 1, 2].map(c => v.reduce((r, p) => g(r, Math.fround(p[c])), q == 'min' ? 1 / 0 : -1 / 0));
		return J.accessors.push(a) - 1;
	};
	J.nodes.push({ name: 'pessoa', children: [1], extras: { pele: M.pele, tipo: M.linha.corpo, limites: M.tipo.limites, afasta_a_carga: Object.fromEntries(Object.entries(MEDIDAS).flatMap(([n, m]) => m.afasta_a_carga ? [[n, m.afasta_a_carga]] : [])), brilhos: M.brilhos, tecidos: M.linha.tecidos.map(t => t.nome).slice(0, 2), ...(M.chapeu ? { chapeu: [...sub(A.cabeca(M.chapeu.assento), A.meio), M.chapeu.tamanho * A.sc] } : {}) } }, { name: 'Rig', children: [2, 3, 4] }, { name: 'corpo', mesh: 0, skin: 0 }, { name: 'cabeca', mesh: 1, skin: 0 });
	const id = Object.fromEntries(OSSOS.map((o, i) => [o, i + 4]));
	for (const o of OSSOS) {
		const p = G[PAI[o]];
		const f = OSSOS.filter(x => PAI[x] == o).map(x => id[x]);
		J.nodes.push({ name: o, translation: p ? rot(inv(p.Q), sub(G[o].P, p.P)) : G[o].P, rotation: p ? mul(inv(p.Q), G[o].Q) : G[o].Q, ...(f.length ? { children: f } : {}) });
	}
	for (const cabeca of [false, true]) {
		const { r, I } = indexar(peca(M, A, cabeca));
		const D = cabeca ? [] : deslocamentos(MEDIDAS, { v: r, I, ossos: OSSOS, G, PONTA, origem: A.meio, preso: p => Math.min(1, Math.max(0, 1 - (A.meio[1] - .05 - p[1]) / .06)) });
		// só se guardam os pontos que se mexem
		const alvo = d => {
			const i = d.flatMap((x, k) => Math.hypot(...x) > 1e-4 ? [k] : []);
			const v = i.map(k => d[k]);
			const lim = [0, 1, 2].map(c => [Math.min(0, ...v.map(x => x[c])), Math.max(0, ...v.map(x => x[c]))].map(Math.fround));
			return J.accessors.push({ componentType: 5126, count: d.length, type: 'VEC3', min: lim.map(l => l[0]), max: lim.map(l => l[1]), sparse: { count: i.length, indices: { bufferView: por(Buffer.from(Uint32Array.from(i).buffer)), componentType: 5125 }, values: { bufferView: por(Buffer.from(Float32Array.from(v.flat()).buffer)) } } }) - 1;
		};
		const targets = D.map(d => ({ POSITION: alvo(d.p), NORMAL: alvo(d.n) }));
		J.meshes.push({ ...(D.length ? { extras: { targetNames: D.map(d => d.nome) }, weights: D.map(() => 0) } : {}), name: nome + (cabeca ? '_cabeca' : '_corpo'), primitives: [{ attributes: { POSITION: acc(r.map(q => q.p), 'VEC3', 5126, 34962, true), NORMAL: acc(r.map(q => q.n), 'VEC3'), TEXCOORD_0: acc(r.map(q => q.t), 'VEC2'), JOINTS_0: acc(r.map(q => q.j), 'VEC4', 5121), WEIGHTS_0: acc(r.map(q => q.w), 'VEC4'), COLOR_0: acc(r.map(q => [0, 1, 2].map(k => q.cor === k ? 255 : 0).concat(255)), 'VEC4', 5121, 34962, false, true) }, indices: acc(I, 'SCALAR', 5125, 34963), material: 0, ...(D.length ? { targets } : {}) }] });
	}
	if (M.chapeu) {
		const { P, N, C } = M.chapeu.cabelo;
		const fio = M.tri.filter(t => t.cor === 0).sort((a, b) => brilho(a.c) - brilho(b.c));
		const luz = C.map(c => c[0]);
		const lo = Math.min(...luz);
		const hi = Math.max(...luz);
		const v = P.map((p, i) => {
			const t = fio[Math.floor((.25 + .5 * (luz[i - i % 3] - lo) / (hi - lo || 1)) * fio.length)];
			return { p: A.cabeca(p), n: N[i], t: [0, 1].map(k => t.v.reduce((s, a) => s + M.T[a][k], 0) / 3) };
		});
		J.nodes.push({ name: 'sem_chapeu', mesh: 2, skin: 0 });
		J.nodes[1].children.push(J.nodes.length - 1);
		J.meshes.push({ name: nome + '_sem_chapeu', primitives: [{ attributes: { POSITION: acc(v.map(q => q.p), 'VEC3', 5126, 34962, true), NORMAL: acc(v.map(q => q.n), 'VEC3'), TEXCOORD_0: acc(v.map(q => q.t), 'VEC2'), JOINTS_0: acc(v.map(() => [OSSOS.indexOf('Head'), 0, 0, 0]), 'VEC4', 5121), WEIGHTS_0: acc(v.map(() => [1, 0, 0, 0]), 'VEC4'), COLOR_0: acc(v.map(() => [255, 0, 0, 255]), 'VEC4', 5121, 34962, false, true) }, material: 0 }] });
	}
	J.skins.push({ skeleton: id.Root, joints: OSSOS.map(o => id[o]), inverseBindMatrices: acc(OSSOS.map(o => {
			const q = inv(G[o].Q);
			return matriz(q, rot(q, G[o].P).map(v => -v));
		}), 'MAT4', 5126, 0) });
	J.images.push({ bufferView: por(fechar(imagemComPele(M))), mimeType: 'image/png', name: nome });
	const saida = path.join(RAIZ, 'vila_modelos/pessoas', nome + '.glb');
	const tam = gravar(saida, J, B);
	console.log(nome.padEnd(22), (tam / 1e6).toFixed(2) + ' MB, pele', M.pele.join(' '));
}

const pedidos = process.argv.slice(2);
for (const n of pedidos.length ? pedidos : Object.keys(MODELOS)) {
	fazer(n);
	execFileSync(process.execPath, [path.join(RAIZ, 'vila_modelos/ferramentas/animar_pecas.mjs'), n]);
}
