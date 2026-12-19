// Dá os movimentos a uma peça de pessoa: as animações prontas, e os nossos gestos e poses, acertados para o tamanho do corpo dela.
// É chamado pelo fazer_pecas.mjs, e grava no mesmo arquivo, em vila_modelos/pessoas/.
// A postura e o conjunto de animações são do tipo de corpo, em tabelas/corpos.json.
// Para experimentar outro conjunto: node vila_modelos/ferramentas/animar_pecas.mjs nome quaternius
import fs from 'node:fs';
import path from 'node:path';
import { RAIZ, tabela } from './tabelas.mjs';
import { PACOTES, CONJUNTOS, mul, inv, rot, som, sub, esc, ler, passo } from './animacoes_prontas.mjs';
import { gravar } from './glb.mjs';
import { mixamo } from './mixamo.mjs';
const QUADROS = 30; // poses gravadas por segundo
const ALTURA = tabela('encaixe').altura_da_pessoa;
const CORPOS = tabela('corpos');
const POSTURAS = tabela('posturas');

// Onde o corpo encontra os objetos, em metros, para ninguém atravessar nada
const CONTATO = tabela('contatos');

// osso do modelo → [osso do pacote de animações, para onde ele aponta no modelo, e no pacote]
// Sem o segundo par, as duas poses de repouso já combinam.
const lado = (m, p) => ({ ['UpperArm.' + m]: ['upperarm_' + p, 'Forearm.' + m, 'lowerarm_' + p], ['Forearm.' + m]: ['lowerarm_' + p, 'Hand.' + m, 'hand_' + p],
	['Hand.' + m]: ['hand_' + p, 'Fingers.' + m, 'middle_01_' + p], ['Clavicle.' + m]: ['clavicle_' + p],
	['Thigh.' + m]: ['thigh_' + p, 'Shin.' + m, 'calf_' + p], ['Shin.' + m]: ['calf_' + p, 'Foot.' + m, 'foot_' + p], ['Foot.' + m]: ['foot_' + p], ['Toe.' + m]: ['ball_' + p] });
const ESQUELETO = {
	quadril: 'Hips', ossos: { Hips: ['pelvis'], Spine: ['spine_02'], Chest: ['spine_03'], Neck: ['neck_01'], Head: ['Head'], ...lado('L', 'l'), ...lado('R', 'r') },
	// parte do nosso modelo → osso, e para onde ele aponta. É de onde vêm os gestos. +X é a esquerda
	gestos: { cabeca: ['Head'], braco_e: ['UpperArm.L', 'Forearm.L'], antebraco_e: ['Forearm.L', 'Hand.L'], braco_d: ['UpperArm.R', 'Forearm.R'], antebraco_d: ['Forearm.R', 'Hand.R'] }
};

// ---------- contas
const unir = v => {
	const n = Math.hypot(...v);
	return v.map(x => x / n);
};

// o menor giro que leva a direção a até a direção b
const arco = (a, b) => {
	a = unir(a);
	b = unir(b);
	const d = a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
	return unir([a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0], 1 + d]);
};

const meio = (a, b, u) => {
	const s = a.length == 4 && a.reduce((r, x, i) => r + x * b[i], 0) < 0 ? -1 : 1;
	const v = a.map((x, i) => x + (s * b[i] - x) * u);
	return a.length == 4 ? unir(v) : v;
};

const PARADO = [0, 0, 0, 1];
const BAIXO = [0, -1, 0];

// giro a mais de um osso, em radianos: [eixo, quanto]
const giro = ([eixo, a]) => {
	const q = [0, 0, 0, Math.cos(a / 2)];
	q['xyz'.indexOf(eixo)] = Math.sin(a / 2);
	return q;
};

