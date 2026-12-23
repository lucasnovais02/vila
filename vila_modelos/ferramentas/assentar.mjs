// O movimento de fora foi gravado em um corpo de outras medidas. No nosso, quem levantava do chão ficava com o quadril e as mãos no ar, o joelho caído para fora e o pé torto.
// Aqui o corpo assenta: o quadril desce até a pele encostar, os pés e as mãos vão ao chão, e o joelho e o pé apontam para o mesmo lado.
// É o "assenta" do animacoes.json, em segundos e graus:
//   ate: [inteiro, nada]: até quando o corpo assenta por inteiro, e quando já não assenta mais
//   maos: por lado, os trechos em que cada mão se apoia
//   joelho: { L: [de, ate, graus], ... }: nesse trecho, até quanto o joelho tomba para fora do plano do quadril ao pé
//   pe: até quanto a ponta do pé vira para fora ou para dentro da linha do joelho
import { inv, mul, rot, som, sub, unir } from './animacoes_prontas.mjs';

const TRONCO = ['Hips', 'Spine', 'Chest', 'Neck', 'Head', 'Clavicle.L', 'Clavicle.R', 'UpperArm.L', 'UpperArm.R'];
const ENTRA = .35; // segundos para cada apoio entrar e sair
const CIMA = [0, 1, 0];
const GRAUS = Math.PI / 180;
const macio = x => {
	const t = Math.min(1, Math.max(0, x));
	return t * t * (3 - 2 * t);
};
const JOELHO_ENTRA = .8; // o joelho anda muito mais, e devagar não dá tranco
const noTrecho = (t, de, ate, entra = ENTRA) => Math.min(macio((t - de) / entra + 1), macio((ate - t) / entra + 1));
const soma = (a, b) => a.reduce((s, v, k) => s + v * b[k], 0);
const cruz = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const semEixo = (v, e) => unir(sub(v, e.map(x => x * soma(v, e))));
const emTorno = (e, a) => [...e.map(x => x * Math.sin(a / 2)), Math.cos(a / 2)];
const angulo = (de, para, e) => Math.atan2(soma(cruz(de, para), e), soma(de, para));

// corpo, virarPara e alcancar são do animar_pecas.mjs. pele: os pontos de cada osso, em repouso. chao: a altura dele no modelo
export function assentar(a, ajuste, { M, corpo, virarPara, alcancar, pele, chao }) {
	const { ate, maos = {}, joelho = {}, pe } = ajuste;
	const maisBaixo = (g, ossos) => Math.min(...ossos.filter(o => pele.has(o)).map(o => {
		const { P, Q } = g(o);
		const q = mul(Q, inv(M.no[o].Q));
		return pele.get(o).reduce((m, v) => Math.min(m, P[1] + rot(q, sub(v, M.no[o].P))[1]), Infinity);
	})) - chao;
	a.t.forEach((t, i) => {
		const senta = 1 - macio((t - ate[0]) / (ate[1] - ate[0]));
		const antes = corpo(a, i);
		const pes = Object.fromEntries(['L', 'R'].map(l => [l, antes('Foot.' + l).P]));
		a.giros.sobe[i * 3 + 1] -= Math.max(0, maisBaixo(antes, TRONCO)) * senta;
		for (const l of ['L', 'R']) {
			const [coxa, canela, tornozelo, dedos] = ['Thigh.', 'Shin.', 'Foot.', 'Toe.'].map(o => o + l);
			// o pé fica onde estava, e o joelho dobra o que for preciso
			alcancar(a, i, [coxa, canela, tornozelo], pes[l]);
			if (joelho[l]) {
				const [de, fim, limite] = joelho[l];
				const g = corpo(a, i);
				const [C, J, T] = [coxa, canela, tornozelo].map(o => g(o).P);
				const eixo = unir(sub(T, C));
				const cai = angulo(semEixo(CIMA, eixo), semEixo(sub(J, C), eixo), eixo);
				// chega perto do limite aos poucos: cortado de uma vez, o joelho dava um tranco
				const volta = emTorno(eixo, (limite * GRAUS * Math.tanh(cai / (limite * GRAUS)) - cai) * noTrecho(t, de, fim, JOELHO_ENTRA));
				const [qc, qj, qp] = [coxa, canela, tornozelo].map(o => g(o).Q);
				virarPara(a, i, coxa, mul(volta, qc));
				virarPara(a, i, canela, mul(volta, qj));
				virarPara(a, i, tornozelo, qp);
			}
			if (pe !== undefined) {
				const g = corpo(a, i);
				const [C, J, T, D] = [coxa, canela, tornozelo, dedos].map(o => g(o).P);
				// em volta da vertical, para a sola continuar deitada como estava
				const vira = angulo(semEixo(sub(J, C), CIMA), semEixo(sub(D, T), CIMA), CIMA);
				// com a coxa em pé, ela não diz para que lado o joelho aponta
				const coxaReta = unir(sub(J, C));
				const conta = macio(Math.hypot(coxaReta[0], coxaReta[2]) / .3);
				virarPara(a, i, tornozelo, mul(emTorno(CIMA, (Math.sign(vira) * Math.min(Math.abs(vira), pe * GRAUS) - vira) * conta), g(tornozelo).Q));
			}
			// virado, o pé pode ter entrado no chão, ou ficado no ar
			const g = corpo(a, i);
			const falta = maisBaixo(g, [tornozelo, dedos]);
			const sobe = falta < 0 ? falta : falta * senta;
			alcancar(a, i, [coxa, canela, tornozelo], sub(g(tornozelo).P, [0, sobe, 0]));
			for (const [de, fim] of maos[l] ?? []) {
				const h = corpo(a, i);
				const ar = maisBaixo(h, ['Hand.', 'Fingers.', 'Pontas.', 'Unhas.', 'Thumb.', 'PontaThumb.'].map(o => o + l));
				alcancar(a, i, ['UpperArm.', 'Forearm.', 'Hand.'].map(o => o + l), som(h('Hand.' + l).P, [0, -ar * noTrecho(t, de, fim), 0]));
			}
		}
	});
}
