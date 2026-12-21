// Dá os movimentos a uma peça de pessoa: as animações prontas, e os nossos gestos e poses, acertados para o tamanho do corpo dela.
// É chamado pelo fazer_pecas.mjs, e grava no mesmo arquivo, em vila_modelos/pessoas/.
// A postura e o conjunto de animações são do tipo de corpo, em tabelas/corpos.json. Um modelo pode ter outro conjunto, na coluna "movimentos" do modelos.json.
// Para experimentar outro conjunto: node vila_modelos/ferramentas/animar_pecas.mjs nome quaternius. Depois, refazer a peça com fazer_pecas.mjs, porque o arquivo só cresce
import fs from 'node:fs';
import path from 'node:path';
import { RAIZ, tabela } from './tabelas.mjs';
import { PACOTES, conjuntoDeMovimentos, arco, unir, mul, inv, rot, som, sub, esc, ler, passo } from './animacoes_prontas.mjs';
import { gravar } from './glb.mjs';
import { MEIOS, QUANTO } from './meia_dobra.mjs';
import { PONTAS } from './pontas_dos_dedos.mjs';
import { mixamo } from './mixamo.mjs';
import { MODELOS } from './abrir_pessoa.mjs';
const QUADROS = 30; // poses gravadas por segundo
const ALTURA = tabela('encaixe').altura_da_pessoa;
const CORPOS = tabela('corpos');
const POSTURAS = tabela('posturas');
const OLHAR = tabela('olhar');

// passos para um rumo que não é a frente: a rapidez conta o pé indo para qualquer lado
const PASSOS_POR_RUMO = /^(guarda_|andar_(tras|esquerda|direita)$)/;
// Onde o corpo encontra os objetos, em metros, para ninguém atravessar nada
const CONTATO = tabela('contatos');

// osso do modelo → [osso do pacote de animações, para onde ele aponta no modelo, e no pacote]
// Sem o segundo par, as duas poses de repouso já combinam.
const lado = (m, p) => ({ ['UpperArm.' + m]: ['upperarm_' + p, 'Forearm.' + m, 'lowerarm_' + p], ['Forearm.' + m]: ['lowerarm_' + p, 'Hand.' + m, 'hand_' + p],
	['Hand.' + m]: ['hand_' + p, 'Fingers.' + m, 'middle_01_' + p], ['Clavicle.' + m]: ['clavicle_' + p], ['Fingers.' + m]: ['middle_01_' + p], ['Thumb.' + m]: ['thumb_02_' + p],
	['Thigh.' + m]: ['thigh_' + p, 'Shin.' + m, 'calf_' + p], ['Shin.' + m]: ['calf_' + p, 'Foot.' + m, 'foot_' + p], ['Foot.' + m]: ['foot_' + p], ['Toe.' + m]: ['ball_' + p] });
const ESQUELETO = {
	quadril: 'Hips', ossos: { Hips: ['pelvis'], Spine: ['spine_02'], Chest: ['spine_03'], Neck: ['neck_01'], Head: ['Head'], ...lado('L', 'l'), ...lado('R', 'r') },
	// parte do nosso modelo → osso, e para onde ele aponta. É de onde vêm os gestos. +X é a esquerda
	gestos: { cabeca: ['Head'], braco_e: ['UpperArm.L', 'Forearm.L'], antebraco_e: ['Forearm.L', 'Hand.L'], braco_d: ['UpperArm.R', 'Forearm.R'], antebraco_d: ['Forearm.R', 'Hand.R'] }
};

// ---------- contas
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

