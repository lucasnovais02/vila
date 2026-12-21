// Tira uma roupa de um modelo vestido e acerta no corpo padrão. É usado pelo fazer_pecas.mjs. Cada roupa é uma linha em tabelas/roupas.json.
// - A roupa vai para a pose do corpo, com os ossos dele, e segue os mesmos ossos que seguia.
// - O pano que ficaria dentro da pele é empurrado para fora.
// - O corpo é dividido em fatias. A roupa diz quais cobre por inteiro, e o jogo esconde essa pele: nada atravessa, e a mesma roupa serve em outro corpo.
import { abrirModelo, parecida } from './abrir_pessoa.mjs';
import { aparar, daRoupa } from './cortar_pecas.mjs';
import { mudarPose } from './dar_esqueleto.mjs';
import { PONTA, sub, unir } from './animacoes_prontas.mjs';
import { tabela } from './tabelas.mjs';

export const ROUPAS = tabela('roupas');
const PREPARADOS = tabela('preparados');
const FOLGA = .008; // metros entre a pele e o pano
const ALCANCE = .12; // até onde se procura o pano que cobre um ponto da pele
const TORNOZELO = .1; // partes da altura: onde o corpo sem roupa é cortado em linha reta, para receber outros pés
const EMENDA = [.065, .097]; // partes da altura em que um pé trocado vai encostando na perna
const POR_CIMA = .0006; // metros que ele fica por cima da pele, na emenda
const BRACO = /Arm|arm|Hand|Finger|Thumb/;

// fatias do corpo: de qual osso, e em quantos pedaços, do começo ao fim dele. O número da fatia é a posição nesta lista e nunca muda
const FATIAS = { tronco: 10, Thigh: 5, Shin: 5, Foot: 2, UpperArm: 4, Forearm: 3, Hand: 1 };
const INICIO = {};
const PES = 30; // a fatia de tudo o que fica abaixo do corte do tornozelo
Object.entries(FATIAS).reduce((s, [o, n]) => (INICIO[o] = s, s + n), 0);

// da primeira à última fatia do tronco, da perna e do braço
const MEMBROS = [['tronco', 'tronco'], ['Thigh', 'Foot'], ['UpperArm', 'Hand']].map(([a, b]) => [INICIO[a], INICIO[b] + FATIAS[b] - 1]);

// em que fatia está um ponto já pronto para o jogo. -1 é a cabeça e o pescoço, que nunca se escondem
export function fatia(q, ossos, G) {
	if (q.pe)
		return PES;
	const [n, l] = ossos[q.j[0]].split('.');
	if (/Head|Neck|Root/.test(n))
		return -1;
	let parte = { Fingers: 'Hand', Thumb: 'Hand', Toe: 'Foot' }[n] ?? n;
	let t;
	if (FATIAS[parte]) {
		const a = G[parte + '.' + l].P;
		const d = sub(G[PONTA[parte] + '.' + l].P, a);
		t = sub(q.p, a).reduce((s, v, k) => s + v * d[k], 0) / d.reduce((s, v) => s + v * v, 0);
	}
	else {
		parte = 'tronco';
		const baixo = G.Hips.P[1] - .08;
		t = (q.p[1] - baixo) / (G.Neck.P[1] - baixo);
	}
	return INICIO[parte] + Math.min(FATIAS[parte] - 1, Math.max(0, Math.floor(t * FATIAS[parte])));
}

// Corta o corpo em linha reta no tornozelo. Os triângulos de baixo ficam na fatia dos pés, e somem inteiros quando há outros pés
export function cortarTornozelo(v, A) {
	const y = TORNOZELO * A.s;
	const fora = [];
	for (let i = 0; i < v.length; i += 3) {
		const t = [v[i], v[i + 1], v[i + 2]];
		const d = t.map(q => q.p[1] - y);
		for (const lado of [1, -1]) {
			const r = [];
			for (let k = 0; k < 3; k++) {
				const [a, b] = [t[k], t[(k + 1) % 3]];
				const [x, z] = [d[k] * lado, d[(k + 1) % 3] * lado];
				if (x >= 0)
					r.push(a);
				if (x * z < 0)
					r.push(noMeio(a, b, x / (x - z)));
			}
			for (let k = 1; k < r.length - 1; k++)
				fora.push(...[r[0], r[k], r[k + 1]].map(q => lado < 0 ? { ...q, pe: true } : q));
		}
	}
	return fora;
}

// um ponto entre outros dois. Dos ossos, fica com os do mais próximo
function noMeio(a, b, s) {
	const de = k => a[k].map((v, i) => v + (b[k][i] - v) * s);
	return { ...(s < .5 ? a : b), p: de('p'), n: unir(de('n')), t: de('t') };
}

// distância até o triângulo, saindo do ponto p na direção n. Infinito se não acerta
function raio(p, n, [a, b, c]) {
	const e = sub(b, a);
	const f = sub(c, a);
	const h = [n[1] * f[2] - n[2] * f[1], n[2] * f[0] - n[0] * f[2], n[0] * f[1] - n[1] * f[0]];
	const d = e[0] * h[0] + e[1] * h[1] + e[2] * h[2];
	if (Math.abs(d) < 1e-12)
		return Infinity;
	const s = sub(p, a);
	const u = (s[0] * h[0] + s[1] * h[1] + s[2] * h[2]) / d;
	if (u < 0 || u > 1)
		return Infinity;
	const q = [s[1] * e[2] - s[2] * e[1], s[2] * e[0] - s[0] * e[2], s[0] * e[1] - s[1] * e[0]];
	const v = (n[0] * q[0] + n[1] * q[1] + n[2] * q[2]) / d;
	if (v < 0 || u + v > 1)
		return Infinity;
	const t = (f[0] * q[0] + f[1] * q[1] + f[2] * q[2]) / d;
	return t < -.01 ? Infinity : t;
}