// ---------- leitura das animações
function canais(pac, nome) {
	const a = pac.j.animations.find(a => a.name.replace('-loop', '') == nome);
	if (!a)
		throw Error('não achei ' + nome);
	const r = {};
	let dur = 0;
	for (const c of a.channels) {
		const s = a.samplers[c.sampler];
		const t = pac.dados(s.input);
		const k = c.target.path == 'rotation' ? 4 : 3;
		const v = pac.dados(s.output);
		dur = Math.max(dur, t.at(-1));
		(r[pac.j.nodes[c.target.node].name] ??= {})[c.target.path] = q => {
			let i = 0;
			while (i < t.length - 2 && t[i + 1] <= q)
				i++;
			if (t.length < 2 || q <= t[0])
				return v.slice(0, k);
			return meio(v.slice(i * k, i * k + k), v.slice(i * k + k, i * k + 2 * k), Math.min(1, (q - t[i]) / (t[i + 1] - t[i])));
		};
	}
	return { dur, em: (osso, via, q) => r[osso]?.[via]?.(q) };
}

const pais = m => {
	const p = {};
	for (const [n, x] of Object.entries(m.no))
		for (const c of x.n.children ?? [])
			p[m.j.nodes[c].name] = n;
	return p;
};

// o modelo na mesma pose de repouso do pacote
const alinhar = (M, pac) => Object.fromEntries(M.lista.map(([o, [p, a, b]]) => [o, a ? mul(arco(sub(M.no[a].P, M.no[o].P), sub(pac.no[b].P, pac.no[p].P)), M.no[o].Q) : M.no[o].Q]));
const perna = (m, c, p) => m.no[c].P[1] - m.no[p].P[1];
const proporcao = (M, pac) => perna(M, 'Thigh.L', 'Foot.L') / perna(pac, 'thigh_l', 'foot_l');

// cada osso do modelo gira, no espaço, o mesmo que o do pacote girou desde o repouso
function traduzir(pac, nome, M, repete) {
	const reto = alinhar(M, pac);
	const k = proporcao(M, pac);
	const an = canais(pac, nome);
	const pai = pais(pac);
	const n = Math.max(2, Math.round(an.dur * QUADROS) + 1);
	const t = [...Array(n)].map((_, i) => an.dur * i / (n - 1));
	const r = {};
	const pes = { ball_l: [], ball_r: [] };
	for (const q of t) {
		const G = {};
		const onde = o => G[o] ??= (() => {
			const p = pai[o] ? onde(pai[o]) : { P: [0, 0, 0], Q: PARADO };
			const x = pac.no[o];
			const fixo = /^root$/i.test(o);
			return { P: som(p.P, rot(p.Q, (!fixo && an.em(o, 'translation', q)) || x.local)), Q: mul(p.Q, (!fixo && an.em(o, 'rotation', q)) || x.n.rotation || PARADO) };
		})();
		const T = {};
		for (const [osso, [o]] of M.lista) {
			const g = mul(onde(o).Q, inv(pac.no[o].Q));
			const p = /^carregar|^segurar/.test(M.acao) && /Arm|arm/.test(osso) ? 0 : M.postura[osso];
			T[osso] = mul(p && !(nome == 'mixamo_com' && osso == 'Head') ? mul(g, p) : g, reto[osso]);
		}
		for (const [osso] of M.lista)
			(r[osso] ??= []).push(...mul(inv(T[M.pai[osso]] ?? M.no[M.pai[osso]].Q), T[osso]));
		const q0 = M.e.quadril;
		(r.sobe ??= []).push(...som(M.no[q0].local, esc(sub(onde('pelvis').P, pac.no.pelvis.P), k)));
		for (const p in pes)
			pes[p].push(onde(p).P);
	}
	const avanco = (r.sobe.at(-1) - r.sobe[2]) / an.dur; // se a animação anda de verdade, o pé no chão não se mexe
	// quem repete fica no lugar: o jogo é que move a pessoa
	if (repete) {
		const s = r.sobe;
		const u = s.length - 3;
		for (const c of [0, 2]) {
			const d = s[u + c] - s[c];
			for (let i = 0; i < n; i++)
				s[i * 3 + c] -= d * i / (n - 1);
		}
	}
	// rapidez em que o pé não desliza: a de um pé para trás enquanto está no chão
	const chao = Math.min(...Object.values(pes).flat().map(p => p[1]));
	const anda = Object.values(pes).flatMap(v => v.slice(1).map((p, i) => [p, v[i]]).filter(([a, b]) => a[1] < chao + .03 && b[1] < chao + .03).map(([a, b]) => (b[2] - a[2]) / (an.dur / (n - 1)))).sort((a, b) => a - b);
	return { t, giros: r, rapidez: (anda[anda.length >> 1] ?? 0) * k + avanco };
}

