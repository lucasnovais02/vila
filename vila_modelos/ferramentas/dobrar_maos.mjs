// Os dedos da mão nova nos movimentos. O movimento de fora diz só o quanto a mão fecha, e ela passa da pose solta à fechada, de tabelas/maos.json:
// copiar o giro da outra mão deixava, em pé e parado, um punho com o polegar esticado.
import { mul, inv, rot, sub, unir } from './animacoes_prontas.mjs';

// as juntas das fileiras dobram em um eixo só. As do polegar têm três: a dobra, o giro sobre si e o que o deita de lado. É a mesma conta do dedos.gd
const JUNTAS = { Fingers: 'dedos', Pontas: 'pontas', Unhas: 'unhas', Thumb: 'polegar', PontaThumb: 'ponta_do_polegar' };
const cruz = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const girar = (eixo, graus) => {
	const a = graus * Math.PI / 360;
	return [...unir(eixo).map(v => v * Math.sin(a)), Math.cos(a)];
};

// Os ossos desta mão, ".L" ou ".R", e o giro de cada um quando ela fecha isto, de 0 a 1. no: os ossos do modelo, em repouso
export function dobrarMao(no, lado, { solta, fechada }, quanto) {
	const dedos = unir(sub(no['Fingers' + lado].P, no['Hand' + lado].P));
	const polegar = rot(no['Unhas' + lado].Q, [0, 0, 1]);
	const palma = cruz(dedos, polegar).map(v => lado == '.L' ? v : -v);
	const deLado = lado == '.L' ? palma : palma.map(v => -v);
	const eixos = o => o.endsWith('Thumb') ? [cruz(polegar, palma), polegar, deLado] : [cruz(dedos, palma)];
	return Object.fromEntries(Object.entries(JUNTAS).map(([o, nome]) => {
		const graus = [solta, fechada].map(p => [p[nome]].flat());
		const { Q, n } = no[o + lado];
		const giro = eixos(o).reduce((q, eixo, i) => mul(q, girar(rot(inv(Q), eixo), graus[0][i] + (graus[1][i] - graus[0][i]) * quanto)), [0, 0, 0, 1]);
		return [o + lado, mul(n.rotation ?? [0, 0, 0, 1], giro)];
	}));
}
