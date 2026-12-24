// Lê um movimento do conjunto com arma do catprisbrey com os nomes de osso do pacote do Quaternius, para o resto do código não notar a diferença.
// O arquivo vem do tirar_da_biblioteca.gd, porque o original é uma biblioteca da Godot. O esqueleto já está em metros e de frente para o nosso lado.
import { PACOTES, ler } from './animacoes_prontas.mjs';
const DEDOS = { Index: 'index', Middle: 'middle', Ring: 'ring', Little: 'pinky' };
const JUNTAS = ['Proximal', 'Intermediate', 'Distal'];
const lado = (e, q) => ({ [`${e}Shoulder`]: 'clavicle_' + q, [`${e}UpperArm`]: 'upperarm_' + q, [`${e}LowerArm`]: 'lowerarm_' + q, [`${e}Hand`]: 'hand_' + q, [`${e}ThumbProximal`]: 'thumb_02_' + q,
	...Object.fromEntries(Object.entries(DEDOS).flatMap(([d, n]) => JUNTAS.map((j, i) => [e + d + j, `${n}_0${i + 1}_${q}`]))),
	[`${e}UpperLeg`]: 'thigh_' + q, [`${e}LowerLeg`]: 'calf_' + q, [`${e}Foot`]: 'foot_' + q, [`${e}Toes`]: 'ball_' + q });
const NOMES = { Hips: 'pelvis', Spine: 'spine_01', Chest: 'spine_02', UpperChest: 'spine_03', Neck: 'neck_01', ...lado('Left', 'l'), ...lado('Right', 'r') };
let aberto;

export function catprisbrey() {
	if (aberto)
		return aberto;
	const m = ler(PACOTES.catprisbrey);
	m.no = Object.fromEntries(Object.entries(m.no).map(([n, x]) => [NOMES[n] ?? n, x]));
	for (const n of m.j.nodes)
		n.name = NOMES[n.name] ?? n.name;
	return aberto = m;
}