// cada osso do modelo gira, no espaço, o mesmo que o do pacote girou desde o repouso. "de" e "ate" cortam um trecho, em segundos, e "virar" é para o que veio de costas
const MEIA_VOLTA = [0, 1, 0, 0];
function traduzir(pac, nome, M, repete, { de = 0, ate, virar } = {}) {
	const reto = alinhar(M, pac);
	const k = proporcao(M, pac);
	const an = canais(pac, nome);
	const pai = pais(pac);
	const dura = (ate ?? an.dur) - de;
	const n = Math.max(2, Math.round(dura * QUADROS) + 1);
	const t = [...Array(n)].map((_, i) => dura * i / (n - 1));
	const r = {};
	const pes = { ball_l: [], ball_r: [] };
	for (const q of t.map(x => x + de)) {
		const G = {};
		const onde = o => G[o] ??= (() => {
			const p = pai[o] ? onde(pai[o]) : { P: [0, 0, 0], Q: virar ? MEIA_VOLTA : PARADO };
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
	// se a animação anda de verdade, o pé no chão não se mexe, e a rapidez é a do corpo. Nos passos para um rumo, em qualquer direção do chão
	const [x0, , z0] = r.sobe.slice(0, 3), [x1, , z1] = r.sobe.slice(-3);
	const avanco = (PASSOS_POR_RUMO.test(M.acao) ? Math.hypot(x1 - x0, z1 - z0) : z1 - z0) / an.dur;
	// quem repete fica no lugar: o jogo é que move a pessoa
	if (repete) {
		const s = r.sobe;
		const u = s.length - 3;
		for (const c of [0, 1, 2]) {
			const d = s[u + c] - s[c];
			for (let i = 0; i < n; i++)
				s[i * 3 + c] -= d * i / (n - 1);
		}
	}
	// rapidez em que o pé não desliza: a de um pé para trás enquanto está no chão
	const chao = Math.min(...Object.values(pes).flat().map(p => p[1]));
	const anda = Object.values(pes).flatMap(v => v.slice(1).map((p, i) => [p, v[i]]).filter(([a, b]) => a[1] < chao + .03 && b[1] < chao + .03).map(([a, b]) => (PASSOS_POR_RUMO.test(M.acao) ? Math.hypot(b[0] - a[0], b[2] - a[2]) : b[2] - a[2]) / (an.dur / (n - 1)))).sort((a, b) => a - b);
	return { t, giros: r, rapidez: (anda[anda.length >> 1] ?? 0) * k + avanco };
}

// os nossos gestos são medidos com o braço caído
// Numa pessoa, o ombro sobe junto quando o braço passa de certa altura. Em radianos: a partir de onde, e quanto do resto ele acompanha
const OMBRO_SOBE = { desde: .7, quanto: .3 };
function subirOmbro(braco, l) {
	const altura = Math.acos(Math.max(-1, Math.min(1, -rot(braco, BAIXO)[1])));
	return giro(['z', Math.max(0, altura - OMBRO_SOBE.desde) * OMBRO_SOBE.quanto * (l == 'L' ? 1 : -1)]);
}

// O cotovelo só dobra para o lado de dentro do braço. Quando o gesto pede outro lado, o braço gira no próprio eixo até ficar certo, como gente faz.
// Um braço quase reto não precisa girar. Em radianos: de quanto a quanto ele começa a contar, e até onde o ombro gira
const COTOVELO = { reto: .12, dobrado: .45, gira_ate: 1.7 };
function virarCotovelo(T, M, l) {
	const [braco, ante, mao] = ['UpperArm.' + l, 'Forearm.' + l, 'Hand.' + l];
	const rumo = (de, ate) => unir(rot(mul(T[de], inv(M.no[de].Q)), sub(M.no[ate].P, M.no[de].P)));
	const eixo = rumo(braco, ante);
	const dobra = rumo(ante, mao);
	const soma = (a, b) => a.reduce((s, v, k) => s + v * b[k], 0);
	const semEixo = v => sub(v, esc(eixo, soma(v, eixo)));
	const cruz = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
	const flexao = Math.acos(Math.max(-1, Math.min(1, soma(eixo, dobra))));
	const conta = Math.min(1, Math.max(0, (flexao - COTOVELO.reto) / (COTOVELO.dobrado - COTOVELO.reto)));
	if (!conta)
		return;
	const dentro = unir(semEixo(rot(mul(T[braco], inv(M.no[braco].Q)), [0, 0, 1])));
	const pede = unir(semEixo(dobra));
	const angulo = Math.atan2(soma(cruz(dentro, pede), eixo), soma(dentro, pede));
	const a = Math.max(-COTOVELO.gira_ate, Math.min(COTOVELO.gira_ate, angulo)) * conta / 2;
	T[braco] = mul([...esc(eixo, Math.sin(a)), Math.cos(a)], T[braco]);
}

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
			if (osso.startsWith('UpperArm')) {
				const ombro = M.pai[osso];
				T[ombro] = mul(subirOmbro(D[p], osso.at(-1)), M.no[ombro].Q);
			}
			T[osso] = mul(D[p], ponta ? mul(arco(sub(M.no[ponta].P, M.no[osso].P), BAIXO), M.no[osso].Q) : M.no[osso].Q);
		}
		for (const l of ['L', 'R'])
			if (T['Forearm.' + l])
				virarCotovelo(T, M, l);
		for (const osso in T)
			(giros[osso] ??= []).push(...mul(inv(T[M.pai[osso]] ?? M.no[M.pai[osso]].Q), T[osso]));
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
const conjunto = process.argv[3] ?? MODELOS[nome].movimentos ?? tipo.movimentos;
const movimentos = conjuntoDeMovimentos(conjunto);
const anims = {};

// Um movimento pode ser maior do que o jogo pede: um salto de atleta para um pulinho. "bracos" e "pernas" dizem quanto dele fica, e o resto é a pose de parado.
// Com "no_chao", o corpo não sobe mais que em pé: quem levanta a pessoa do chão é o jogo
const PARTES = { bracos: /Clavicle|Arm|arm|Hand|Fingers|Thumb/, pernas: /Thigh|Shin|Foot|Toe/ };
function conter(a, ajuste) {
	for (const [parte, ossos] of Object.entries(PARTES))
		if (ajuste[parte] != null)
			for (const o of Object.keys(a.giros).filter(o => ossos.test(o)))
				for (let i = 0; i < a.t.length; i++)
					meio(anims.parado.giros[o].slice(0, 4), a.giros[o].slice(i * 4, i * 4 + 4), ajuste[parte]).forEach((v, k) => a.giros[o][i * 4 + k] = v);
	if (ajuste.do_lugar) {
		// em metros, para o lado e para a frente. O corpo vai chegando aos poucos, para um movimento emendar no outro
		const s = a.giros.sobe;
		const u = s.length - 3;
		const falta = (lugar, i) => [lugar[0] / escala - s[i], lugar[1] / escala - s[i + 2]];
		const [no_comeco, no_fim] = [falta(ajuste.do_lugar, 0), falta(ajuste.ao_lugar, u)];
		for (let i = 0; i <= u; i += 3)
			for (const [k, c] of [[0, 0], [1, 2]])
				s[i + c] += no_comeco[k] + (no_fim[k] - no_comeco[k]) * i / u;
	}
	if (ajuste.no_chao) {
		const empe = anims.parado.giros.sobe[1];
		a.giros.sobe = a.giros.sobe.map((v, i) => i % 3 == 1 ? Math.min(v, empe) : v);
	}
}

for (const [n, [p, orig, repete, ajuste]] of Object.entries(movimentos))
	if (!nosso.no.rapaz.n.extras.gestos[n]) {
		M.acao = n;
		anims[n] = { ...(p == 'mixamo' ? traduzir(mixamo(orig), 'mixamo_com', M, repete, ajuste) : traduzir(pac[p], orig, M, repete, ajuste)), repete };
		if (ajuste)
			conter(anims[n], ajuste);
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
	gestos[n] = Object.keys(anims[n].giros);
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

// Há movimentos que levam a pessoa: pular uma cerca, subir em um muro. Aqui o caminho sai do movimento, que passa a ser feito no lugar, e fica guardado à parte.
// O jogo move o corpo por esse caminho, esticado ou encolhido para o obstáculo de verdade. São amostras, em metros: para a frente e para cima
const AMOSTRAS = 20;
const levam = {};
for (const [n, [, , , ajuste]] of Object.entries(movimentos)) {
	if (!ajuste?.leva)
		continue;
	const a = anims[n];
	const s = a.giros.sobe;
	const u = a.t.length - 1;
	const pe = i => Math.min(...['L', 'R'].map(l => doModelo(corpo(a, i)('Foot.' + l).P)[1])) - doModelo(M.no['Foot.L'].P)[1];
	const sobe = pe(u) > .3 ? pe(u) : 0;
	// o corpo fica onde fica em pé, mesmo que o trecho escolhido comece no meio da corrida
	const [x0, y0, z0] = s;
	const [xp, , zp] = anims.parado.giros.sobe;
	const [x1, y1, z1] = s.slice(u * 3);
	const caminho = a.t.map((_, i) => [(s[i * 3 + 2] - z0) * escala, sobe && sobe * Math.min(1, Math.max(0, (s[i * 3 + 1] - y0) / (y1 - y0)))]);
	caminho.forEach(([frente, alto], i) => {
		s[i * 3] -= (x1 - x0) * i / u + x0 - xp;
		s[i * 3 + 1] -= alto / escala;
		s[i * 3 + 2] -= frente / escala + z0 - zp;
	});
	levam[n] = [0, 1].map(k => [...Array(AMOSTRAS + 1)].map((_, q) => +caminho[Math.round(q * u / AMOSTRAS)][k].toFixed(3)));
}

// Quando a mão gira muito em torno do antebraço, o punho se fecha como papel de bala. O antebraço passa a fazer metade do giro.
// A mão continua no mesmo lugar e virada para o mesmo lado
function dividirTorcao(a) {
	for (const l of ['L', 'R']) {
		const [ante, mao] = ['Forearm.' + l, 'Hand.' + l];
		if (!a.giros[ante] || !a.giros[mao])
			continue;
		const eixo = unir(M.no[mao].local);
		const solta = M.no[mao].n.rotation ?? PARADO;
		for (let i = 0; i < a.t.length; i++) {
			const qa = a.giros[ante].slice(i * 4, i * 4 + 4);
			const qm = a.giros[mao].slice(i * 4, i * 4 + 4);
			const g = mul(qm, inv(solta));
			const lado = g[3] < 0 ? -1 : 1;
			const metade = Math.atan2(lado * g.slice(0, 3).reduce((s, v, k) => s + v * eixo[k], 0), lado * g[3]) / 2;
			const q = [...esc(eixo, Math.sin(metade)), Math.cos(metade)];
			mul(qa, q).forEach((v, k) => a.giros[ante][i * 4 + k] = v);
			mul(inv(q), qm).forEach((v, k) => a.giros[mao][i * 4 + k] = v);
		}
	}
}
Object.values(anims).forEach(dividirTorcao);

// Quem anda mantém os olhos no caminho: o corpo balança, e a cabeça compensa. As animações prontas vêm com a cabeça solta, e algumas olham para o céu.
// O olhar médio de cada uma passa a ser para a frente, e do balanço em volta dele fica só uma parte
function firmarOlhar(a, quanto) {
	const solta = M.no.Head.Q;
	const giros = a.t.map((_, i) => mul(corpo(a, i)('Head').Q, inv(solta)));
	const medio = unir(giros.reduce((s, q) => {
		const lado = q.reduce((r, v, k) => r + v * giros[0][k], 0) < 0 ? -1 : 1;
		return s.map((v, k) => v + q[k] * lado);
	}, [0, 0, 0, 0]));
	giros.forEach((q, i) => {
		const balanco = meio(PARADO, mul(q, inv(medio)), quanto);
		const novo = mul(mul(balanco, giro(['x', -OLHAR.inclina])), solta);
		mul(inv(corpo(a, i)('Neck').Q), novo).forEach((v, k) => a.giros.Head[i * 4 + k] = v);
	});
}
for (const [n, quanto] of Object.entries(OLHAR.balanco))
	firmarOlhar(anims[n], quanto);

// A ponta dos dedos dobra junto com o dedo, um pouco mais, e o punho fecha
const PONTA_ACOMPANHA = tabela('dedos').ponta_acompanha;
for (const a of Object.values(anims))
	for (const [ponta, dedo] of Object.entries(PONTAS))
		if (a.giros[dedo] && M.no[ponta]) {
			const solta = M.no[dedo].n.rotation ?? PARADO;
			a.giros[ponta] = a.t.flatMap((_, i) => meio(PARADO, mul(inv(solta), a.giros[dedo].slice(i * 4, i * 4 + 4)), PONTA_ACOMPANHA));
		}

// Por último, porque acompanham o resultado dos outros
for (const [n, a] of Object.entries(anims))
	for (const [m, dobra] of Object.entries(MEIOS))
		if (a.giros[dobra]) {
			const solta = M.no[dobra].n.rotation ?? PARADO;
			a.giros[m] = a.t.flatMap((_, i) => meio(solta, a.giros[dobra].slice(i * 4, i * 4 + 4), QUANTO));
			gestos[n]?.push(m);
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
// de onde veio cada movimento, para a ficha do Modo Editor
const nomeDoPacote = p => p == 'mixamo' ? 'Mixamo' : 'Quaternius ' + p;
const origem = Object.fromEntries(Object.entries(movimentos).filter(([n]) => !gestos[n]).map(([n, [p, animacao]]) => [n, nomeDoPacote(p) + ': ' + animacao.split('/').at(-1)]));
const passosPorRumo = Object.fromEntries(Object.keys(anims).filter(n => PASSOS_POR_RUMO.test(n)).map(n => [n, vel(n)]));
const extras = { movimentos: { conjunto, ...origem }, gestos, levam, passos_por_rumo: passosPorRumo, ...(anims.andar_agachado && { passo_agachado: vel('andar_agachado') }), passo_andando: vel('andar'), passo_correndo: vel('correr'), passo_carregando: vel('carregar_andar') };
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
