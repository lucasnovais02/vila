// Mede um modelo, para escrever as tabelas e para achar defeito sem depender do olho. Não muda nada. Uso, a partir da raiz do projeto:
//   node vila_modelos/ferramentas/medir_modelo.mjs juntas mulher_sombra     antes do esqueleto: onde fica o meio de cada braço e perna, em cada altura. Para a coluna "juntas" do preparados.json
//   node vila_modelos/ferramentas/medir_modelo.mjs olhos rosto_mulher       uma foto do rosto com régua, em _Docs/fotos. Para a coluna "olhos" do modelos.json
//   node vila_modelos/ferramentas/medir_modelo.mjs corpo mulher_sombra      fotos do corpo com régua, de frente e de costas. Para o detalhes.json
//   node vila_modelos/ferramentas/medir_modelo.mjs pele mulher_sombra       depois de pronto: em que movimento a pele forma bicos, e onde. Quanto menor a soma, melhor
//   node vila_modelos/ferramentas/medir_modelo.mjs limites mulher_p2        se algum movimento passa do que um corpo humano consegue. Com "mixamo" no lugar do nome, mede todos os que baixamos
import fs from 'node:fs';
import path from 'node:path';
import { RAIZ, tabela } from './tabelas.mjs';
import { inv, ler, mul, PACOTES, rot, som, sub, unir } from './animacoes_prontas.mjs';
import { abrirModelo } from './abrir_pessoa.mjs';
import { mixamo } from './mixamo.mjs';
import { preencher } from './pintar_com_desenho.mjs';
import { fechar } from './png.mjs';

const BICO = 5; // milímetros que um ponto pode se afastar dos vizinhos, a mais que no repouso
const POR_SEGUNDO = 15; // poses medidas
const PIORES = 9;

const letras = (n, c = 3) => n.toFixed(c);
const lugar = p => p.map(v => v.toFixed(4)).join();

// ---------- juntas: corta a malha em fatias, e diz o meio e a largura de cada pedaço
function juntas(nome) {
	const linha = tabela('preparados')[nome];
	if (!linha)
		throw Error(nome + ' não está no preparados.json');
	const m = ler(path.join(RAIZ, '_Arquivo/Biblioteca de modelos personagens', linha.arquivo));
	const { attributes, indices } = m.j.meshes[0].primitives[0];
	const v = m.dados(attributes.POSITION);
	const P = [...Array(v.length / 3)].map((_, i) => v.slice(i * 3, i * 3 + 3));
	const I = m.dados(indices);
	const pe = P.reduce((r, p) => Math.min(r, p[1]), 1 / 0);
	const altura = P.reduce((r, p) => Math.max(r, p[1]), -1 / 0) - pe;
	for (const p of P) {
		p[1] = (p[1] - pe) / altura;
		p[0] /= altura;
		p[2] /= altura;
	}
	console.log('altura | meio em x, meio em z, largura, fundura de cada pedaço, em partes da altura');
	for (let y = .02; y < .9; y += .02) {
		const grupo = new Map();
		const raiz = k => {
			while (grupo.get(k) != k)
				k = grupo.get(k);
			return k;
		};
		const pontos = new Map();
		for (let i = 0; i < I.length; i += 3) {
			const corte = [];
			for (const [a, b] of [[0, 1], [1, 2], [2, 0]]) {
				const [p, q] = [P[I[i + a]], P[I[i + b]]].sort((r, s) => lugar(r) < lugar(s) ? -1 : 1);
				if ((p[1] - y) * (q[1] - y) >= 0)
					continue;
				const s = (y - p[1]) / (q[1] - p[1]);
				const k = lugar(p) + lugar(q);
				pontos.set(k, [p[0] + (q[0] - p[0]) * s, p[2] + (q[2] - p[2]) * s]);
				if (!grupo.has(k))
					grupo.set(k, k);
				corte.push(k);
			}
			if (corte.length == 2)
				grupo.set(raiz(corte[0]), raiz(corte[1]));
		}
		const pedacos = Object.values(Object.groupBy([...pontos.keys()], raiz)).filter(g => g.length > 5).map(g => {
			const [x, z] = [0, 1].map(c => g.map(k => pontos.get(k)[c])).map(l => [Math.min(...l), Math.max(...l)]);
			return [(x[0] + x[1]) / 2, (z[0] + z[1]) / 2, x[1] - x[0], z[1] - z[0]];
		});
		console.log(letras(y, 2), pedacos.sort((a, b) => a[0] - b[0]).map(g => g.map(n => letras(n)).join(' ')).join('  |  '));
	}
}

