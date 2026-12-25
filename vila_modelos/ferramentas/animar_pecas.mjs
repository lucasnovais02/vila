// Dá os movimentos a uma peça de pessoa: as animações prontas, e os nossos gestos e poses, acertados para o tamanho do corpo dela.
// É chamado pelo fazer_pecas.mjs, e grava no mesmo arquivo, em vila_modelos/pessoas/.
// A postura e o conjunto de animações são do tipo de corpo, em tabelas/corpos.json. Um modelo pode ter outro conjunto, na coluna "movimentos" do modelos.json.
// Para experimentar outro conjunto: node vila_modelos/ferramentas/animar_pecas.mjs nome quaternius. Depois, refazer a peça com fazer_pecas.mjs, porque o arquivo só cresce
import fs from 'node:fs';
import path from 'node:path';
import { dobras, nosDosDedos, paraANossa } from './dedos_gravados.mjs';
import { RAIZ, linhagem, tabela } from './tabelas.mjs';
import { PACOTES, conjuntoDeMovimentos, arco, unir, mul, inv, rot, som, sub, esc, ler, passo } from './animacoes_prontas.mjs';
import { gravar } from './glb.mjs';
import { assentar } from './assentar.mjs';
import { MEIOS, QUANTO } from './meia_dobra.mjs';
import { PONTAS } from './pontas_dos_dedos.mjs';
import { dobrarMao } from './dobrar_maos.mjs';
import { fileiraDo, SOLTOS } from './trocar_maos.mjs';
import { accad } from './accad.mjs';
import { catprisbrey } from './catprisbrey.mjs';
import { explosive } from './explosive.mjs';
import { kalungis } from './kalungis.mjs';
import { mixamo } from './mixamo.mjs';
import { MODELOS } from './abrir_pessoa.mjs';
const QUADROS = 30; // poses gravadas por segundo
const TROCA_DE_PERNA = 12; // quadros para cada lado em que a altura do quadril é suavizada, para não haver tranco quando o peso muda de perna
const CORPOS = tabela('corpos');
const POSTURAS = tabela('posturas');
const OLHAR = tabela('olhar');

// passos para um rumo que não é a frente: a rapidez conta o pé indo para qualquer lado
const PASSOS_POR_RUMO = /^(guarda_|armado_(frente|tras|esquerda|direita)$|andar_(agachado_)?(tras|esquerda|direita)$|carregar_andar_(tras|esquerda|direita)$)/;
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

// cada osso do modelo gira, no espaço, o mesmo que o do pacote girou desde o repouso. "de" e "ate" cortam um trecho, em segundos, "virar" é para o que veio de costas, "gira", em graus, para o que veio de lado, e "vira_cotovelo", para o que dobra o cotovelo para fora
const MEIA_VOLTA = [0, 1, 0, 0];
const BRACO = /^(Clavicle|UpperArm|Forearm|Hand|Fingers|Thumb)\./;
const BRACO_ATRAS = .5; // quanto para trás o braço precisa ir, no rumo do peito, para perder toda a abertura
const BRACO_LEVANTADO = .5; // cosseno: a partir de 60° do "para baixo" do peito, o braço não leva mais a abertura da postura
function traduzir(pac, nome, M, repete, { de = 0, ate, virar, gira = 0, vira, vira_cotovelo, espelha, ao_contrario } = {}) {
	const reto = alinhar(M, pac);
	const k = proporcao(M, pac);
	const an = canais(pac, nome);
	const pai = pais(pac);
	const dura = (ate ?? an.dur) - de;
	const n = Math.max(2, Math.round(dura * QUADROS) + 1);
	const t = [...Array(n)].map((_, i) => dura * i / (n - 1));
	const r = {};
	const pes = { ball_l: [], ball_r: [] };
	const dosDedos = { L: nosDosDedos(pac, 'l'), R: nosDosDedos(pac, 'r') };
	const dedos = { L: [], R: [] };
	for (const q of t.map(x => de + (ao_contrario ? dura - x : x))) {
		const G = {};
		const onde = o => G[o] ??= (() => {
			const p = pai[o] ? onde(pai[o]) : { P: [0, 0, 0], Q: virar ? MEIA_VOLTA : giro(['y', gira * Math.PI / 180]) };
			const x = pac.no[o];
			const fixo = /^root$/i.test(o);
			return { P: som(p.P, rot(p.Q, (!fixo && an.em(o, 'translation', q)) || x.local)), Q: mul(p.Q, (!fixo && an.em(o, 'rotation', q)) || x.n.rotation || PARADO) };
		})();
		const T = {};
		let peito = PARADO;
		const semPostura = {};
		for (const [osso, [o]] of M.lista) {
			const g = mul(onde(o).Q, inv(pac.no[o].Q));
			const p = /^carregar|^segurar/.test(M.acao) && /Arm|arm/.test(osso) ? 0 : M.postura[osso];
			T[osso] = mul(p && !(nome == 'mixamo_com' && osso == 'Head') ? mul(g, p) : g, reto[osso]);
			if (p && osso == 'Chest')
				peito = mul(mul(g, p), inv(g));
			if (p && BRACO.test(osso))
				semPostura[osso] = mul(g, reto[osso]);
		}
		// a postura abre o braço caído; o braço levantado para trás faz só o que o movimento manda. Para o lado, a abertura fica: sem ela o cotovelo torce
		for (const l of ['L', 'R']) {
			const [braco, ante] = ['UpperArm.' + l, 'Forearm.' + l];
			if (!semPostura[braco])
				continue;
			const baixo = unir(rot(mul(T.Chest, inv(M.no.Chest.Q)), BAIXO));
			const rumo = unir(rot(mul(semPostura[braco], inv(M.no[braco].Q)), sub(M.no[ante].P, M.no[braco].P)));
			const caido = Math.min(1, Math.max(0, (baixo.reduce((r, v, k) => r + v * rumo[k], 0) - BRACO_LEVANTADO) / (1 - BRACO_LEVANTADO)));
			const noPeito = rot(inv(mul(T.Chest, inv(M.no.Chest.Q))), rumo);
			const atras = Math.min(1, Math.max(0, -noPeito[2] / BRACO_ATRAS));
			T[braco] = meio(semPostura[braco], T[braco], 1 - atras * (1 - caido));
		}
		// os braços vão junto quando a postura inclina o peito: sem isso, o peito ia para trás e o braço ficava onde estava
		for (const [osso] of M.lista)
			if (BRACO.test(osso))
				T[osso] = mul(peito, T[osso]);
		if (vira_cotovelo)
			for (const l of ['L', 'R'])
				virarCotovelo(T, M, l);
		if (M.ombro)
			acompanharOmbro(T, M);
		if (espelha)
			espelhar(T, M);
		for (const [osso] of M.lista)
			(r[osso] ??= []).push(...mul(inv(T[M.pai[osso]] ?? M.no[M.pai[osso]].Q), T[osso]));
		for (const [l, nos] of Object.entries(dosDedos))
			if (nos)
				dedos[espelha ? { L: 'R', R: 'L' }[l] : l].push(dobras(onde('hand_' + l.toLowerCase()).P, nos, o => onde(o).P, l.toLowerCase()));
		const q0 = M.e.quadril;
		const andou = esc(sub(onde('pelvis').P, pac.no.pelvis.P), k);
		(r.sobe ??= []).push(...som(M.no[q0].local, espelha ? [-andou[0], andou[1], andou[2]] : andou));
		for (const p in pes)
			pes[p].push(onde(p).P);
	}
	// se a animação anda de verdade, o pé no chão não se mexe, e a rapidez é a do corpo. Nos passos para um rumo, em qualquer direção do chão
	const [x0, , z0] = r.sobe.slice(0, 3), [x1, , z1] = r.sobe.slice(-3);
	const avanco = (PASSOS_POR_RUMO.test(M.acao) ? Math.hypot(x1 - x0, z1 - z0) : z1 - z0) / dura;
	// quem repete fica no lugar: o jogo é que move a pessoa
	if (repete) {
		const s = r.sobe;
		const u = s.length - 3;
		for (const c of [0, 1, 2]) {
			const d = s[u + c] - s[c];
			for (let i = 0; i < n; i++)
				s[i * 3 + c] -= d * i / (n - 1);
		}
		// um trecho cortado não acaba na pose em que começou: a diferença se espalha pelo trecho, e a volta não dá tranco
		if (ate)
			for (const [osso, v] of Object.entries(r).filter(([o]) => o != 'sobe')) {
				const falta = mul(v.slice(0, 4), inv(v.slice(-4)));
				r[osso] = [...Array(n)].flatMap((_, i) => mul(meio(PARADO, falta, i / (n - 1)), v.slice(i * 4, i * 4 + 4)));
			}
	}
	// rapidez em que o pé não desliza: a de um pé para trás enquanto está no chão
	const chao = Math.min(...Object.values(pes).flat().map(p => p[1]));
	const anda = Object.values(pes).flatMap(v => v.slice(1).map((p, i) => [p, v[i]]).filter(([a, b]) => a[1] < chao + .03 && b[1] < chao + .03).map(([a, b]) => (PASSOS_POR_RUMO.test(M.acao) ? Math.hypot(b[0] - a[0], b[2] - a[2]) : b[2] - a[2]) / (dura / (n - 1)))).sort((a, b) => a - b);
	return { t, dedos, giros: r, rapidez: (anda[anda.length >> 1] ?? 0) * k + avanco, viradas: vira && giroDaRaiz(t.map(x => an.em('root', 'rotation', x + de))) };
}

