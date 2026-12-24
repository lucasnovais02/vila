// Lê um movimento do pacote da Explosive com os nomes de osso, a frente e a medida do pacote do Quaternius, para o resto do código não notar a diferença.
// Todos os movimentos estão em um arquivo só. O esqueleto vem em centímetros, e de costas para a nossa frente.
import { PACOTES, esc, ler, mul, rot } from './animacoes_prontas.mjs';
// "dedao": o do meio do polegar direito veio com outro nome
const lado = (e, q, dedao) => ({ [`B_${e}_Clavicle`]: 'clavicle_' + q, [`B_${e}_UpperArm`]: 'upperarm_' + q, [`B_${e}_Forearm`]: 'lowerarm_' + q, [`B_${e}_Hand`]: 'hand_' + q, [`B_${e}_Finger2`]: 'middle_01_' + q, [dedao]: 'thumb_02_' + q,
	[`B_${e}_Thigh`]: 'thigh_' + q, [`B_${e}_Calf`]: 'calf_' + q, [`B_${e}_Foot`]: 'foot_' + q, [`B_${e}_Toe0`]: 'ball_' + q });
const NOMES = { B_Pelvis: 'pelvis', B_Spine: 'spine_01', B_Spine1: 'spine_02', B_Spine2: 'spine_03', B_Neck: 'neck_01', B_Head: 'Head', ...lado('L', 'l', 'B_L_Finger01'), ...lado('R', 'r', 'B_R_Finger0.001') };
const METRO = .01;
const MEIA_VOLTA = [0, 1, 0, 0];
const CORPO = 'Armature';
let aberto;

export function explosive() {
	if (aberto)
		return aberto;
	const m = ler(PACOTES.explosive);
	const daArmadura = new Set(m.j.animations.flatMap(a => a.channels.filter(c => c.target.path == 'translation').map(c => a.samplers[c.sampler].output)));
	const dados = m.dados;
	m.dados = i => daArmadura.has(i) ? esc(dados(i), METRO) : dados(i);
	m.no = Object.fromEntries(Object.entries(m.no).map(([n, x]) => [NOMES[n] ?? n, { ...x, local: esc(x.local, METRO), P: esc(rot(MEIA_VOLTA, x.P), METRO), Q: mul(MEIA_VOLTA, x.Q) }]));
	m.no[CORPO].n.rotation = MEIA_VOLTA;
	for (const n of m.j.nodes)
		n.name = NOMES[n.name] ?? n.name;
	return aberto = m;
}