// os nossos gestos são medidos com o braço caído
function gesto(nosso, nome, partes, M) {
	const an = canais(nosso, nome);
	const n = Math.round(an.dur * QUADROS) + 1;
	const t = [...Array(n)].map((_, i) => an.dur * i / (n - 1));
	const giros = {};
	for (const q of t) {
		const T = {};
		const D = {};
		for (const p of partes) {
			const [osso, ponta] = M.e.gestos[p];
			const acima = p.replace('antebraco', 'braco');
			D[p] = mul(acima != p ? D[acima] : PARADO, an.em(p, 'rotation', q) ?? PARADO);
			T[osso] = mul(D[p], ponta ? mul(arco(sub(M.no[ponta].P, M.no[osso].P), BAIXO), M.no[osso].Q) : M.no[osso].Q);
			(giros[osso] ??= []).push(...mul(inv(T[M.pai[osso]] ?? M.no[M.pai[osso]].Q), T[osso]));
		}
	}
	return { t, giros };
}

// ---------- vai
const nome = process.argv[2];
const arq = path.join(RAIZ, `vila_modelos/pessoas/${nome}.glb`);
const M = ler(arq);
const J = M.j;
const e = M.e = ESQUELETO;
const tipo = CORPOS[M.no.pessoa.n.extras.tipo];
const pac = { 1: ler(PACOTES[1]), 2: ler(PACOTES[2]) };
const nosso = ler(path.join(RAIZ, 'vila_modelos/personagens/1-rapaz.glb'));
M.pai = pais(M);
M.postura = Object.fromEntries(Object.entries(POSTURAS[tipo.postura]).map(([o, g]) => [o, giro(g)]));
M.lista = Object.entries(e.ossos);
const caixas = J.meshes.flatMap(m => m.primitives.map(p => J.accessors[p.attributes.POSITION]));
const pe = Math.min(...caixas.map(a => a.min[1]));
const escala = ALTURA / (Math.max(...caixas.map(a => a.max[1])) - pe);
const movimentos = { ...CONJUNTOS.quaternius, ...CONJUNTOS[process.argv[3] ?? tipo.movimentos] };
const anims = {};
for (const [n, [p, orig, repete]] of Object.entries(movimentos))
	if (!nosso.no.rapaz.n.extras.gestos[n]) {
		M.acao = n;
		anims[n] = { ...(p == 'mixamo' ? traduzir(mixamo(orig), 'mixamo_com', M, repete) : traduzir(pac[p], orig, M, repete)), repete };
	}

// parado com a carga: corpo da parada, braços da de carregar
if (!anims.carregar_parado) {
	const a = anims.parado;
	const b = anims.carregar_andar;
	anims.carregar_parado = { t: a.t, repete: 1, giros: Object.fromEntries(Object.entries(a.giros).map(([o, v]) => [o, /Arm|arm|Hand|Clavicle/.test(o) ? a.t.flatMap(() => b.giros[o].slice(0, 4)) : v])) };
}

const gestos = {};
for (const [n, partes] of Object.entries(nosso.no.rapaz.n.extras.gestos)) {
	anims[n] = gesto(nosso, n, partes, M);
	gestos[n] = partes.map(p => e.gestos[p][0]);
}