// "vira": o giro da raiz não entra no movimento, porque quem vira a pessoa é o jogo. Aqui fica quanto dele já foi, quadro a quadro, de 0 a 1
function giroDaRaiz(giros) {
	const graus = giros.map(q => Math.atan2(...[0, 2].map(c => rot(q, [0, 0, 1])[c])));
	for (let i = 1; i < graus.length; i++)
		graus[i] += Math.round((graus[i - 1] - graus[i]) / (2 * Math.PI)) * 2 * Math.PI;
	return graus.map(g => +((g - graus[0]) / (graus.at(-1) - graus[0])).toFixed(3));
}

// O que a esquerda faz, a direita passa a fazer
const noEspelho = q => [q[0], -q[1], -q[2], q[3]];
function espelhar(T, M) {
	const antes = { ...T };
	for (const osso in antes) {
		const outro = osso.replace(/\.[LR]$/, l => l == '.L' ? '.R' : '.L');
		T[osso] = mul(noEspelho(mul(antes[outro], inv(M.no[outro].Q))), M.no[osso].Q);
	}
}

// Nos movimentos de fora e nos gestos, para o corpo com "ombro_acompanha" em modelos.json: quando o braço passa de "desde" radianos do peito para baixo,
// a clavícula sobe "quanto" do resto, na direção do braço, e o braço continua apontando para o mesmo lugar.
// Numa pessoa, a escápula faz cerca de um terço da subida do braço. Sem isso, todo o giro cai na junta do ombro, e a pele dela murcha.
function acompanharOmbro(T, M) {
	const cruz = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
	const baixo = unir(rot(mul(T.Chest ?? M.no.Chest.Q, inv(M.no.Chest.Q)), BAIXO));
	for (const l of ['L', 'R']) {
		const [clavicula, braco, ante] = ['Clavicle.', 'UpperArm.', 'Forearm.'].map(o => o + l);
		if (!T[braco] || !T[clavicula])
			continue;
		const rumo = unir(rot(mul(T[braco], inv(M.no[braco].Q)), sub(M.no[ante].P, M.no[braco].P)));
		const altura = Math.acos(Math.max(-1, Math.min(1, baixo.reduce((r, v, k) => r + v * rumo[k], 0))));
		const a = Math.max(0, altura - M.ombro.desde) * M.ombro.quanto;
		const eixo = cruz(baixo, rumo);
		if (!a || Math.hypot(...eixo) < 1e-6)
			continue;
		T[clavicula] = mul([...esc(unir(eixo), Math.sin(a / 2)), Math.cos(a / 2)], T[clavicula]);
	}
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
				T[ombro] = M.ombro ? M.no[ombro].Q : mul(subirOmbro(D[p], osso.at(-1)), M.no[ombro].Q);
			}
			T[osso] = mul(D[p], ponta ? mul(arco(sub(M.no[ponta].P, M.no[osso].P), BAIXO), M.no[osso].Q) : M.no[osso].Q);
		}
		for (const l of ['L', 'R'])
			if (T['Forearm.' + l])
				virarCotovelo(T, M, l);
		if (M.ombro)
			acompanharOmbro(T, M);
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
M.postura = Object.fromEntries(Object.entries(POSTURAS[MODELOS[nome].postura ?? tipo.postura]).map(([o, g]) => [o, giro(g)]));
M.lista = Object.entries(e.ossos);
M.ombro = MODELOS[nome].ombro_acompanha;
const caixas = J.meshes.flatMap(m => m.primitives.map(p => J.accessors[p.attributes.POSITION]));
const pe = Math.min(...caixas.map(a => a.min[1]));
// o pescoço (o osso Head, no corte) fica na altura do tipo de corpo, qualquer que seja o cabelo. Medir pelo topo da cabeça encolhia quem tem coque alto
const escala = tipo.altura_do_pescoco / (M.no.Head.P[1] - pe);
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
	if (ajuste.desce) // em metros: o movimento foi gravado com a pessoa já no alto
		a.giros.sobe = a.giros.sobe.map((v, i) => i % 3 == 1 ? v - ajuste.desce / escala : v);
	if (ajuste.no_chao) {
		const empe = anims.parado.giros.sobe[1];
		a.giros.sobe = a.giros.sobe.map((v, i) => i % 3 == 1 ? Math.min(v, empe) : v);
	}
}

// os pacotes com um arquivo por movimento
const LEITORES = { accad, catprisbrey, explosive, kalungis };

