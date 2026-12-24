// Lê uma animação do Mixamo e a entrega com os nomes de osso do pacote do Quaternius, para o resto do código não notar a diferença.
// Os .fbx ficam em _Arquivo e só são lidos. Quem converte é o godot.mjs.
import path from 'node:path';
import { PACOTES, ler } from './animacoes_prontas.mjs';
import { converter } from './godot.mjs';
const lado = (m, q) => ({ [m + 'Shoulder']: 'clavicle_' + q, [m + 'Arm']: 'upperarm_' + q, [m + 'ForeArm']: 'lowerarm_' + q, [m + 'Hand']: 'hand_' + q, [m + 'HandMiddle1']: 'middle_01_' + q, [m + 'HandThumb2']: 'thumb_02_' + q, [m + 'UpLeg']: 'thigh_' + q, [m + 'Leg']: 'calf_' + q, [m + 'Foot']: 'foot_' + q, [m + 'ToeBase']: 'ball_' + q });
const NOMES = { Hips: 'pelvis', Spine: 'spine_01', Spine1: 'spine_02', Spine2: 'spine_03', Neck: 'neck_01', Head: 'Head', ...lado('Left', 'l'), ...lado('Right', 'r') };
const trocar = n => NOMES[(n ?? '').replace('mixamorig_', '')] ?? n;

// nome: o do arquivo, sem .fbx, com a subpasta se houver. pacote: a pasta, em animacoes.json. O "mixamo_2" veio junto de outro projeto
export function mixamo(nome, pacote = 'mixamo') {
	const glb = converter(path.join(PACOTES[pacote], nome + '.fbx'), pacote + ' - ' + nome.replaceAll('/', ' - ') + '.glb');
	const m = ler(glb);
	m.no = Object.fromEntries(Object.entries(m.no).map(([n, x]) => [trocar(n), x]));
	for (const n of m.j.nodes)
		if (n.name)
			n.name = trocar(n.name);
	return m;
}

