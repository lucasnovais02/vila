// O que os scripts de esqueleto têm em comum: as animações prontas, contas e leitura de .glb.
// Animações: Quaternius, Universal Animation Library. Os pacotes ficam em _Arquivo e só são lidos.
import fs from 'node:fs';
import path from 'node:path';
import { RAIZ, tabela } from './tabelas.mjs';
// ação do jogo → [pacote, animação, repete]. "quaternius" é o conjunto completo, e os outros dizem só o que trocam.
// "com" traz junto outro conjunto inteiro: é assim que os movimentos que servem a qualquer corpo ficam escritos uma vez só
export const { pacotes: PACOTES, ...CONJUNTOS } = tabela('animacoes');
for (const p in PACOTES)
	PACOTES[p] = path.join(RAIZ, PACOTES[p]);

export function conjuntoDeMovimentos(nome) {
	const { com, ...proprios } = CONJUNTOS[nome];
	return { ...(nome == 'quaternius' ? {} : conjuntoDeMovimentos(com ?? 'quaternius')), ...proprios };
}

// ---------- contas
export const mul = (a, b) => [a[3] * b[0] + a[0] * b[3] + a[1] * b[2] - a[2] * b[1], a[3] * b[1] - a[0] * b[2] + a[1] * b[3] + a[2] * b[0], a[3] * b[2] + a[0] * b[1] - a[1] * b[0] + a[2] * b[3], a[3] * b[3] - a[0] * b[0] - a[1] * b[1] - a[2] * b[2]];
export const inv = q => [-q[0], -q[1], -q[2], q[3]];
export const rot = (q, v) => mul(mul(q, [...v, 0]), inv(q)).slice(0, 3);
export const som = (a, b) => a.map((v, i) => v + b[i]);
export const sub = (a, b) => a.map((v, i) => v - b[i]);
export const esc = (a, k) => a.map(v => v * k);
export const unir = v => {
	const n = Math.hypot(...v);
	return v.map(x => x / n);
};
// o menor giro que leva a direção a até a direção b
export const arco = (a, b) => {
	a = unir(a);
	b = unir(b);
	return unir([a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0], 1 + a[0] * b[0] + a[1] * b[1] + a[2] * b[2]]);
};
// para onde cada osso aponta, e os que acompanham o giro de outro
export const PONTA = { UpperArm: 'Forearm', Forearm: 'Hand', Hand: 'Fingers', Thigh: 'Shin', Shin: 'Foot', Foot: 'Toe' };
export const SEGUE = { Fingers: 'Hand', Thumb: 'Hand', Toe: 'Foot' };
export const matriz = (q, p) => {
	const c = [[1, 0, 0], [0, 1, 0], [0, 0, 1]].map(e => rot(q, e));
	return [...c[0], 0, ...c[1], 0, ...c[2], 0, ...p, 1];
};

// ---------- leitura de .glb
export function ler(arq) {
	const b = fs.readFileSync(arq);
	const n = b.readUInt32LE(12);
	return daDescricao(JSON.parse(b.subarray(20, 20 + n)), b.subarray(28 + n));
}

// o mesmo, para um .gltf com os dados em um .bin ao lado
export function lerGltf(arq) {
	const j = JSON.parse(fs.readFileSync(arq, 'utf8'));
	return daDescricao(j, fs.readFileSync(path.join(path.dirname(arq), j.buffers[0].uri)));
}

function daDescricao(j, d) {
	const dados = i => {
		const a = j.accessors[i];
		const v = j.bufferViews[a.bufferView];
		const k = { SCALAR: 1, VEC2: 2, VEC3: 3, VEC4: 4, MAT4: 16 }[a.type];
		const T = { 5126: [4, 'readFloatLE'], 5125: [4, 'readUInt32LE'], 5123: [2, 'readUInt16LE'], 5121: [1, 'readUInt8'] }[a.componentType];
		const passo = v.byteStride || k * T[0];
		const ini = (v.byteOffset || 0) + (a.byteOffset || 0);
		const r = [];
		for (let x = 0; x < a.count; x++)
			for (let c = 0; c < k; c++)
				r.push(d[T[1]](ini + x * passo + c * T[0]));
		return r;
	};
	const no = {};
	const anda = (i, P, Q) => {
		const n = j.nodes[i];
		const p = som(P, rot(Q, n.translation ?? [0, 0, 0]));
		const q = mul(Q, n.rotation ?? [0, 0, 0, 1]);
		no[n.name] = { i, n, P: p, Q: q, local: n.translation ?? [0, 0, 0] };
		for (const c of n.children ?? [])
			anda(c, p, q);
	};
	for (const r of j.scenes[0].nodes)
		anda(r, [0, 0, 0], [0, 0, 0, 1]);
	return { j, dados, no };
}

// velocidade em que o pé não desliza: os arquivos _RM do pacote trazem o deslocamento gravado na raiz
export function passo(arq, nome, k) {
	const pac = ler(arq.replace('.glb', '_RM.glb'));
	const a = pac.j.animations.find(a => a.name == nome);
	const c = a.channels.find(c => pac.j.nodes[c.target.node].name == 'root' && c.target.path == 'translation');
	const s = a.samplers[c.sampler];
	const t = pac.dados(s.input);
	const v = pac.dados(s.output);
	const u = v.length - 3;
	return +(Math.hypot(v[u] - v[0], v[u + 1] - v[1], v[u + 2] - v[2]) / t[t.length - 1] * k).toFixed(2);
}