// Cada ator tem os ombros em uma altura, e copiar o ângulo deles derruba os nossos. Para o corpo com "nivela_ombro", em modelos.json:
// a clavícula guarda só o quanto se mexeu desde o ator em pé e parado, e parte do nosso parado. O braço continua virado para onde estava.
// "em_pe", em accad.json: a gravação e o trecho em que o ator está em pé e parado
const mediaDosGiros = v => {
	let s = [0, 0, 0, 0];
	for (let i = 0; i < v.length; i += 4)
		s = som(s, v.slice(i, i + 4).map(x => x * (v[i] * v[0] + v[i + 1] * v[1] + v[i + 2] * v[2] + v[i + 3] * v[3] < 0 ? -1 : 1)));
	return unir(s);
};
const emPe = {};
function nivelarOmbro(a, orig) {
	const ator = orig.split('/')[0];
	const { em, de, ate } = tabela('accad')[ator].em_pe;
	const solto = emPe[ator] ??= traduzir(accad(em), em, M, false, { de, ate }).giros;
	for (const l of ['L', 'R']) {
		const [clavicula, braco] = ['Clavicle.' + l, 'UpperArm.' + l];
		const [nosso, dele] = [anims.parado.giros, solto].map(g => mediaDosGiros(g[clavicula]));
		for (let i = 0; i < a.t.length; i++) {
			const q = corpo(a, i)(braco).Q;
			mul(mul(a.giros[clavicula].slice(i * 4, i * 4 + 4), inv(dele)), nosso).forEach((v, k) => a.giros[clavicula][i * 4 + k] = v);
			virarPara(a, i, braco, q);
		}
	}
}
// "bracos_de": [conjunto, movimento, de, ate]. As pernas e o tronco ficam, e os braços passam a ser os daquele movimento, no compasso das pernas daqui.
// De e ate são partes do movimento, de 0 a 1, em que os braços vão chegando. Ao contrário, [.7, .1], vão embora. Sem os dois, são sempre os de lá
const MIXAMO = ['mixamo', 'mixamo_2'];
const lerMovimento = ([p, orig, repete, ajuste]) => MIXAMO.includes(p) ? traduzir(mixamo(orig, p), 'mixamo_com', M, repete, ajuste) : traduzir(LEITORES[p]?.(orig) ?? pac[p], orig, M, repete, ajuste);
const passada = (a, i) => corpo(a, i)('Foot.L').P[2] - corpo(a, i)('Foot.R').P[2];
const QUANDOS = 60; // em quantos pontos da passada se procura o que mais combina
function trocarBracos(a, acao, [deOnde, qual, de, ate]) {
	const m = conjuntoDeMovimentos(deOnde)[qual];
	const outro = lerMovimento(m);
	if (m[3]?.abre_bracos)
		abrirBracos(outro, m[3].abre_bracos);
	const volta = (acao == qual || a.repete ? a : anims[qual]).t.at(-1);
	const u = outro.t.length - 1;
	const quadro = parte => (parte - Math.floor(parte)) * u;
	const peso = a.t.map(t => {
		const x = de == null ? 1 : Math.min(1, Math.max(0, (t / a.t.at(-1) - de) / (ate - de)));
		return x * x * (3 - 2 * x);
	});
	const [daqui, dela] = [a.t.map((_, i) => passada(a, i)), outro.t.map((_, i) => passada(outro, i))];
	const combina = f => a.t.reduce((s, t, i) => s + peso[i] * daqui[i] * dela[Math.round(quadro(t / volta + f))], 0);
	const fase = [...Array(QUANDOS)].map((_, k) => k / QUANDOS).reduce((x, y) => combina(y) > combina(x) ? y : x);
	for (const o of Object.keys(a.giros).filter(o => BRACO.test(o)))
		a.t.forEach((t, i) => {
			const q = quadro(t / volta + fase);
			const k = Math.min(u - 1, Math.floor(q));
			const de = meio(outro.giros[o].slice(k * 4, k * 4 + 4), outro.giros[o].slice(k * 4 + 4, k * 4 + 8), q - k);
			meio(a.giros[o].slice(i * 4, i * 4 + 4), de, peso[i]).forEach((v, c) => a.giros[o][i * 4 + c] = v);
		});
}
// "fecha_a_mao": o ACCAD não grava dedos. De 0, solta, a 1, em punho
function fecharAMao(a, quanto) {
	const [de, ate] = tabela('maos')[MODELOS[nome].mao].fecha_entre;
	for (const l of ['L', 'R'])
		a.giros['Fingers.' + l] = a.t.flatMap(() => mul(M.no['Fingers.' + l].n.rotation ?? PARADO, giro(['x', (de + (ate - de) * quanto) * Math.PI / 180])));
}
// "macio", em quadros: mistura cada quadro com os vizinhos. Para a gravação em que o membro atravessa o golpe em um quadro só. Só em movimento que não repete
function amaciar(a, quadros) {
	const u = a.t.length - 1;
	const ate = Math.ceil(quadros * 3);
	for (const [osso, v] of Object.entries(a.giros)) {
		const n = osso == 'sobe' ? 3 : 4;
		a.giros[osso] = a.t.flatMap((_, i) => {
			const aqui = v.slice(i * n, i * n + n);
			const soma = aqui.map(() => 0);
			let pesos = 0;
			const longe = Math.min(ate, i, u - i); // nas pontas, a pose fica: é a da guarda
			for (let k = -longe; k <= longe; k++) {
				const p = Math.exp(-(k * k) / (2 * quadros * quadros));
				const x = v.slice((i + k) * n, (i + k) * n + n);
				const s = n == 4 && x.reduce((t, y, j) => t + y * aqui[j], 0) < 0 ? -p : p;
				x.forEach((y, j) => soma[j] += y * s);
				pesos += p;
			}
			const tamanho = n == 4 ? Math.hypot(...soma) : pesos;
			return soma.map(y => y / tamanho);
		});
	}
}
// "abaixa", em metros: o quadril desce, os joelhos dobram o que falta, e os pés ficam onde estavam. Para o passo gravado mais alto que a pose de parado da mesma postura.
// "assenta_os_pes": e cada pé encosta no chão. Só para quem está parado, com os pés deitados
function abaixar(a, metros, assenta) {
	const pes = a.t.map((_, i) => ['L', 'R'].map(l => {
		const g = corpo(a, i);
		return sub(g('Foot.' + l).P, [0, assenta ? g('Toe.' + l).P[1] - M.no['Toe.' + l].P[1] : 0, 0]);
	}));
	a.giros.sobe = a.giros.sobe.map((v, i) => i % 3 == 1 ? v - metros / escala : v);
	pes.forEach((alvos, i) => ['L', 'R'].forEach((l, k) => alcancar(a, i, ['Thigh.' + l, 'Shin.' + l, 'Foot.' + l], alvos[k])));
}
// "balanca", em graus: cada braço vai à frente com a perna do outro lado. Para a gravação em que os braços ficam congelados
function balancarBracos(a, graus) {
	const passos = a.t.map((_, i) => passada(a, i));
	const maior = Math.max(...passos.map(Math.abs));
	a.t.forEach((_, i) => ['L', 'R'].forEach(l => {
		const braco = corpo(a, i)('UpperArm.' + l).Q;
		virarPara(a, i, 'UpperArm.' + l, mul(giro(['x', (l == 'L' ? 1 : -1) * graus * passos[i] / maior * Math.PI / 180]), braco));
	}));
}
for (const [n, [p, orig, repete, ajuste]] of Object.entries(movimentos))
	if (!nosso.no.rapaz.n.extras.gestos[n]) {
		M.acao = n;
		anims[n] = { ...lerMovimento([p, orig, repete, ajuste]), repete };
		if (p == 'accad' && MODELOS[nome].nivela_ombro)
			nivelarOmbro(anims[n], orig);
		if (ajuste)
			conter(anims[n], ajuste);
		if (ajuste?.bracos_de)
			trocarBracos(anims[n], n, ajuste.bracos_de);
		if (ajuste?.fecha_a_mao)
			fecharAMao(anims[n], ajuste.fecha_a_mao);
		if (ajuste?.abre_bracos)
			abrirBracos(anims[n], ajuste.abre_bracos);
		if (ajuste?.macio)
			amaciar(anims[n], ajuste.macio);
		if (ajuste?.abaixa)
			abaixar(anims[n], ajuste.abaixa, ajuste.assenta_os_pes);
		if (ajuste?.balanca)
			balancarBracos(anims[n], ajuste.balanca);
		if (ajuste?.em_pe)
			porEmPe(anims[n], ajuste.em_pe);
		if (ajuste?.joelho_firme)
			firmarJoelho(anims[n], ajuste.joelho_firme);
	}

