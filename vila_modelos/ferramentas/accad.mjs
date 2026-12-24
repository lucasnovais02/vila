// Lê um movimento do ACCAD, em .bvh, e o entrega no esqueleto e com os nomes do pacote do Quaternius, para o resto do código não notar a diferença.
// Os arquivos ficam em _Arquivo e só são lidos. O repouso deles é torto e não serve: tabelas/accad.json diz, para cada osso, qual é o de cá e o giro entre os dois.
// Esses giros saíram de gravações que o KinemIQ (pasta 05) já tinha convertido, comparadas quadro a quadro.
import fs from 'node:fs';
import path from 'node:path';
import { RAIZ, tabela } from './tabelas.mjs';
import { esc, inv, ler, mul, PACOTES, rot, som, sub } from './animacoes_prontas.mjs';

const PESSOAS = tabela('accad');
// em que parte dos quadros, dos mais baixos aos mais altos, está o pé que pisa: os primeiros são o calcanhar batendo, e quem corre passa muito tempo no ar
const PISANDO = .2;
const PES = /^(foot|ball)_[lr]$/;
const eixo = (nome, graus) => {
	const q = [0, 0, 0, Math.cos(graus * Math.PI / 360)];
	q['XYZ'.indexOf(nome[0])] = Math.sin(graus * Math.PI / 360);
	return q;
};

function abrir(arq) {
	const linhas = fs.readFileSync(arq, 'utf8').split(/\r?\n/).map(l => l.trim().split(/\s+/));
	const ossos = [], pilha = [];
	let i = 0;
	for (; linhas[i][0] != 'MOTION'; i++) {
		const [o, ...resto] = linhas[i];
		if (['ROOT', 'JOINT', 'End'].includes(o)) {
			ossos.push({ nome: o == 'End' ? '' : resto.join(' '), pai: pilha.at(-1), canais: [] });
			pilha.push(ossos.at(-1));
		} else if (o == 'OFFSET')
			pilha.at(-1).lugar = resto.map(Number);
		else if (o == 'CHANNELS')
			pilha.at(-1).canais = resto.slice(1);
		else if (o == '}')
			pilha.pop();
	}
	return { ossos, passo: Number(linhas[i + 2].at(-1)), quadros: linhas.slice(i + 3).filter(l => l.length > 1).map(l => l.map(Number)) };
}

// onde está cada osso em um quadro
function pose({ ossos }, quadro) {
	const onde = new Map();
	let c = 0;
	for (const o of ossos) {
		let [P, Q] = [[...o.lugar], [0, 0, 0, 1]];
		for (const nome of o.canais) {
			const v = quadro[c++];
			if (nome.endsWith('position'))
				P['XYZ'.indexOf(nome[0])] = v;
			else
				Q = mul(Q, eixo(nome, v));
		}
		const pai = onde.get(o.pai);
		onde.set(o, pai ? { P: som(pai.P, rot(pai.Q, P)), Q: mul(pai.Q, Q) } : { P, Q });
	}
	return Object.fromEntries([...onde].map(([o, x]) => [o.nome, x]));
}

// Algumas gravações, como a C19, vêm sem o osso ToSpine, e com o quadril no lugar dele. "falta", na tabela, diz onde ele fica visto do quadril, e o giro, igual em todas as outras
function completar(p, falta) {
	const { osso, em, giro } = falta;
	if (!p[osso]) {
		p.Hips.P = sub(p.Hips.P, rot(p.Hips.Q, em));
		p[osso] = { P: p.Hips.P, Q: mul(p.Hips.Q, giro.reduce((q, [nome, graus]) => mul(q, eixo(nome, graus)), [0, 0, 0, 1])) };
	}
	return p;
}

// Quem não sai do lugar, como quem ergue uma caixa: a frente é a do quadril, com a perna esquerda à esquerda
function deFrente(p) {
	const lado = sub(p.LeftUpLeg.P, p.RightUpLeg.P);
	return [-lado[2], 0, lado[0]];
}

// nome: a pasta e o arquivo, sem .bvh, como "Homem 2/Male2_B3_Walk". Sai andando para a frente, do meio do chão
export function accad(nome) {
	const { esqueleto, ossos, falta } = PESSOAS[nome.split('/')[0]];
	const m = ler(path.join(RAIZ, esqueleto));
	const bvh = abrir(path.join(PACOTES.accad, nome + '.bvh'));
	const poses = bvh.quadros.map(q => completar(pose(bvh, q), falta));
	const [antes, depois] = [poses[0].Hips.P, poses.at(-1).Hips.P];
	const osso = Object.fromEntries(Object.entries(ossos).map(([de, [para, giro]]) => [para, { de, giro }]));
	const perna = Object.values(bvh.ossos).filter(o => ['LeftLeg', 'LeftFoot'].includes(o.nome)).reduce((s, o) => s + Math.hypot(...o.lugar), 0);
	const frente = Math.hypot(depois[0] - antes[0], depois[2] - antes[2]) > perna ? sub(depois, antes) : deFrente(poses[0]);
	const vira = eixo('Y', -Math.atan2(frente[0], frente[2]) * 180 / Math.PI);
	const tamanho = ['calf_l', 'foot_l'].reduce((s, o) => s + Math.hypot(...m.no[o].local), 0) / perna;
	const giros = {}, lugares = [];
	const baixos = []; // o quadril de quem gravou tem outra altura: o pé que pisa fica onde fica em pé
	for (const p of poses) {
		let baixo = Infinity;
		const anda = (i, pai, onde) => {
			const n = m.j.nodes[i];
			const x = osso[n.name];
			const Q = x ? mul(mul(vira, p[x.de].Q), x.giro) : mul(pai, n.rotation ?? [0, 0, 0, 1]);
			const quadril = n.name == 'pelvis';
			const P = quadril ? rot(vira, esc(sub(p.Hips.P, [antes[0], 0, antes[2]]), tamanho)) : som(onde, rot(pai, m.no[n.name].local));
			(giros[n.name] ??= []).push(...mul(inv(pai), Q));
			if (quadril)
				lugares.push({ P, pai });
			if (PES.test(n.name))
				baixo = Math.min(baixo, P[1] - m.no[n.name].P[1]);
			for (const c of n.children ?? [])
				anda(c, Q, P);
		};
		for (const r of m.j.scenes[0].nodes)
			anda(r, [0, 0, 0, 1], [0, 0, 0]);
		baixos.push(baixo);
	}
	const chao = [...baixos].sort((a, b) => a - b)[Math.floor(baixos.length * PISANDO)];
	// em vez do número de uma lista do arquivo, cada trilha já traz a lista
	const input = poses.map((_, i) => i * bvh.passo);
	const trilhas = [...Object.keys(osso).map(o => [o, 'rotation', giros[o]]), ['pelvis', 'translation', lugares.flatMap(({ P, pai }) => rot(inv(pai), sub(P, [0, chao, 0])))]];
	m.j.animations = [{ name: nome, samplers: trilhas.map(([, , output]) => ({ input, output })), channels: trilhas.map(([o, via], sampler) => ({ sampler, target: { node: m.no[o].i, path: via } })) }];
	const dados = m.dados;
	m.dados = i => Array.isArray(i) ? i : dados(i);
	return m;
}