// ---------- fotos com régua. Vermelho é o meio. As linhas fortes valem dois passos, em partes da altura
function foto(M, saida, { base, quanto, regua, costas }) {
	const LADO = 880;
	const escala = LADO / quanto;
	const s = costas ? -1 : 1;
	const naFoto = ([x, y]) => [(s * x + quanto / 2) * escala, LADO - (y - base) * escala];
	const rgb = Buffer.alloc(LADO * LADO * 3, 90);
	const frente = new Float32Array(LADO * LADO).fill(-9);
	const ponto = ([x, y], cor) => {
		if (x >= 0 && y >= 0 && x < LADO && y < LADO)
			cor.forEach((v, k) => rgb[(y * LADO + x) * 3 + k] = v);
	};
	for (const { v } of M.tri) {
		if (v.every(i => s * M.N[i][2] < 0))
			continue;
		preencher(v.map(i => naFoto(M.P[i])), LADO, LADO, (o, u) => {
			const em = (L, k) => v.reduce((r, i, j) => r + L[i][k] * u[j], 0);
			const z = s * em(M.P, 2);
			if (z <= frente[o])
				return;
			frente[o] = z;
			M.cor(em(M.T, 0), em(M.T, 1)).forEach((x, k) => rgb[o * 3 + k] = x);
		});
	}
	const passos = Math.ceil(quanto / regua);
	for (let i = 0; i < LADO; i += 2) {
		for (let g = -passos; g <= passos; g++)
			if (g % 2 == 0 || i % 12 == 0)
				ponto([Math.round(naFoto([g * regua, 0])[0]), i], g ? [0, 200, 0] : [255, 0, 0]);
		for (let g = Math.ceil(base / regua); g * regua < base + quanto; g++)
			if (g % 2 == 0 || i % 12 == 0)
				ponto([i, Math.round(naFoto([0, g * regua])[1])], [0, 120, 255]);
	}
	const { lugar, tamanho } = !costas && M.linha.olhos || {};
	if (lugar)
		for (let a = 0; a < Math.PI * 2; a += .005)
			for (const l of [-1, 1]) {
				const [c, d] = [Math.cos(a), Math.sin(a)].map(v => Math.sign(v) * Math.sqrt(Math.abs(v)));
				ponto(naFoto([l * lugar[0] + tamanho[0] * c, lugar[1] + tamanho[1] * d]).map(Math.round), [255, 0, 255]);
			}
	const arq = path.join(RAIZ, '_Docs/fotos', `regua_${saida}.png`);
	fs.mkdirSync(path.dirname(arq), { recursive: true });
	fs.writeFileSync(arq, fechar({ w: LADO, h: LADO, rgb }));
	console.log(arq, '\nembaixo:', letras(base, 4), ' em cima:', letras(base + quanto, 4), ' entre as linhas fortes:', regua * 2);
}

function olhos(nome) {
	const M = abrirModelo(nome);
	foto(M, 'olhos_' + nome, { base: M.corte.y + .03, quanto: .11, regua: .005 });
}

function corpo(nome) {
	const M = abrirModelo(nome);
	for (const costas of [false, true])
		for (const [parte, base] of [['tronco', .44], ['pernas', 0]])
			foto(M, `${parte}_${costas ? 'costas' : 'frente'}_${nome}`, { base, quanto: .44, regua: .01, costas });
}

// ---------- o modelo pronto, em qualquer instante de um movimento. Devolve onde está cada nó
function poses(m, an) {
	const pai = {};
	m.j.nodes.forEach((n, i) => n.children?.forEach(c => pai[c] = i));
	const canais = {};
	let dur = 0;
	for (const c of an.channels) {
		const s = an.samplers[c.sampler];
		const t = m.dados(s.input);
		dur = Math.max(dur, t.at(-1));
		(canais[c.target.node] ??= {})[c.target.path] = { t, v: m.dados(s.output) };
	}
	const em = q => {
		const valor = ({ t, v }, k) => {
			const i = Math.max(0, t.findLastIndex(x => x <= q));
			return v.slice(i * k, i * k + k);
		};
		const feito = {};
		const no = i => feito[i] ??= (() => {
			const x = m.j.nodes[i];
			const c = canais[i] ?? {};
			const a = pai[i] == null ? { P: [0, 0, 0], Q: [0, 0, 0, 1] } : no(pai[i]);
			const P = c.translation ? valor(c.translation, 3) : x.translation ?? [0, 0, 0];
			const Q = c.rotation ? valor(c.rotation, 4) : x.rotation ?? [0, 0, 0, 1];
			return { P: som(a.P, rot(a.Q, P)), Q: mul(a.Q, Q) };
		})();
		return no;
	};
	return { dur, em, n: Math.min(16, Math.max(2, Math.round(dur * POR_SEGUNDO))) };
}