// "entre", para quando nenhuma gravação sai de uma pose nossa e chega na outra: a passagem é construída. O quadril vai de uma à outra, o tronco se inclina no meio, e os pés ficam no chão, um de cada vez.
// [de, ate]: os dois movimentos. dura: em segundos. inclina: em graus. passo: quanto o pé sobe ao mudar de lugar, em metros
const VEZ_DO_PE = { L: [.1, .55], R: [.4, .85] }; // em que parte da passagem cada um muda de lugar
function ligarPoses(a, { entre: [de, ate], dura, inclina, passo }) {
	const suave = (x, [p, q] = [0, 1]) => { const u = Math.min(1, Math.max(0, (x - p) / (q - p))); return u * u * (3 - 2 * u); };
	const n = Math.round(dura * QUADROS);
	const [A, B] = [anims[de], anims[ate]];
	a.t = [...Array(n + 1)].map((_, i) => dura * i / n);
	const giros = {};
	for (const o of Object.keys(A.giros).filter(o => B.giros[o]))
		giros[o] = a.t.flatMap((_, i) => {
			const s = suave(i / n);
			return o == 'sobe' ? A.giros.sobe.slice(0, 3).map((v, k) => v + (B.giros.sobe[k] - v) * s) : meio(A.giros[o].slice(0, 4), B.giros[o].slice(0, 4), s);
		});
	a.giros = giros;
	const [antes, depois] = [corpo(A, 0), corpo(B, 0)];
	a.t.forEach((_, i) => {
		const x = i / n;
		const cai = inclina * Math.sin(Math.PI * x) * Math.PI / 180;
		for (const o of ['Spine', 'Chest'])
			virarPara(a, i, o, mul(giro(['x', cai / 2]), corpo(a, i)(o).Q));
		for (const l of ['L', 'R']) {
			const pe = 'Foot.' + l;
			const s = suave(x, VEZ_DO_PE[l]);
			const [p, q] = [antes(pe), depois(pe)];
			const onde = p.P.map((v, k) => v + (q.P[k] - v) * s);
			onde[1] += passo / escala * Math.sin(Math.PI * s);
			alcancar(a, i, ['Thigh.' + l, 'Shin.' + l, pe], onde);
			virarPara(a, i, pe, meio(p.Q, q.Q, s));
		}
	});
}
for (const [n, [, , , ajuste]] of Object.entries(movimentos))
	if (ajuste?.entre)
		ligarPoses(anims[n], ajuste);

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

// ---------- pele no chão: para o corpo com "pele_no_chao" em modelos.json.
// O osso pode estar acima do chão e a pele não: a canela de quem cai, o joelho de quem levanta, a ponta do pé de quem pula.
// Em cada quadro, se alguma pele fica abaixo do chão, o corpo sobe o que falta, como quem fica na ponta dos pés.
// Fica de fora o movimento com "fora_do_chao" em animacoes.json: quem sobe parede ou escada deixa o chão para trás.
// Com "no_chao", o corpo continua sem subir mais que em pé.
const AMOSTRA_DA_PELE = 3; // um ponto da pele a cada tantos basta
function peleDosOssos() {
	const pele = new Map();
	for (const m of J.meshes)
		for (const pr of m.primitives) {
			if (pr.attributes.JOINTS_0 == null)
				continue;
			const nomes = J.skins[0].joints.map(i => J.nodes[i].name);
			const P = M.dados(pr.attributes.POSITION), O = M.dados(pr.attributes.JOINTS_0), W = M.dados(pr.attributes.WEIGHTS_0);
			for (let v = 0; v < P.length / 3; v += AMOSTRA_DA_PELE) {
				let k = 0;
				for (let c = 1; c < 4; c++)
					if (W[v * 4 + c] > W[v * 4 + k])
						k = c;
				const osso = fileiraDo(nomes[O[v * 4 + k]]);
				const o = MEIOS[osso] ?? osso;
				if (M.no[o])
					(pele.get(o) ?? pele.set(o, []).get(o)).push([P[v * 3], P[v * 3 + 1], P[v * 3 + 2]]);
			}
		}
	return pele;
}
if (MODELOS[nome].pele_no_chao) {
	const pele = peleDosOssos();
	for (const [n, a] of Object.entries(anims)) {
		const ajuste = movimentos[n]?.[3] ?? {};
		if (!a.giros.sobe || ajuste.fora_do_chao)
			continue;
		const empe = anims.parado.giros.sobe[1];
		for (let i = 0; i < a.t.length; i++) {
			const g = corpo(a, i);
			let baixo = Infinity;
			for (const [o, pontos] of pele) {
				const { P, Q } = g(o);
				const q = mul(Q, inv(M.no[o].Q));
				for (const v of pontos)
					baixo = Math.min(baixo, P[1] + rot(q, sub(v, M.no[o].P))[1]);
			}
			if (baixo < pe) {
				const y = a.giros.sobe[i * 3 + 1] + pe - baixo;
				a.giros.sobe[i * 3 + 1] = ajuste.no_chao ? Math.max(a.giros.sobe[i * 3 + 1], Math.min(y, empe)) : y;
			}
		}
	}
}

// o osso passa a ter este giro no espaço, seja qual for o de quem está acima dele
function virarPara(a, i, o, q) {
	mul(inv(corpo(a, i)(M.pai[o]).Q), q).forEach((v, k) => a.giros[o][i * 4 + k] = v);
}

// Quem tem costas largas não encosta o braço no corpo. É o "abre_bracos" do animacoes.json, em graus: o braço se afasta, e o antebraço continua caído como estava
function abrirBracos(a, graus) {
	for (let i = 0; i < a.t.length; i++)
		for (const [l, s] of [['L', 1], ['R', -1]]) {
			const [braco, ante] = ['UpperArm.' + l, 'Forearm.' + l].map(o => corpo(a, i)(o).Q);
			virarPara(a, i, 'UpperArm.' + l, mul(giro(['z', s * graus * Math.PI / 180]), braco));
			virarPara(a, i, 'Forearm.' + l, ante);
		}
}

// Um parado feito para um corpo fino, posto em pé em um corpo largo. É o "em_pe" do animacoes.json, e o balanço do movimento continua.
// pes: metros que cada pé vai para fora. joelhos: em graus, quanto dobra a perna que segura o peso.
// tronco: em graus, a inclinação média, contada da pose do desenho; mais é para a frente. Os braços continuam caídos como estavam
function porEmPe(a, { pes, joelhos, tronco }) {
	const graus = Math.PI / 180;
	const inclina = (q, n) => Math.atan2(n[2] - q[2], n[1] - q[1]);
	const antes = a.t.map((_, i) => {
		const g = corpo(a, i);
		return Object.fromEntries(Object.keys(e.ossos).map(o => [o, { P: g(o).P, Q: g(o).Q }]));
	});
	const media = f => antes.reduce((s, x, i) => s + f(x, i), 0) / antes.length;
	const falta = inclina(M.no.Hips.P, M.no.Neck.P) + tronco * graus - media(x => inclina(x.Hips.P, x.Neck.P));
	antes.forEach((x, i) => {
		virarPara(a, i, 'Spine', mul(giro(['x', falta]), x.Spine.Q));
		virarPara(a, i, 'Chest', mul(giro(['x', falta]), x.Chest.Q));
		for (const l of ['L', 'R'])
			virarPara(a, i, 'UpperArm.' + l, x['UpperArm.' + l].Q);
	});
	const pernas = [['L', 1], ['R', -1]].map(([l, s]) => ({ s, ossos: ['Thigh.', 'Shin.', 'Foot.'].map(o => o + l) }));
	const alvo = (x, { s, ossos }) => som(x[ossos[2]].P, [s * pes / escala, 0, 0]);
	const tamanho = (p, q) => Math.hypot(...sub(M.no[p].P, M.no[q].P));
	const sobe = antes.map(x => Math.min(...pernas.map(p => {
		const [A, B] = [tamanho(p.ossos[0], p.ossos[1]), tamanho(p.ossos[1], p.ossos[2])];
		const estica = Math.sqrt(A * A + B * B + 2 * A * B * Math.cos(joelhos * graus));
		const [dx, dy, dz] = sub(x[p.ossos[0]].P, alvo(x, p));
		return Math.sqrt(estica * estica - dx * dx - dz * dz) - dy;
	})));
	// o movimento repete: o último quadro é o primeiro, e a conta dá a volta
	const volta = sobe.length - 1;
	antes.forEach((_, i) => {
		let soma = 0;
		for (let k = -TROCA_DE_PERNA; k <= TROCA_DE_PERNA; k++)
			soma += sobe[(i + k + volta) % volta];
		a.giros.sobe[i * 3 + 1] += soma / (2 * TROCA_DE_PERNA + 1);
	});
	antes.forEach((x, i) => pernas.forEach(p => alcancar(a, i, p.ossos, alvo(x, p))));
}

