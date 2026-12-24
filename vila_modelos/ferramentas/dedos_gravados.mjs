// A dobra de cada dedo na gravação, quando ela os tem. Um número só para a mão toda deixava os quatro iguais, e a mão parecia de boneco.
// É medida pelos lugares dos nós, e não pelos giros: cada pacote tem a mão parada em uma pose, e os giros deles não se comparam com os nossos.
import { esc, sub, unir } from './animacoes_prontas.mjs';

const DEDOS = [['index', 'Index', 1], ['middle', 'Middle', 2], ['ring', 'Ring', 3], ['pinky', 'Pinky', 4]];
const PONTA_ACOMPANHA = .6; // a última junta não tem o nó seguinte para medir. Numa pessoa, ela dobra junto com a do meio
const VIVA = 8; // graus. Dedos que não passam disso em movimento nenhum não foram gravados: a mão está aberta como veio
const vezes = (a, b) => a.reduce((s, v, k) => s + v * b[k], 0);
const cruz = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const GRAUS = 180 / Math.PI;

// os três nós de cada dedo em um pacote, ou nada. l: 'l' ou 'r'
export function nosDosDedos(pac, l) {
	const L = l.toUpperCase();
	const lados = { l: 'Left', r: 'Right' };
	const nos = DEDOS.map(([ue, mixamo, n]) => [1, 2, 3].map(k =>
		[`${ue}_0${k}_${l}`, `mixamorig_${lados[l]}Hand${mixamo}${k}`, `B_${L}_Finger${n}${k > 1 ? k - 1 : ''}`].find(o => pac.no[o])));
	return nos.flat().every(Boolean) && nos;
}

// Quanto cada junta dobra para o lado da palma, em graus. onde: o lugar de um nó
export function dobras(mao, nos, onde, l) {
	const P = nos.map(d => d.map(onde));
	const lado = unir(sub(P[0][0], P[3][0]));
	const reto = sub(P[1][0], mao);
	const frente = unir(sub(reto, esc(lado, vezes(reto, lado))));
	const palma = esc(cruz(frente, lado), l == 'l' ? 1 : -1);
	return P.map(([a, b, c]) => {
		const [um, dois] = [sub(b, a), sub(c, b)].map(v => Math.atan2(vezes(v, palma), vezes(v, frente)) * GRAUS);
		const volta = dois - um;
		return [um, volta < -90 ? volta + 360 : volta];
	});
}

// As mesmas dobras, contadas da nossa mão em repouso, com a terceira junta. Nada, se a gravação não mexeu os dedos
export function paraANossa(quadros, repouso) {
	if (!quadros.length || Math.max(...quadros.flat(2)) < VIVA)
		return;
	return quadros.map(q => q.map(([um, dois], d) => [um - repouso[d][0], dois - repouso[d][1], (dois - repouso[d][1]) * PONTA_ACOMPANHA]));
}