const pronto = nome => ler(path.join(RAIZ, 'vila_modelos/pessoas', nome + '.glb'));

// ---------- pele: em cada quadro, quanto cada ponto se afasta da média dos vizinhos, comparado com o repouso
function pele(nome) {
	const m = pronto(nome);
	const J = m.j;
	const { attributes: A, indices } = J.meshes[J.nodes.find(n => n.name == 'corpo').mesh].primitives[0];
	const [P, Jo, W, I] = [A.POSITION, A.JOINTS_0, A.WEIGHTS_0, indices].map(k => m.dados(k));
	const ossos = J.skins[0].joints;
	const nomes = ossos.map(i => J.nodes[i].name);
	// pontos no mesmo lugar contam como um
	const numero = new Map();
	const primeiro = [];
	const dono = [...Array(P.length / 3)].map((_, i) => {
		const k = lugar(P.slice(i * 3, i * 3 + 3));
		if (!numero.has(k)) {
			numero.set(k, primeiro.length);
			primeiro.push(i);
		}
		return numero.get(k);
	});
	const vizinhos = primeiro.map(() => new Map());
	const base = primeiro.map(i => P.slice(i * 3, i * 3 + 3));
	for (let i = 0; i < I.length; i += 3)
		for (const [a, b] of [[0, 1], [1, 2], [2, 0]]) {
			const [x, y] = [dono[I[i + a]], dono[I[i + b]]];
			if (x == y)
				continue;
			const peso = 1 / (Math.hypot(...sub(base[x], base[y])) + 1e-4);
			vizinhos[x].set(y, peso);
			vizinhos[y].set(x, peso);
		}
	const afasta = (X, j) => {
		const r = [0, 0, 0];
		let total = 0;
		for (const [q, d] of vizinhos[j]) {
			total += d;
			for (let c = 0; c < 3; c++)
				r[c] += X[q][c] * d;
		}
		return total ? Math.hypot(...r.map((x, c) => X[j][c] - x / total)) : 0;
	};
	const repouso = base.map((_, j) => afasta(base, j));
	const manda = i => nomes[Jo[[0, 1, 2, 3].reduce((b, k) => W[i * 4 + k] > W[i * 4 + b] ? k : b, 0) + i * 4]];
	const linhas = J.animations.map(an => {
		const { dur, em, n } = poses(m, an);
		const partes = {};
		let ruins = 0;
		let pior = [0, ''];
		for (let f = 0; f < n; f++) {
			const no = em(dur * f / n);
			const leva = ossos.map((i, k) => {
				const antes = m.no[nomes[k]];
				const agora = no(i);
				const q = mul(agora.Q, inv(antes.Q));
				return { q, t: sub(agora.P, rot(q, antes.P)) };
			});
			const X = primeiro.map((i, j) => {
				const r = [0, 0, 0];
				for (let k = 0; k < 4; k++) {
					const w = W[i * 4 + k];
					if (!w)
						continue;
					const { q, t } = leva[Jo[i * 4 + k]];
					rot(q, base[j]).forEach((v, c) => r[c] += w * (v + t[c]));
				}
				return r;
			});
			for (let j = 0; j < X.length; j++) {
				const mm = (afasta(X, j) - repouso[j]) * 1000;
				if (mm <= BICO)
					continue;
				ruins++;
				const o = manda(primeiro[j]);
				partes[o.split('.')[0]] = (partes[o.split('.')[0]] ?? 0) + 1;
				if (mm > pior[0])
					pior = [mm, `${o}, altura ${letras(base[j][1], 2)} m`];
			}
		}
		const onde = Object.entries(partes).sort((a, b) => b[1] - a[1]).slice(0, 3).map(([o, c]) => `${o} ${(c / n).toFixed(1)}`).join(', ');
		return { ruins: ruins / n, texto: `${an.name.padEnd(22)} ${(ruins / n).toFixed(1).padStart(6)} bicos por quadro, o pior com ${pior[0].toFixed(0)} mm (${pior[1]}). ${onde}` };
	});
	for (const l of linhas.sort((a, b) => b.ruins - a.ruins).slice(0, PIORES))
		console.log(l.texto);
	console.log('soma', linhas.reduce((s, l) => s + l.ruins, 0).toFixed(0));
}