// ---------- contatos: acertados aqui, quadro a quadro, para o jogo não precisar calcular nada
const ESCALA_0 = [0, pe, 0];
const paraModelo = v => v.map((x, k) => x / escala + ESCALA_0[k]);
const doModelo = v => v.map((x, k) => (x - ESCALA_0[k]) * escala);

function corpo(a, i) {
	const G = {};
	const g = o => G[o] ??= (() => {
		const p = M.pai[o];
		if (!p || !M.no[p])
			return { P: M.no[o].P, Q: M.no[o].Q };
		const q = g(p);
		const l = o == e.quadril ? a.giros.sobe.slice(i * 3, i * 3 + 3) : M.no[o].local;
		return { P: som(q.P, rot(q.Q, l)), Q: mul(q.Q, a.giros[o]?.slice(i * 4, i * 4 + 4) ?? M.no[o].n.rotation ?? PARADO) };
	})();
	return g;
}

// leva a mão até o alvo dobrando só o cotovelo e o ombro. A mão continua virada para o mesmo lado
function alcancar(a, i, l, alvo) {
	const g = corpo(a, i);
	const [ou, of, oh] = ['UpperArm.', 'Forearm.', 'Hand.'].map(o => o + l);
	const S = g(ou);
	const E = g(of);
	const H = g(oh);
	const sz = v => Math.hypot(...v);
	const A = sz(sub(E.P, S.P));
	const B = sz(sub(H.P, E.P));
	const v = sub(alvo, S.P);
	const d = Math.min(sz(v), (A + B) * .998);
	const u = unir(v);
	const x = (A * A - B * B + d * d) / (2 * d);
	const h = Math.sqrt(Math.max(0, A * A - x * x));
	const c = sub(E.P, S.P);
	const pt = c.reduce((s, y, k) => s + y * u[k], 0);
	const lado = unir(c.map((y, k) => y - u[k] * pt));
	const E2 = som(S.P, som(esc(u, x), esc(lado, h)));
	const T = som(S.P, esc(u, d));
	const qu = mul(arco(c, sub(E2, S.P)), S.Q);
	const qf = mul(arco(sub(H.P, E.P), sub(T, E2)), E.Q);
	const por = (o, q) => q.forEach((y, k) => a.giros[o][i * 4 + k] = y);
	por(ou, mul(inv(g('Clavicle.' + l).Q), qu));
	por(of, mul(inv(qu), qf));
	por(oh, mul(inv(qf), H.Q));
}

const maos = (a, i) => ['L', 'R'].map(l => doModelo(corpo(a, i)('Hand.' + l).P));
const media = (a, f) => {
	const n = a.t.length;
	const v = [...Array(n)].map((_, i) => f(i));
	return v[0].map((_, k) => v.reduce((s, x) => s + x[k], 0) / n);
};

{
	const a = anims.sentado;
	const m = media(a, i => doModelo(corpo(a, i)(e.quadril).P));
	const d = [0, CONTATO.quadril_sentado[0] - m[1], CONTATO.quadril_sentado[1] - m[2]];
	a.giros.sobe = a.giros.sobe.map((v, i) => v + d[i % 3] / escala);
}

{
	const a = anims.segurar;
	const [x, y, z] = CONTATO.maos_na_grande;
	const m = media(a, i => doModelo(corpo(a, i)('UpperArm.L').P));
	const d = (CONTATO.ombros_na_grande - m[2]) / escala;
	a.giros.sobe = a.giros.sobe.map((v, i) => i % 3 == 2 ? v + d : v);
	for (let i = 0; i < a.t.length; i++) {
		alcancar(a, i, 'L', paraModelo([x, y, z]));
		alcancar(a, i, 'R', paraModelo([-x, y, z]));
	}
}

// a carga fica parada em relação ao corpo, então as mãos também ficam, e as duas à mesma altura
const pegada = media(anims.carregar_parado, i => {
	const [l, d] = maos(anims.carregar_parado, i);
	return [(l[0] - d[0]) / 2, (l[1] + d[1]) / 2, (l[2] + d[2]) / 2];
});

