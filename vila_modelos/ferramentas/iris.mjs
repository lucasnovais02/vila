// Olhos vivos: a cabeça com "iris" em modelos.json, {} ou {"ate": até onde ela vai, em partes da altura dela, "branco": a cor do fundo}, tem a íris como peça solta, atrás do buraco do olho. Cada ponto dela ganha uma marca, e o pessoa.gdshader a move e a encolhe.
import { unir } from './animacoes_prontas.mjs';

const LARGA = 1.3; // no mais, em metades do olho; a tira dos cílios é mais larga
const FUNDO = .01; // em metros: o fundo do olho está mais longe que isto da íris, e a beirada da pele, mais perto
const CLARO = .8; // o branco do olho é a cor que está nesta altura da fila, da mais escura à mais clara: o resto é a sombra da íris
const ALTA = 1.4; // no menos; a sombra de cima do olho é mais baixa

// Os pontos de cada peça solta da malha
function pecasSoltas(r, I) {
	const pai = r.map((_, i) => i);
	const raiz = i => {
		while (pai[i] != i)
			i = pai[i] = pai[pai[i]];
		return i;
	};
	const lugares = new Map();
	r.forEach((q, i) => {
		const lugar = q.p.map(v => v.toFixed(5)).join();
		lugares.has(lugar) ? pai[raiz(i)] = raiz(lugares.get(lugar)) : lugares.set(lugar, i);
	});
	for (let t = 0; t < I.length; t += 3)
		[1, 2].forEach(k => pai[raiz(I[t + k])] = raiz(I[t]));
	const pecas = new Map();
	r.forEach((q, i) => pecas.set(raiz(i), [...(pecas.get(raiz(i)) ?? []), q]));
	return [...pecas.values()].sort((a, b) => a.length - b.length).slice(0, -1); // a maior é a pele
}

// O gerador pintou a sombra da íris parada no branco do olho, e com ela em outro lugar a sombra aparecia. O fundo do olho, que é o que está atrás dela, ganha
// "folha" [-2, vermelho, verde, azul]: a cor mais escura que ele pode ter. Com -3, a cor é essa. Os pontos são outros, para a marca não passar à pele em volta
// Na cabeça com "tapar", o fundo é o que o cortar_pecas.mjs fechou, reconhecido pela normal, e a cor é a da tabela: a pintada lá some quando a pele é acabada
const TAPADO = q => q.n[2] > .9999;
function clarearFundo(r, I, iris, { w, h, rgb }, tapar) {
	const daFrente = Math.min(...iris.map(q => q.p[2])) - FUNDO;
	const lado = Math.sign(iris[0].p[0]);
	const fundo = [];
	for (let i = 0; i < I.length; i += 3) {
		const t = [0, 1, 2].map(k => r[I[i + k]]);
		if (t.every(q => q.p[0] * lado > 0 && !q.folha) && (tapar ? t.every(TAPADO) : t.some(q => Math.abs(q.olho[0]) < .7 && Math.abs(q.olho[1]) < 1.1 && q.p[2] < daFrente)))
			fundo.push(i);
	}
	const cores = fundo.flatMap(i => [[1, 1, 1], [4, 1, 1], [1, 4, 1], [1, 1, 4]].map(u => {
		const [x, y] = [0, 1].map(c => u.reduce((s, v, k) => s + v * r[I[i + k]].t[c], 0) / (u[0] + u[1] + u[2]));
		const o = Math.min(h - 1, Math.floor(y * h)) * w + Math.min(w - 1, Math.floor(x * w));
		return [0, 1, 2].map(k => rgb[o * 3 + k]);
	})).sort((a, b) => a[0] + a[1] + a[2] - b[0] - b[1] - b[2]);
	const branco = tapar ?? cores[Math.floor(cores.length * CLARO)];
	for (const i of fundo)
		for (const k of [0, 1, 2]) {
			r.push({ ...r[I[i + k]], folha: [tapar ? -3 : -2, ...branco.map(v => v / 255)] });
			I[i + k] = r.length - 1;
		}
	console.log(`  fundo do olho: ${fundo.length} triângulos, branco ${branco}`);
}