// ---------- limites: o que um corpo humano consegue, em graus. Um modelo nosso, ou "mixamo", para todos os movimentos baixados, antes de escolher um
const DO_CORPO = { peito: 'Chest', quadril: 'Hips', braco: 'UpperArm', ante: 'Forearm', mao: 'Hand', coxa: 'Thigh', canela: 'Shin', pe: 'Foot', lado: ['.L', '.R'] };
const DO_PACOTE = { peito: 'spine_03', quadril: 'pelvis', braco: 'upperarm', ante: 'lowerarm', mao: 'hand', coxa: 'thigh', canela: 'calf', pe: 'foot', lado: ['_l', '_r'] };
// braço para trás, cotovelo para fora do lado certo e joelho ao contrário
const HUMANO = { atras: 60, cotovelo: 12, joelho: 12 };
const QUASE_RETO = 14;

function limitesDe(m, an, K) {
	const { dur, em } = poses(m, an);
	const soma = (a, b) => a.reduce((s, v, k) => s + v * b[k], 0);
	const graus = x => Math.acos(Math.max(-1, Math.min(1, x))) * 180 / Math.PI;
	const r = { atras: 0, lado: 0, cotovelo: 0, joelho: 0, coxa: 0 };
	const quadros = Math.max(8, Math.min(60, Math.round(dur * 20)));
	for (let f = 0; f < quadros; f++) {
		const no = em(dur * f / quadros);
		const o = n => no(m.j.nodes.findIndex(x => x.name == n));
		const rumo = (de, ate, l) => unir(sub(o(K[ate] + l).P, o(K[de] + l).P));
		const solto = (osso, v) => rot(inv(mul(o(osso).Q, inv(m.no[osso].Q))), v); // como o osso estaria no repouso
		for (const l of K.lado) {
			const braco = solto(K.peito, rumo('braco', 'ante', l));
			const sobe = graus(-braco[1]);
			if (braco[2] < -Math.abs(braco[0]))
				r.atras = Math.max(r.atras, sobe);
			else if (Math.abs(braco[0]) > Math.abs(braco[2]))
				r.lado = Math.max(r.lado, sobe);
			const coxa = solto(K.quadril, rumo('coxa', 'canela', l));
			r.coxa = Math.max(r.coxa, Math.atan2(coxa[2], -coxa[1]) * 180 / Math.PI);
			// o cotovelo dobra para a frente, e o joelho, para trás
			for (const [junta, de, meio, ate, frente] of [['cotovelo', 'braco', 'ante', 'mao', 1], ['joelho', 'coxa', 'canela', 'pe', -1]]) {
				const osso = K[de] + l;
				const reto = unir(sub(m.no[K[meio] + l].P, m.no[osso].P));
				const dobra = solto(osso, rumo(meio, ate, l));
				const quanto = graus(soma(reto, dobra));
				const lado = sub(dobra, reto.map(x => x * soma(dobra, reto)));
				const certo = lado[2] / (Math.hypot(...lado) || 1) * frente;
				if (quanto > QUASE_RETO && certo < .5)
					r[junta] = Math.max(r[junta], quanto * (1 - certo) / 2);
			}
		}
	}
	return r;
}

function limites(nome) {
	const lista = [];
	if (nome == 'mixamo') {
		const achar = d => fs.readdirSync(d, { withFileTypes: true }).flatMap(x => x.isDirectory() ? achar(path.join(d, x.name)) : x.name.endsWith('.fbx') ? [path.join(d, x.name)] : []);
		for (const arq of achar(PACOTES.mixamo)) {
			const n = path.relative(PACOTES.mixamo, arq).replaceAll('\\', '/').slice(0, -4);
			const m = mixamo(n);
			const an = m.j.animations.find(a => /mixamo/.test(a.name)) ?? m.j.animations[0];
			if (an)
				lista.push([n, limitesDe(m, an, DO_PACOTE)]);
		}
	}
	else {
		const m = pronto(nome);
		m.j.animations.forEach(an => lista.push([an.name, limitesDe(m, an, DO_CORPO)]));
	}
	console.log('em graus. Um asterisco passa do que um corpo humano consegue');
	for (const [n, r] of lista)
		console.log(n.padEnd(44), Object.entries(r).map(([k, v]) => `${k} ${v.toFixed(0).padStart(3)}${v > (HUMANO[k] ?? 999) ? '*' : ' '}`).join('  '));
}

const MEDIDAS = { corpo, juntas, limites, olhos, pele };
const [qual, nome] = process.argv.slice(2);
if (!MEDIDAS[qual] || !nome)
	console.log(fs.readFileSync(new URL(import.meta.url), 'utf8').split('\n').slice(0, 6).join('\n'));
else
	MEDIDAS[qual](nome);