// "joelho_firme", em graus: até quanto dobra o joelho que recebe o peso. O ator do ACCAD dobra 40 a cada passo, e parecia um tropeço.
// O quadril sobe o que falta, e os dois pés ficam onde estavam
function firmarJoelho(a, graus) {
	const PE_NO_CHAO = .05; // metros que o tornozelo pode estar acima do mais baixo e ainda levar peso
	const pernas = ['L', 'R'].map(l => ['Thigh.', 'Shin.', 'Foot.'].map(o => o + l));
	const antes = a.t.map((_, i) => pernas.map(p => p.map(o => corpo(a, i)(o).P)));
	const baixo = Math.min(...antes.flat().map(p => p[2][1]));
	const tamanho = v => Math.hypot(...v);
	const falta = antes.map(duas => {
		// leva o peso o pé que está no chão; com os dois, o da frente
		const [apoio] = duas.filter(p => p[2][1] - baixo < PE_NO_CHAO / escala).sort((p, q) => q[2][2] - p[2][2]);
		if (!apoio)
			return 0;
		const [A, B] = [tamanho(sub(apoio[1], apoio[0])), tamanho(sub(apoio[2], apoio[1]))];
		const estica = Math.sqrt(A * A + B * B + 2 * A * B * Math.cos(graus * Math.PI / 180));
		const [dx, dy, dz] = sub(apoio[0], apoio[2]);
		return Math.max(0, Math.sqrt(Math.max(0, estica * estica - dx * dx - dz * dz)) - dy);
	});
	const u = falta.length - 1;
	const vizinho = k => a.repete ? falta[((k % u) + u) % u] : falta[Math.min(u, Math.max(0, k))];
	falta.forEach((_, i) => {
		let [soma, peso] = [0, 0];
		for (let k = -6; k <= 6; k++) {
			const p = Math.exp(-k * k / 8);
			soma += vizinho(i + k) * p;
			peso += p;
		}
		a.giros.sobe[i * 3 + 1] += soma / peso;
	});
	antes.forEach((duas, i) => duas.forEach((p, k) => alcancar(a, i, pernas[k], p[2])));
}

// leva a mão, ou o pé, até o alvo, dobrando só as duas juntas acima. A ponta continua virada para o mesmo lado
const osDoBraco = l => ['UpperArm.' + l, 'Forearm.' + l, 'Hand.' + l];
function alcancar(a, i, [ou, of, oh], alvo) {
	const g = corpo(a, i);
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
	por(ou, mul(inv(g(M.pai[ou]).Q), qu));
	por(of, mul(inv(qu), qf));
	por(oh, mul(inv(qf), H.Q));
}

const maos = (a, i) => ['L', 'R'].map(l => doModelo(corpo(a, i)('Hand.' + l).P));
const media = (a, f) => {
	const n = a.t.length;
	const v = [...Array(n)].map((_, i) => f(i));
	return v[0].map((_, k) => v.reduce((s, x) => s + x[k], 0) / n);
};

const MAO_NA_COXA = .115; // metros do pulso de quem está sentado até o osso da coxa
{
	const a = anims.sentado;
	const m = media(a, i => doModelo(corpo(a, i)(e.quadril).P));
	const d = [0, CONTATO.quadril_sentado[0] - m[1], CONTATO.quadril_sentado[1] - m[2]];
	a.giros.sobe = a.giros.sobe.map((v, i) => v + d[i % 3] / escala);
	// "senta": sentar e levantar, do mesmo pacote do sentado, acabam e começam no mesmo ponto do banco que ele. Em pé, a altura é a de quem está em pé
	const quadril = [a.giros.sobe[1], anims.parado.giros.sobe[1]];
	for (const [n, [, , , ajuste]] of Object.entries(movimentos)) {
		if (!ajuste?.senta)
			continue;
		const s = anims[n].giros.sobe;
		const [baixo, alto] = [Math.min(s[1], s.at(-2)), Math.max(s[1], s.at(-2))];
		anims[n].giros.sobe = s.map((v, i) => i % 3 == 1 ? quadril[0] + (v - baixo) * (quadril[1] - quadril[0]) / (alto - baixo) : v + d[i % 3] / escala);
	}
	// o banco tem a mesma altura para todos: a perna mais comprida de quem tem "proporcao" dobra um pouco mais, em vez de o pé entrar no chão.
	// O joelho sobe com isso, e a mão que ficava por cima da coxa sobe também
	if (MODELOS[nome].proporcao)
		for (const n of ['sentado', ...Object.keys(movimentos).filter(n => movimentos[n][3]?.senta)])
			for (let i = 0; i < anims[n].t.length; i++)
				for (const l of ['.L', '.R']) {
					const pe = corpo(anims[n], i)('Foot' + l).P;
					if (pe[1] < M.no['Foot' + l].P[1])
						alcancar(anims[n], i, ['Thigh' + l, 'Shin' + l, 'Foot' + l], [pe[0], M.no['Foot' + l].P[1], pe[2]]);
					const g = corpo(anims[n], i);
					const [coxa, joelho, mao] = ['Thigh', 'Shin', 'Hand'].map(o => g(o + l).P);
					const deitada = 1 - Math.min(1, Math.abs(unir(sub(joelho, coxa))[1]) / .7); // em pé, a mão desce ao lado da coxa, e não por cima
					const t = Math.min(1, Math.max(0, (mao[2] - coxa[2]) / (joelho[2] - coxa[2] || 1)));
					const falta = coxa[1] + (joelho[1] - coxa[1]) * t + MAO_NA_COXA / escala - mao[1];
					if (falta > 0 && deitada > 0)
						alcancar(anims[n], i, osDoBraco(l.slice(1)), [mao[0], mao[1] + falta * deitada, mao[2]]);
				}
}

// "afasta_a_mao", em "proporcao": quanto a mão direita sai do caminho no meio do gesto, em metros, para fora, para cima e para a frente. A coxa mais alta ficava onde a lâmina passa
for (const [n, quanto] of Object.entries(MODELOS[nome].proporcao?.afasta_a_mao ?? {})) {
	const a = anims[n];
	for (let i = 0; i < a.t.length; i++) {
		const mao = corpo(a, i)('Hand.R').P;
		const vai = Math.sin(Math.PI * a.t[i] / a.t.at(-1));
		alcancar(a, i, osDoBraco('R'), som(mao, quanto.map((x, k) => (k ? x : -x) * vai / escala)));
	}
}

{
	const a = anims.segurar;
	const [x, y, z] = CONTATO.maos_na_grande;
	const m = media(a, i => doModelo(corpo(a, i)('UpperArm.L').P));
	const d = (CONTATO.ombros_na_grande - m[2]) / escala;
	a.giros.sobe = a.giros.sobe.map((v, i) => i % 3 == 2 ? v + d : v);
	for (let i = 0; i < a.t.length; i++) {
		alcancar(a, i, osDoBraco('L'), paraModelo([x, y, z]));
		alcancar(a, i, osDoBraco('R'), paraModelo([-x, y, z]));
	}
}