// Tira da íris o que está abaixo desta altura. Devolve os pontos que ficam
function cortarEmbaixo(r, I, peca, altura) {
	const dela = new Set(peca);
	const fica = [], usados = new Set();
	const novo = q => r.push(q) - 1;
	for (let i = 0; i < I.length; i += 3) {
		const t = [I[i], I[i + 1], I[i + 2]];
		if (!dela.has(r[t[0]])) {
			fica.push(...t);
			continue;
		}
		const volta = t.flatMap((a, k) => {
			const [q, s] = [r[a], r[t[(k + 1) % 3]]];
			const [dentro, seguinte] = [q, s].map(x => x.p[1] >= altura);
			if (dentro == seguinte)
				return dentro ? [a] : [];
			const u = (altura - q.p[1]) / (s.p[1] - q.p[1]);
			const meio = novo({ ...q, ...Object.fromEntries(['p', 'n', 't', 'olho'].map(c => [c, q[c].map((v, j) => v + (s[c][j] - v) * u)])) });
			return dentro ? [a, meio] : [meio];
		});
		volta.forEach(a => usados.add(r[a]));
		for (let k = 2; k < volta.length; k++)
			fica.push(volta[0], volta[k - 1], volta[k]);
	}
	I.length = 0;
	fica.forEach(i => I.push(i));
	return [...usados];
}

// "folha", em cada ponto da íris, é [-1, para a esquerda da pessoa e para cima, em metros a partir do meio, e quantos metros tem meio olho: negativo no olho direito].
// "tangente" é a esquerda da pessoa, no plano da íris: com a normal, diz ao sombreador para onde é cada lado, com a cabeça em qualquer pose
export function marcarIris(r, I, img, { iris, tapar }) {
	let olhos = 0;
	for (let peca of pecasSoltas(r, I)) {
		if (tapar) { // o fundo que ela ganhou é dela, e não do olho: sai
			const dela = new Set(peca.filter(TAPADO));
			const fica = I.filter((_, i) => ![0, 1, 2].every(k => dela.has(r[I[i - i % 3 + k]])));
			I.length = 0;
			fica.forEach(i => I.push(i));
			peca = peca.filter(q => !dela.has(q));
		}
		let conta = peca.filter(q => Math.abs(q.olho[0]) < 2 && Math.abs(q.olho[1]) < 2);
		if (!conta.length)
			continue;
		const ponta = (f, k) => Math[f](...conta.map(q => k(q)));
		const [largo, alto] = [0, 1].map(k => ponta('max', q => q.olho[k]) - ponta('min', q => q.olho[k]));
		if (largo > LARGA || alto < ALTA)
			continue;
		if (iris.ate) { // o gerador colou um pedaço da pálpebra embaixo dela
			const [cima, baixo] = [ponta('max', q => q.p[1]), ponta('min', q => q.p[1])];
			const noOlho = ponta('max', q => q.olho[1]);
			conta = peca = cortarEmbaixo(r, I, peca, cima + (baixo - cima) * iris.ate);
			for (const q of peca) { // o que sobrou volta à altura que ela tinha
				q.p = [q.p[0], cima + (q.p[1] - cima) / iris.ate, q.p[2]];
				q.olho = [q.olho[0], noOlho + (q.olho[1] - noOlho) / iris.ate];
			}
		}
		const lado = Math.sign(peca[0].p[0]);
		const meio = [0, 1].map(k => (ponta('max', q => q.p[k]) + ponta('min', q => q.p[k])) / 2);
		const metros = (ponta('max', q => q.p[0]) - ponta('min', q => q.p[0])) / largo;
		const frente = unir(peca.reduce((s, q) => s.map((v, k) => v + q.n[k]), [0, 0, 0]));
		const esquerda = unir([1 - frente[0] ** 2, -frente[0] * frente[1], -frente[0] * frente[2]]);
		for (const q of peca)
			Object.assign(q, { folha: [-1, q.p[0] - meio[0], q.p[1] - meio[1], metros * lado], n: frente, tangente: [...esquerda, 1] });
		clarearFundo(r, I, peca, img, iris.branco ?? tapar);
		olhos++;
		console.log(`  íris: ${peca.length} pontos, ${(largo * metros * 1000).toFixed(1)} mm de largura`);
	}
	if (olhos != 2)
		throw new Error(`achei ${olhos} íris, e não duas`);
	for (const q of r)
		q.tangente ??= [1, 0, 0, 1];
}