// Um pé de outro modelo: perto do corte, a pele dele encosta na superfície da perna deste corpo, e a luz bate igual nos dois.
// corpo vem em triângulos: cada três pontos são um
function emendar(v, corpo, A) {
	const faces = [];
	for (let i = 0; i < corpo.length; i += 3)
		faces.push([corpo[i].p, corpo[i + 1].p, corpo[i + 2].p]);
	v.forEach((q, i) => {
		const t = Math.min(1, Math.max(0, (q.p[1] / A.s - EMENDA[0]) / (EMENDA[1] - EMENDA[0])));
		const a = t * t * (3 - 2 * t);
		if (!a)
			return;
		// o meio da perna na altura do ponto, no osso da canela
		const l = q.p[0] > 0 ? '.L' : '.R';
		const [joelho, tornozelo] = ['Shin', 'Foot'].map(o => A.G[o + l].P);
		const k = (q.p[1] - tornozelo[1]) / (joelho[1] - tornozelo[1]);
		const meio = tornozelo.map((x, c) => x + (joelho[c] - x) * k);
		const fora = unir([q.p[0] - meio[0], 0, q.p[2] - meio[2]]);
		const perto = faces.filter(f => f.some(p => p[1] >= q.p[1]) && f.some(p => p[1] <= q.p[1]) && f[0][0] * q.p[0] > 0);
		const pele = Math.max(...perto.map(f => raio(meio, fora, f)).filter(Number.isFinite));
		if (!Number.isFinite(pele))
			return;
		const p = meio.map((x, c) => x + fora[c] * (pele + POR_CIMA));
		v[i] = { ...q, p: q.p.map((x, c) => x + (p[c] - x) * a), n: unir(q.n.map((n, c) => n * (1 - a) + fora[c] * a)) };
	});
}

// corpo: os pontos prontos do corpo padrão, da mesma função peca
export function cortarRoupa(nome, corpo, A, ossos) {
	const linha = ROUPAS[nome];
	const M = abrirModelo(linha.modelo);
	// "pele": é uma parte do corpo, como os pés, e não um pano
	const pano = linha.pele ? M.tri : M.tri.filter(t => !t.fio && t.cab < .5 && !parecida(t.c, M.pele, .035, 1.9) && t.v.reduce((s, i) => s + M.peso(i, BRACO), 0) / 3 < (linha.manga ? 2 : .5));
	const pose = mudarPose(M.m, PREPARADOS[linha.corpo].juntas);
	// "de" e "ate" são alturas no modelo de origem. O corte é feito já na pose nova, onde aquela altura foi parar
	// um pé é cortado já na pose, para a borda sair na mesma altura do corte do corpo
	const altura = (linha.pele ? pose.pontos : M.P).map(p => p[1]);
	M.alturas = altura;
	M.todos = M.tri;
	const pontos = pano.flatMap(t => {
		const v = t.v.map(i => ({ p: pose.pontos[i], n: pose.normais[i], t: M.T[i], i, cor: t.cor, y: altura[i] }));
		return aparar(v, v.map(q => linha.ate - q.y)).flatMap(v => aparar(v, v.map(q => (q.y ?? altura[q.i]) - linha.de)));
	}).flat();
	const v = daRoupa(M, A, pontos);
	if (linha.pele) {
		emendar(v, corpo, A);
		return { M, v, cobre: linha.cobre_tambem, corte: linha.ate };
	}
	// o ponto de pele mais próximo diz se o pano está fora
	for (const q of v) {
		let perto = null;
		let menor = Infinity;
		for (const c of corpo) {
			const e = (q.p[0] - c.p[0]) ** 2 + (q.p[1] - c.p[1]) ** 2 + (q.p[2] - c.p[2]) ** 2;
			if (e < menor) {
				menor = e;
				perto = c;
			}
		}
		const fora = sub(q.p, perto.p).reduce((s, x, k) => s + x * perto.n[k], 0);
		if (fora < FOLGA && menor < .08 ** 2)
			q.p = q.p.map((x, k) => x + perto.n[k] * (FOLGA - fora));
	}
	const tri = [];
	for (let i = 0; i < v.length; i += 3)
		tri.push([v[i].p, v[i + 1].p, v[i + 2].p]);
	const conta = {};
	for (const c of corpo) {
		const f = fatia(c, ossos, A.G);
		const k = conta[f] ??= [0, 0];
		k[0]++;
		if (tri.some(t => raio(c.p, c.n, t) < ALCANCE))
			k[1]++;
	}
	const inteira = Object.keys(conta).map(Number).filter(f => f >= 0 && (conta[f][1] / conta[f][0] > .9 || linha.cobre_tambem?.includes(f)));
	// a fatia da beirada continua à mostra, por dentro do pano. Sem ela, se veria um buraco no cós ou na manga
	const cobre = inteira.filter(f => MEMBROS.every(([a, b]) => f < a || f > b || (f == a || inteira.includes(f - 1)) && (f == b || inteira.includes(f + 1))));
	return { M, v, cobre };
}