for (const [n, [, , , ajuste]] of Object.entries(movimentos))
	if (ajuste?.assenta)
		assentar(anims[n], ajuste.assenta, { M, corpo, virarPara, alcancar, pele: peleDosOssos(), chao: pe });

// a carga fica parada em relação ao corpo, então as mãos também ficam, e as duas à mesma altura
const pegada = media(anims.carregar_parado, i => {
	const [l, d] = maos(anims.carregar_parado, i);
	return [(l[0] - d[0]) / 2, (l[1] + d[1]) / 2, (l[2] + d[2]) / 2];
});

const carga = [0, pegada[1] - .1, Math.max(CONTATO.carga_z, pegada[2] + .05)];
for (const n of Object.keys(anims).filter(n => /^carregar_/.test(n))) {
	const a = anims[n];
	const x = Math.max(CONTATO.meia_caixa + .03, Math.min(pegada[0], CONTATO.meia_caixa + .05));
	for (let i = 0; i < a.t.length; i++) {
		alcancar(a, i, osDoBraco('L'), paraModelo([x, pegada[1], carga[2] - .06]));
		alcancar(a, i, osDoBraco('R'), paraModelo([-x, pegada[1], carga[2] - .06]));
	}
}

// Há movimentos que levam a pessoa: pular uma cerca, subir em um muro. Aqui o caminho sai do movimento, que passa a ser feito no lugar, e fica guardado à parte.
// O jogo move o corpo por esse caminho, esticado ou encolhido para o obstáculo de verdade. São amostras, em metros: para a frente e para cima
const AMOSTRAS = 20;
const levam = {};
// "pisa", para o movimento gravado no lugar, em que a altura sai do pé apoiado: [[pé, de, até], ...], de 0 a 1. O primeiro trecho é no chão, e os outros, no alto.
// Devolve, quadro a quadro, quanto o pé está acima de onde fica em pé, em metros, e que parte da subida já foi
function peloPe(a, trechos) {
	const u = a.t.length - 1;
	const alto = (l, i) => doModelo(corpo(a, i)('Foot.' + l).P)[1] - doModelo(M.no['Foot.L'].P)[1];
	const doTrecho = trechos.map(([l]) => i => alto(l, i));
	return a.t.map((_, i) => {
		const onde = i / u;
		const n = trechos.findLastIndex(([, de]) => onde >= de);
		const seguinte = trechos[n + 1];
		if (onde <= trechos[n][2] || !seguinte)
			return [doTrecho[n](i), Math.min(n, 1)];
		const q = (onde - trechos[n][2]) / (seguinte[1] - trechos[n][2]);
		const s = q * q * (3 - 2 * q);
		const [x, y] = [doTrecho[n](Math.round(trechos[n][2] * u)), doTrecho[n + 1](Math.round(seguinte[1] * u))];
		return [x + (y - x) * s, n ? 1 : s];
	});
}
// "alisa", em quadros: espalha os trancos do caminho pelos quadros vizinhos. O começo e o fim ficam onde estão
function alisar(valores, quadros) {
	const ate = Math.ceil(quadros * 3);
	const u = valores.length - 1;
	const macio = valores.map((_, i) => {
		let [soma, peso] = [0, 0];
		for (let k = -ate; k <= ate; k++) {
			const p = Math.exp(-(k * k) / (2 * quadros * quadros));
			soma += valores[Math.min(u, Math.max(0, i + k))] * p;
			peso += p;
		}
		return soma / peso;
	});
	return macio.map((v, i) => v + (valores[0] - macio[0]) * (1 - i / u) + (valores[u] - macio[u]) * i / u);
}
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
	const pisa = ajuste.pisa && peloPe(a, ajuste.pisa);
	const caminho = a.t.map((_, i) => [(s[i * 3 + 2] - z0) * escala, pisa ? pisa[i][1] : sobe && sobe * Math.min(1, Math.max(0, (s[i * 3 + 1] - y0) / (y1 - y0)))]);
	caminho.forEach(([frente, alto], i) => {
		s[i * 3] -= (x1 - x0) * i / u + x0 - xp;
		s[i * 3 + 1] -= (pisa ? pisa[i][0] : alto) / escala;
		s[i * 3 + 2] -= frente / escala + z0 - zp;
	});
	if (ajuste.alisa) // só agora: a pose já largou o tranco, junto com o caminho gravado
		alisar(caminho.map(p => p[0]), ajuste.alisa).forEach((v, i) => caminho[i][0] = v);
	const amostras = ajuste.amostras ?? AMOSTRAS;
	levam[n] = [0, 1].map(k => [...Array(amostras + 1)].map((_, q) => +caminho[Math.round(q * u / amostras)][k].toFixed(3)));
}

// O braço de uma pessoa cruza o peito só até certo ponto, e o ombro vai para a frente junto. Um movimento de fora pode pedir 45 graus além do meio, e a pele do ombro afunda no osso.
// braco_cruza: de modelos.json. ate: em graus, contados de "reto para a frente", até onde o osso do braço cruza. ombro: que parte do que passa a clavícula faz.
// O antebraço continua apontando para o mesmo lado, e a mão não vira
function conterCruzado(a, { ate, ombro }) {
	const cruz = (p, q) => [p[1] * q[2] - p[2] * q[1], p[2] * q[0] - p[0] * q[2], p[0] * q[1] - p[1] * q[0]];
	const limite = ate * Math.PI / 180;
	let pior = 0;
	for (const [l, outro] of [['L', -1], ['R', 1]]) {
		const [clavicula, braco, ante] = ['Clavicle.', 'UpperArm.', 'Forearm.'].map(o => o + l);
		if (!a.giros[clavicula] || !a.giros[braco] || !a.giros[ante])
			continue;
		for (let i = 0; i < a.t.length; i++) {
			const g = corpo(a, i);
			const [qc, qb, qa] = [clavicula, braco, ante].map(o => g(o).Q);
			const paraOOutro = rot(mul(g('Chest').Q, inv(M.no.Chest.Q)), [outro, 0, 0]);
			const rumo = unir(sub(g(ante).P, g(braco).P));
			const cruza = Math.asin(Math.max(-1, Math.min(1, rumo.reduce((s, v, k) => s + v * paraOOutro[k], 0))));
			pior = Math.max(pior, cruza);
			if (cruza <= limite)
				continue;
			const eixo = unir(cruz(paraOOutro, rumo));
			const volta = r => [...esc(eixo, Math.sin(r / 2)), Math.cos(r / 2)];
			virarPara(a, i, clavicula, mul(volta(-(cruza - limite) * ombro), qc));
			virarPara(a, i, braco, mul(volta(cruza - limite), qb));
			virarPara(a, i, ante, qa);
		}
	}
	return pior * 180 / Math.PI;
}
if (MODELOS[nome].braco_cruza)
	for (const [n, a] of Object.entries(anims)) {
		if (!a.giros.sobe) // os nossos gestos mexem só o braço, e nenhum cruza
			continue;
		const pior = conterCruzado(a, MODELOS[nome].braco_cruza);
		if (pior > MODELOS[nome].braco_cruza.ate)
			console.log(`  ${n}: o braço cruzava ${pior.toFixed(0)} graus`);
	}

