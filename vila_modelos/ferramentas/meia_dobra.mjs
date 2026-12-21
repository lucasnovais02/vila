// Os ossos de meia dobra: um a mais em cada junta grande, no mesmo lugar do osso que dobra, e que gira só metade do que ele gira.
// Sem eles, a pele da junta fica no meio do caminho entre dois ossos e murcha: o ombro vira um gargalo, e a virilha forma um volume.
// O fazer_pecas.mjs cria os ossos e reparte os pesos, e o animar_pecas.mjs dá o movimento. O jogo não sabe que eles existem.
const JUNTAS = { Ombro: 'UpperArm', Cotovelo: 'Forearm', Virilha: 'Thigh', Joelho: 'Shin' };
export const QUANTO = .5;

// osso de meia dobra → o osso que dobra ali
export const MEIOS = Object.fromEntries(Object.entries(JUNTAS).flatMap(([meio, dobra]) => ['.L', '.R'].map(l => [meio + l, dobra + l])));

// Cada ponto divide o seu peso entre o osso de antes da junta, o de meia dobra e o de depois, e nunca entre os dois das pontas.
// ossos: os nomes, na ordem dos índices, com os de meia dobra no fim. abaixo(osso, junta): se um osso vem depois daquela junta
export function repartir({ j, w }, ossos, abaixo) {
	const peso = new Map();
	j.forEach((o, k) => w[k] && peso.set(ossos[o], (peso.get(ossos[o]) ?? 0) + w[k]));
	let fica = peso;
	for (const [meio, dobra] of Object.entries(MEIOS)) {
		const depois = [...fica].filter(([o]) => abaixo(o, dobra)).reduce((s, [, v]) => s + v, 0);
		if (depois < 1e-3 || depois > 1 - 1e-3)
			continue;
		const novo = new Map();
		const antesFica = Math.max(0, 1 - 2 * depois);
		const depoisFica = Math.max(0, 2 * depois - 1);
		for (const [o, v] of fica)
			novo.set(o, abaixo(o, dobra) ? v / depois * depoisFica : v / (1 - depois) * antesFica);
		novo.set(meio, 1 - antesFica - depoisFica);
		fica = novo;
	}
	const l = [...fica].filter(([, v]) => v > 1e-4).sort((a, b) => b[1] - a[1]).slice(0, 4);
	const soma = l.reduce((s, [, v]) => s + v, 0);
	while (l.length < 4)
		l.push([ossos[0], 0]);
	return { j: l.map(([o]) => ossos.indexOf(o)), w: l.map(([, v]) => v / soma) };
}