const carga = [0, pegada[1] - .1, Math.max(CONTATO.carga_z, pegada[2] + .05)];
for (const n of ['carregar_parado', 'carregar_andar']) {
	const a = anims[n];
	const x = Math.max(CONTATO.meia_caixa + .03, Math.min(pegada[0], CONTATO.meia_caixa + .05));
	for (let i = 0; i < a.t.length; i++) {
		alcancar(a, i, 'L', paraModelo([x, pegada[1], carga[2] - .06]));
		alcancar(a, i, 'R', paraModelo([-x, pegada[1], carga[2] - .06]));
	}
}

// ---------- escrita: a malha continua igual, e as animações entram no fim
const bruto = fs.readFileSync(arq);
const tamJ = bruto.readUInt32LE(12);
const tamB = bruto.readUInt32LE(20 + tamJ);
const B = [bruto.subarray(28 + tamJ, 28 + tamJ + tamB)];
let fim = tamB;
const acc = (v, type, k) => {
	const b = Buffer.from(new Float32Array(v).buffer);
	J.bufferViews.push({ buffer: 0, byteOffset: fim, byteLength: b.length });
	B.push(b);
	fim += b.length;
	const a = { bufferView: J.bufferViews.length - 1, componentType: 5126, count: v.length / k, type };
	if (k == 1) {
		a.min = [v[0]];
		a.max = [v.at(-1)];
	}
	return J.accessors.push(a) - 1;
};

J.animations = Object.entries(anims).map(([n, a]) => {
	const A = { name: n + (a.repete ? '-loop' : ''), samplers: [], channels: [] };
	const input = acc(a.t, 'SCALAR', 1);
	for (const [o, v] of Object.entries(a.giros)) {
		const sobe = o == 'sobe';
		A.samplers.push({ input, output: acc(v, sobe ? 'VEC3' : 'VEC4', sobe ? 3 : 4), interpolation: 'LINEAR' });
		A.channels.push({ sampler: A.samplers.length - 1, target: { node: M.no[sobe ? e.quadril : o].i, path: sobe ? 'translation' : 'rotation' } });
	}
	return A;
});

const K = proporcao(M, pac[1]) * escala;
const vel = a => movimentos[a][0] == 'mixamo' ? +(anims[a].rapidez * escala).toFixed(2) : passo(PACOTES[movimentos[a][0]], movimentos[a][1], K);
const extras = { gestos, passo_andando: vel('andar'), passo_correndo: vel('correr'), passo_carregando: vel('carregar_andar') };
const raizes = J.scenes[0].nodes;
for (const r of raizes) {
	J.nodes[r].scale = [escala, escala, escala];
	J.nodes[r].translation = [0, -pe * escala, 0];
}

// onde um chapéu assenta, preso ao osso da cabeça, que fica no mesmo ponto do pescoço em todos. Quem tem chapéu próprio muda isto em montagem.gd
const cabeca = M.no.Head;
const reto = inv(cabeca.Q);
(cabeca.n.children ??= []).push(J.nodes.length);
J.nodes.push({ name: 'ponto_cabeca', translation: rot(reto, sub(som(cabeca.P, [0, .21, -.06]), cabeca.P)), rotation: reto, scale: [1, 1, 1] });
J.nodes.push({ name: 'ponto_carga', translation: carga });
J.nodes.push({ name: nome, children: [...raizes, J.nodes.length - 1], extras });
J.scenes[0].nodes = [J.nodes.length - 1];
const tam = gravar(arq, J, B);
console.log(nome, (tam / 1e6).toFixed(2) + ' MB,', Object.keys(anims).length, 'animações, escala', escala.toFixed(2), 'frente', M.no['Toe.L'].P[2] > M.no['Foot.L'].P[2] ? '+Z' : '-Z', 'passos', extras.passo_andando, extras.passo_correndo, extras.passo_carregando, 'carga', carga.map(v => v.toFixed(2)).join(' '));