// A clavícula de uma pessoa sobe pouco: algumas gravações a erguem 50 graus com o braço na horizontal, e a pele do alto do ombro vai junto, em ponta.
// clavicula_sobe: de modelos.json, [com o braço caído, com ele todo erguido], em graus acima do repouso. O braço continua apontando para o mesmo lado
// clavicula_solta: {movimentos, pontas, ate}. Neles o limite só vale no começo e no fim, que encontram a guarda, e aos poucos, em "pontas" segundos, dá lugar ao "ate", mais folgado. Sem "ate", a limite nenhum
function abaixarOmbro(a, limite, solta) {
	const graus = r => r * 180 / Math.PI;
	const subida = v => graus(Math.asin(Math.max(-1, Math.min(1, unir(v)[1]))));
	let pior = 0;
	for (const l of ['L', 'R']) {
		const [clavicula, braco, ante] = ['Clavicle.', 'UpperArm.', 'Forearm.'].map(o => o + l);
		if (!a.giros[clavicula] || !a.giros[braco])
			continue;
		const repouso = subida(sub(M.no[braco].P, M.no[clavicula].P));
		for (let i = 0; i < a.t.length; i++) {
			const u = solta ? Math.min(1, a.t[i] / solta.pontas, (a.t.at(-1) - a.t[i]) / solta.pontas) : 0;
			const solto = u * u * (3 - 2 * u);
			const g = corpo(a, i);
			const peito = mul(g('Chest').Q, inv(M.no.Chest.Q));
			const noPeito = (de, ate) => rot(inv(peito), sub(g(ate).P, g(de).P));
			const v = noPeito(clavicula, braco);
			const altura = 90 + subida(noPeito(braco, ante));
			const passa = ([caido, erguido]) => Math.max(0, subida(v) - repouso - (caido + (erguido - caido) * altura / 180));
			const sobra = passa(limite) * (1 - solto) + (solta?.ate ? passa(solta.ate) * solto : 0);
			if (sobra <= 0)
				continue;
			pior = Math.max(pior, sobra);
			const [eixo, qb] = [unir([v[2], 0, -v[0]]), g(braco).Q]; // deitado, a um quarto de volta da clavícula: girar nele a sobe ou desce
			const r = sobra * Math.PI / 360;
			virarPara(a, i, clavicula, mul(mul(mul(peito, [...esc(eixo, Math.sin(r)), Math.cos(r)]), inv(peito)), g(clavicula).Q));
			virarPara(a, i, braco, qb);
		}
	}
	return pior;
}
if (MODELOS[nome].clavicula_sobe)
	for (const [n, a] of Object.entries(anims)) {
		const { clavicula_sobe: limite, clavicula_solta: solta } = MODELOS[nome];
		const pior = a.giros.sobe ? abaixarOmbro(a, limite, solta?.movimentos.includes(n) && solta) : 0;
		if (pior > 1)
			console.log(`  ${n}: a clavícula desceu até ${pior.toFixed(0)} graus`);
	}

// O pescoço de quem luta se deita para a frente, e no nosso, comprido e com a cabeça reta em cima, parece o de uma tartaruga.
// pescoco_deita: de modelos.json, em graus além do pescoço em repouso, contados do peito. A cabeça continua virada para o mesmo lado
function erguerPescoco(a, graus) {
	const solto = sub(M.no.Head.P, M.no.Neck.P);
	const deita = v => Math.atan2(v[2], v[1]);
	const limite = deita(solto) + graus * Math.PI / 180;
	for (let i = 0; i < a.t.length; i++) {
		const g = corpo(a, i);
		const peito = mul(g('Chest').Q, inv(M.no.Chest.Q));
		const sobra = deita(rot(inv(peito), sub(g('Head').P, g('Neck').P))) - limite;
		if (sobra <= 0)
			continue;
		const cabeca = g('Head').Q;
		virarPara(a, i, 'Neck', mul(mul(mul(peito, giro(['x', -sobra])), inv(peito)), g('Neck').Q));
		virarPara(a, i, 'Head', cabeca);
	}
}
if (MODELOS[nome].pescoco_deita)
	for (const a of Object.values(anims))
		if (a.giros.sobe && a.giros.Neck)
			erguerPescoco(a, MODELOS[nome].pescoco_deita);

// O golpe que gira o corpo todo deixa a cabeça para trás, e a pele da emenda, com 5 cm para torcer, quebrava. No jogo o Olhar cuida disto, mas só de quem olha para algo.
// pescoco_vira: de modelos.json, em graus para o lado: [a cabeça vista do peito, a cabeça vista do pescoço]. O que passa do segundo vai para o pescoço
function conterPescoco(a, [doPeito, doPescoco]) {
	const virou = (g, osso) => mul(g(osso).Q, inv(M.no[osso].Q));
	const alem = (de, osso, graus) => {
		const frente = rot(mul(inv(de), osso), [0, 0, 1]);
		const [lado, limite] = [Math.atan2(frente[0], frente[2]), graus * Math.PI / 180];
		return lado - Math.max(-limite, Math.min(limite, lado));
	};
	const girar = (de, angulo, q) => mul(mul(mul(de, giro(['y', angulo])), inv(de)), q);
	for (let i = 0; i < a.t.length; i++) {
		const passa = alem(virou(corpo(a, i), 'Chest'), virou(corpo(a, i), 'Head'), doPeito);
		if (passa)
			virarPara(a, i, 'Head', girar(virou(corpo(a, i), 'Chest'), -passa, corpo(a, i)('Head').Q));
		const g = corpo(a, i);
		const [pescoco, cabeca] = [virou(g, 'Neck'), g('Head').Q];
		const sobra = alem(pescoco, virou(g, 'Head'), doPescoco);
		if (sobra) {
			virarPara(a, i, 'Neck', girar(pescoco, sobra, g('Neck').Q));
			virarPara(a, i, 'Head', cabeca);
		}
	}
}
if (MODELOS[nome].pescoco_vira)
	for (const a of Object.values(anims))
		if (a.giros.sobe && a.giros.Neck)
			conterPescoco(a, MODELOS[nome].pescoco_vira);

// O tronco de quem gravou, ou do boneco do pacote, é mais fino que o nosso, e o punho junto do peito entrava nele.
// "fora_do_peito", em metros: o mais perto que a mão e os dedos ficam da linha do quadril ao pescoço. Sai para a frente do peito, e o cotovelo acompanha
function tirarDoPeito(a, longe) {
	const perto = longe / escala;
	for (const l of ['L', 'R'])
		for (let i = 0; i < a.t.length; i++) {
			const g = corpo(a, i);
			const [base, topo] = [g('Hips').P, g('Neck').P];
			const eixo = sub(topo, base);
			const frente = unir(rot(mul(g('Chest').Q, inv(M.no.Chest.Q)), [0, 0, 1]));
			let falta = 0;
			for (const osso of ['Hand.' + l, 'Fingers.' + l]) {
				const v = sub(g(osso).P, base);
				const q = Math.max(0, Math.min(1, v.reduce((x, y, k) => x + y * eixo[k], 0) / eixo.reduce((x, y) => x + y * y, 0)));
				const fora = sub(v, esc(eixo, q));
				// quanto andar para a frente até a distância ser a pedida
				const b = fora.reduce((x, y, k) => x + y * frente[k], 0);
				const c = fora.reduce((x, y) => x + y * y, 0) - perto * perto;
				if (c < 0)
					falta = Math.max(falta, Math.sqrt(b * b - c) - b);
			}
			if (falta > 0)
				alcancar(a, i, osDoBraco(l), som(g('Hand.' + l).P, esc(frente, falta)));
		}
}
for (const [n, [, , , ajuste]] of Object.entries(movimentos))
	if (ajuste?.fora_do_peito)
		tirarDoPeito(anims[n], ajuste.fora_do_peito);

// O osso do braço de uma pessoa não gira mais que uns 90 graus em torno dele mesmo. Alguns movimentos de fora pedem 150, com o braço esticado, e a pele do ombro se torce toda.
// torcao_do_braco: de modelos.json, em graus. O que passa disso vai para o antebraço, que continua apontando para o mesmo lugar, e a mão não muda
function limitarTorcao(a, graus) {
	for (const l of ['L', 'R']) {
		const [braco, ante, mao] = ['UpperArm.' + l, 'Forearm.' + l, 'Hand.' + l];
		if (!a.giros[braco] || !a.giros[ante] || !a.giros[mao])
			continue;
		const [eixo, eixoDoAnte] = [unir(M.no[ante].local), unir(M.no[mao].local)];
		const emTorno = (e, metade) => [...esc(e, Math.sin(metade)), Math.cos(metade)];
		const troca = (osso, i, q) => q.forEach((v, k) => a.giros[osso][i * 4 + k] = v);
		for (let i = 0; i < a.t.length; i++) {
			const [qb, qa, qm] = [braco, ante, mao].map(o => a.giros[o].slice(i * 4, i * 4 + 4));
			const g = mul(inv(M.no[braco].n.rotation ?? PARADO), qb);
			const lado = g[3] < 0 ? -1 : 1;
			const metade = Math.atan2(lado * g.slice(0, 3).reduce((s, v, k) => s + v * eixo[k], 0), lado * g[3]);
			const sobra = metade - Math.sign(metade) * Math.min(Math.abs(metade), graus * Math.PI / 360);
			if (!sobra)
				continue;
			const noAnte = emTorno(eixoDoAnte, -sobra);
			troca(braco, i, mul(qb, emTorno(eixo, -sobra)));
			troca(ante, i, mul(mul(emTorno(eixo, sobra), qa), noAnte));
			troca(mao, i, mul(inv(noAnte), qm));
		}
	}
}
if (MODELOS[nome].torcao_do_braco)
	Object.values(anims).forEach(a => limitarTorcao(a, MODELOS[nome].torcao_do_braco));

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

// Os movimentos de fora têm três juntas por dedo, e a nossa mão soma tudo em uma: na guarda ela girava 166 graus, a ponta passava da volta, e o punho virava garra.
// punho: de modelos.json, em graus: até onde a junta da mão e a da ponta dobram
const MAX_DO_PUNHO = MODELOS[nome].punho;
const ate = (q, graus) => {
	const tem = 2 * Math.acos(Math.min(1, Math.abs(q[3]))) * 180 / Math.PI;
	return tem > graus ? meio(PARADO, q[3] < 0 ? q.map(v => -v) : q, graus / tem) : q;
};

// A ponta dos dedos dobra junto com o dedo, um pouco mais, e o punho fecha
const PONTA_ACOMPANHA = tabela('dedos').ponta_acompanha;
const MAO = MODELOS[nome].mao && tabela('maos')[MODELOS[nome].mao];
// "dedos_da_gravacao", em maos.json: cada dedo dobra como na gravação, se ela os tem e se ninguém pediu a mão fechada
const REPOUSO = MAO?.dedos_da_gravacao && Object.fromEntries(['L', 'R'].map(l => [l, dobras(M.no['Hand.' + l].P, Object.keys(MAO.leque).map(d => [1, 2, 3].map(k => d + k + '.' + l)), o => M.no[o].P, l.toLowerCase())]));
for (const [n, a] of Object.entries(anims))
	for (const [ponta, dedo] of Object.entries(PONTAS))
		if (a.giros[dedo] && M.no[ponta]) {
			const solta = M.no[dedo].n.rotation ?? PARADO;
			const dobrasDaMao = a.t.map((_, i) => mul(inv(solta), a.giros[dedo].slice(i * 4, i * 4 + 4)));
			if (MAO) {
				const [de, ate] = MAO.fecha_entre;
				const lado = dedo.slice(-2);
				const dela = MAO.dedos_da_gravacao && !movimentos[n]?.[3]?.fecha_a_mao && a.dedos?.[lado[1]].length && paraANossa(a.dedos[lado[1]], REPOUSO[lado[1]]);
				const quadros = dobrasDaMao.map((q, i) => dobrarMao(M.no, lado, MAO, Math.min(1, Math.max(0, (2 * Math.acos(Math.min(1, Math.abs(q[3]))) * 180 / Math.PI - de) / (ate - de))), dela?.[i]));
				for (const o of Object.keys(quadros[0]))
					a.giros[o] = quadros.flatMap(q => q[o]);
				continue;
			}
			if (MAX_DO_PUNHO) {
				a.giros[ponta] = dobrasDaMao.flatMap(q => ate(meio(PARADO, ate(q, MAX_DO_PUNHO.ponta / PONTA_ACOMPANHA), PONTA_ACOMPANHA), MAX_DO_PUNHO.ponta));
				a.giros[dedo] = dobrasDaMao.flatMap(q => mul(solta, ate(q, MAX_DO_PUNHO.dedo)));
			} else
				a.giros[ponta] = dobrasDaMao.flatMap(q => meio(PARADO, q, PONTA_ACOMPANHA));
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
	let pontas;
	for (const [o, v] of Object.entries(a.giros)) {
		const sobe = o == 'sobe';
		// os dedos soltos quase sempre ficam parados: bastam o começo e o fim
		const parado = SOLTOS[o] && v.every((x, i) => Math.abs(x - v[i % 4]) < .002);
		A.samplers.push({ input: parado ? pontas ??= acc([a.t[0], a.t.at(-1)], 'SCALAR', 1) : input, output: acc(parado ? [...v.slice(0, 4), ...v.slice(0, 4)] : v, sobe ? 'VEC3' : 'VEC4', sobe ? 3 : 4), interpolation: 'LINEAR' });
		A.channels.push({ sampler: A.samplers.length - 1, target: { node: M.no[sobe ? e.quadril : o].i, path: sobe ? 'translation' : 'rotation' } });
	}
	return A;
});

const K = proporcao(M, pac[1]) * escala;
const vel = a => typeof movimentos[a][0] == 'string' ? +(anims[a].rapidez * escala).toFixed(2) : passo(PACOTES[movimentos[a][0]], movimentos[a][1], K);
// de onde veio cada movimento, para a ficha do Modo Editor
const nomeDoPacote = p => ({ accad: 'ACCAD', catprisbrey: 'catprisbrey', explosive: 'Explosive', kalungis: 'Kalungis', mixamo: 'Mixamo', mixamo_2: 'Mixamo' })[p] ?? 'Quaternius ' + p;
const origem = Object.fromEntries(Object.entries(movimentos).filter(([n]) => !gestos[n]).map(([n, [p, animacao]]) => [n, nomeDoPacote(p) + ': ' + animacao.split('/').at(-1)]));
const passosPorRumo = Object.fromEntries(Object.keys(anims).filter(n => PASSOS_POR_RUMO.test(n)).map(n => [n, vel(n)]));
const viram = Object.fromEntries(Object.entries(anims).filter(([, a]) => a.viradas).map(([n, a]) => [n, a.viradas]));
// o corpo e os de quem ele é feito, do mais antigo ao mais novo: o que as tabelas do jogo dizem de um vale para os que vieram dele
// quem faz as gravações de outro corpo também usa os tempos dele, das colunas "do_corpo": "gravacoes_de", em modelos.json
const dosTempos = MODELOS[nome].gravacoes_de;
const extras = { linhagem: [...dosTempos ? linhagem('modelos', dosTempos) : [], ...linhagem('modelos', nome)], movimentos: { conjunto, ...origem }, gestos, levam, ...(Object.keys(viram).length && { viram }), passos_por_rumo: passosPorRumo, ...(anims.andar_agachado && { passo_agachado: vel('andar_agachado') }), passo_andando: vel('andar'), passo_correndo: vel('correr'), passo_carregando: vel('carregar_andar') };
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
