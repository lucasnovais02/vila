// Prepara as peças de pessoa: de cada modelo saem uma cabeça e um corpo que servem em todos os outros.
// Cada modelo é preparado uma vez só. Quem junta as peças é o jogo, em montagem.gd, lendo dados/npcs.json.
// Faz também as roupas de roupas.json, com a ajuda do cortar_roupa.mjs. Vão para vila_modelos/roupas/, em uma pasta por parte.
// E os cabelos de cabelos.json, que vão para vila_modelos/cabelos/ e servem em cabeça careca.
// Um modelo com "so_cabeca" vai para vila_modelos/cabecas/, sem corpo nem movimentos, que vêm de quem empresta o corpo.
// Uso, a partir da raiz do projeto: node vila_modelos/ferramentas/fazer_pecas.mjs        (todos, ou só os nomes informados)
//
// O que torna as peças iguais, e por que tudo encaixa:
// - O pescoço é cortado no ponto mais fino e levado à mesma medida, a do encaixe.json, com o osso da cabeça bem no centro do corte.
// - Os ossos têm a mesma direção em todos, então a cabeça de um se mexe certo no corpo de outro.
// - Os movimentos são do corpo, acertados para o tamanho dele por animar_pecas.mjs: braço curto ou comprido, a mão chega na caixa.
// - O pescoço e o osso do quadril ficam na altura do tipo de corpo, masculino ou feminino. O encaixe é o mesmo nos dois.
// - Peso, barriga e outras medidas são deformações guardadas no corpo. O pescoço nunca muda, para o encaixe não se perder.
// - A pele é marcada na imagem, e o cabelo e os tecidos, na malha. O jogo muda as cores na hora.
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { RAIZ, tabela } from './tabelas.mjs';
import { mul, inv, rot, sub, matriz, PONTA } from './animacoes_prontas.mjs';
import { abrirModelo, brilho, MODELOS, parecida } from './abrir_pessoa.mjs';
import { ajustar, indexar, OSSOS, padrao, PAI, peca } from './cortar_pecas.mjs';
import { CABELOS, cortarCabelo } from './cortar_cabelo.mjs';
import { cortarRoupa, cortarTornozelo, fatia, ROUPAS } from './cortar_roupa.mjs';
import { gravar } from './glb.mjs';
import { deslocamentos } from './medidas.mjs';
import { MEIOS, repartir } from './meia_dobra.mjs';
import { DA_MAO, SOLTOS, trocarMaos } from './trocar_maos.mjs';
import { lugarDasPontas, PONTAS, repartirPontas } from './pontas_dos_dedos.mjs';
import { marcarIris } from './iris.mjs';
import { palpebra } from './palpebra.mjs';
import { alisarRelevo, assumirMedidas, mudarProporcao } from './proporcao.mjs';
import { esticar, preencher } from './pintar_com_desenho.mjs';
import { fechar } from './png.mjs';

const LADO_DA_IMAGEM = tabela('encaixe').lado_da_imagem;
const MEDIDAS = tabela('medidas');
const NUS = tabela('preparados');
// os ossos a mais entram no fim, para os outros não mudarem de número
const COMUNS = [...OSSOS, ...Object.keys(MEIOS), ...Object.keys(PONTAS)];
const pai = o => SOLTOS[o] ?? DA_MAO[o] ?? PONTAS[o] ?? PAI[MEIOS[o] ?? o];
// "meio_do_ombro", em modelos.json: [de, ate], em partes do braço contadas da junta. O osso de meia dobra do ombro segura a pele perto da junta;
// na dobra de trás da axila, longe dela, ele a deixava no ar quando o braço ia à frente, e sobravam pontas embaixo do braço
function pertoDoOmbro(p, G, faixa, meio) {
	if (!faixa || !meio.startsWith('Ombro'))
		return 1;
	const [ombro, cotovelo] = ['UpperArm', 'Forearm'].map(o => G[o + meio.slice(-2)].P);
	const braco = sub(cotovelo, ombro);
	const t = sub(p, ombro).reduce((s, x, k) => s + x * braco[k], 0) / braco.reduce((s, x) => s + x * x, 0);
	return 1 - Math.min(1, Math.max(0, (t - faixa[0]) / (faixa[1] - faixa[0])));
}
const suave = (x, y, v) => { const u = Math.min(1, Math.max(0, (v - x) / (y - x))); return u * u * (3 - 2 * u); };
// "coxa_solta", em modelos.json: [de, ate], em metros ao longo da coxa, contados da junta dela. Ali a pele passa do quadril para a coxa.
// Com a passagem comprida demais, a raiz da coxa ficava no meio do caminho entre os dois ossos, e afinava pela metade com a perna alta
// O terceiro, se houver, é quanto disso vale, de 0 a 1. Inteiro, com a perna aberta para o lado, a pele de fora subia mais que o pano da cueca e fazia um dente
// O quarto, se houver, é quanto vale na face de dentro. Presa ao quadril até o meio da coxa, com a perna alta ela saltava 4 cm de uma vez, e fazia um degrau junto da virilha
const POR_DENTRO = [.02, .13]; // como [de, ate]: ali a virilha fica mais baixa que a junta
function soltarCoxa(q, G, [de, ate, quanto = 1, dentro = 0]) {
	const w = [...q.w];
	for (const l of ['.L', '.R']) {
		const k = ['Hips', 'Thigh' + l].map(o => q.j.findIndex((i, n) => q.w[n] && OSSOS[i] == o));
		if (k.some(i => i < 0))
			continue;
		const [a, b] = ['Thigh', 'Shin'].map(o => G[o + l].P);
		const coxa = sub(b, a);
		const passou = sub(q.p, a).reduce((s, x, i) => s + x * coxa[i], 0) / Math.hypot(...coxa);
		const juntos = w[k[0]] + w[k[1]];
		const parte = w[k[1]] / juntos;
		// a frente da coxa e o lado de fora; por dentro, só até o meio dela. Entre as pernas e no glúteo a pele precisa da passagem comprida, senão estica e amassa
		const rumo = sub(G['Toe' + l].P, G['Foot' + l].P);
		const frente = ((q.p[0] - a[0]) * rumo[0] + (q.p[2] - a[2]) * rumo[2]) / Math.hypot(rumo[0], rumo[2]);
		const fora = (q.p[0] - a[0]) * Math.sign(a[0]);
		const porFora = suave(-.03, .05, frente) * suave(-.08, -.03, fora) * quanto;
		const porDentro = suave(-.07, -.02, frente) * suave(-.11, -.06, fora) * suave(0, .02, -fora) * dentro;
		const puxa = suave(.15, .4, parte);
		const falta = (x, y) => Math.max(0, suave(x, y, passou) - parte);
		const nova = parte + puxa * Math.max(falta(de, ate) * porFora, falta(...POR_DENTRO) * porDentro);
		[w[k[0]], w[k[1]]] = [juntos * (1 - nova), juntos * nova];
	}
	return { ...q, w };
}
// "ombro_ligado", em modelos.json: [de, ate, quanto]. Os dois primeiros em metros para o lado, contados do meio do corpo; o outro, de 0 a 1. Ali o alto do ombro passa do tronco para a clavícula.
// Preso ao peito, ao pescoço e à cabeça, ele ficava para trás quando o braço subia, e abria um dente entre o pescoço e o braço
const ALTO_DO_OMBRO = [-.05, .03]; // em metros, contados da junta do braço
function ligarOmbro(q, G, [de, ate, quanto]) {
	const w = [...q.w];
	const j = [...q.j];
	const l = q.p[0] * G['UpperArm.L'].P[0] > 0 ? '.L' : '.R';
	const doTronco = j.flatMap((i, n) => w[n] && ['Chest', 'Neck', 'Head'].includes(OSSOS[i]) ? [n] : []);
	const n = j.findIndex((i, k) => w[k] && OSSOS[i] == 'Clavicle' + l);
	if (n < 0 || !doTronco.length)
		return q;
	const tronco = doTronco.reduce((s, k) => s + w[k], 0);
	const juntos = tronco + w[n];
	const parte = w[n] / juntos;
	const nova = parte + (Math.max(parte, quanto * suave(de, ate, Math.abs(q.p[0]))) - parte) * suave(...ALTO_DO_OMBRO, q.p[1] - G['UpperArm' + l].P[1]);
	for (const k of doTronco)
		w[k] *= juntos * (1 - nova) / tronco;
	w[n] = juntos * nova;
	return { ...q, w };
}
const abaixo = (o, junta) => o == junta || !!PAI[o] && abaixo(PAI[o], junta);
const FAIXA_DO_PESCOCO = .03; // partes da altura, para cima e para baixo do corte

// Perto do corte do pescoço, a pele vai chegando à cor do rosto. A cabeça e o corpo se encontram na mesma cor, e a emenda some
function igualarPescoco(M) {
	const { w, h, rgb } = M.img;
	const c = M.corte;
	const raio = Math.max(c.l, c.f);
	const feito = new Uint8Array(w * h);
	for (const t of M.tri) {
		const longe = Math.max(...t.v.map(i => Math.hypot(M.P[i][0] - c.x, M.P[i][2] - c.z)));
		// no tubo do pescoço tudo é pele, por mais escura que seja a sombra. Em volta pode haver gola
		if (t.fio || Math.abs(t.y - c.y) > FAIXA_DO_PESCOCO * 2 || longe > raio || longe > raio * .66 && !parecida(t.c, M.pele, .06, 3))
			continue;
		preencher(t.v.map(i => [M.T[i][0] * w, M.T[i][1] * h]), w, h, (o, u) => {
			const y = t.v.reduce((s, i, k) => s + M.P[i][1] * u[k], 0);
			const quanto = 1 - Math.abs(y - c.y) / FAIXA_DO_PESCOCO;
			if (feito[o] || quanto <= 0)
				return;
			feito[o] = 1;
			for (let k = 0; k < 3; k++)
				rgb[o * 3 + k] += (M.pele[k] - rgb[o * 3 + k]) * Math.min(1, quanto * 1.4);
		});
	}
}

// Cabeça e corpo são pintados separados, e o pescoço não sabe que há um queixo em cima. Com "sombra_do_queixo" em modelos.json, de 0 a 1, este faz o lugar do igualarPescoco:
// o tubo do pescoço vai à cor da pele, sem mexer no queixo, e escurece com a mesma conta nas duas peças. Alturas contadas do corte, em partes da altura
const QUEIXO = { tubo: [1.15, 1.6], comeca: [-.045, -.005], acaba: [.034, .048], na_nuca: .3, embaixo: [.15, .6], tom: [.85, 1, 1.05] };
function sombrearPescoco(M) {
	const { w, h, rgb } = M.img;
	const c = M.corte;
	const forca = M.linha.sombra_do_queixo;
	const entre = ([a, b], x) => {
		const t = Math.min(1, Math.max(0, (x - a) / (b - a)));
		return t * t * (3 - 2 * t);
	};
	const tem = new Uint8Array(w * h);
	for (const t of M.tri)
		preencher(t.v.map(i => [M.T[i][0] * w, M.T[i][1] * h]), w, h, (o, u) => {
			if (tem[o])
				return;
			tem[o] = 1;
			const em = (L, k) => t.v.reduce((s, i, j) => s + L[i][k] * u[j], 0);
			const [x, y, z] = [em(M.P, 0) - c.x, em(M.P, 1) - c.y, em(M.P, 2) - c.z];
			if (y < QUEIXO.comeca[0] || y > QUEIXO.acaba[1] || t.fio)
				return;
			const tubo = 1 - entre(QUEIXO.tubo, Math.hypot(x / c.l, z / c.f) * 2);
			const liso = tubo * Math.min(1, Math.max(0, 1 - Math.abs(y) / FAIXA_DO_PESCOCO) * 1.4);
			const daFrente = QUEIXO.na_nuca + (1 - QUEIXO.na_nuca) * entre([-c.f / 2, c.f / 2], z);
			const escuro = forca * Math.max(tubo * daFrente, entre(QUEIXO.embaixo, -em(M.N, 1)) * entre([-.01, .01], y)) * entre(QUEIXO.comeca, y) * (1 - entre(QUEIXO.acaba, y));
			for (let k = 0; k < 3; k++) {
				const v = rgb[o * 3 + k] + (M.pele[k] - rgb[o * 3 + k]) * liso;
				rgb[o * 3 + k] = v * (1 - escuro * QUEIXO.tom[k]);
			}
		});
	esticar(tem, rgb, w); // a cor nova passa da beirada de cada recorte da imagem. Sem isto, a antiga vazava em riscos
}

// O mesmo, para uma parte do corpo que vem de outro modelo, como os pés
function igualarBorda(M, corte) {
	const { w, h, rgb } = M.img;
	// o tom médio da parte trocada passa a ser o da pele do modelo dela, que o jogo já sabe acertar com a do rosto
	const perto = M.todos.filter(t => t.y > corte * .3 && t.y < corte).map(t => t.c);
	const ganho = [0, 1, 2].map(k => M.pele[k] / perto.map(c => c[k]).sort((a, b) => a - b)[perto.length >> 1]);
	for (let i = 0; i < rgb.length; i++)
		rgb[i] = Math.min(255, rgb[i] * ganho[i % 3]);
	const feito = new Uint8Array(w * h);
	for (const t of M.todos)
		if (Math.abs(t.y - corte) < FAIXA_DO_PESCOCO * 2)
			preencher(t.v.map(i => [M.T[i][0] * w, M.T[i][1] * h]), w, h, (o, u) => {
				const y = t.v.reduce((s, i, k) => s + M.alturas[i] * u[k], 0);
				const quanto = Math.min(1, 1.4 - Math.abs(y - corte) / FAIXA_DO_PESCOCO * 1.4);
				if (feito[o] || quanto <= 0)
					return;
				feito[o] = 1;
				for (let k = 0; k < 3; k++)
					rgb[o * 3 + k] += (M.pele[k] - rgb[o * 3 + k]) * quanto;
			});
}

// a imagem no tamanho do jogo, com a pele marcada na quarta cor
function imagemComPele(M) {
	// onde há pele, a quarta cor é cheia. Onde não há, não chega a zero, porque a Godot mexe nas cores do que é transparente
	const { w, h, rgb } = M.img;
	const quarta = Buffer.alloc(w * h);
	let n = 0;
	for (let i = 0; i < w * h; i++) {
		const e = parecida([rgb[i * 3], rgb[i * 3 + 1], rgb[i * 3 + 2]], M.pele, .035, 1.75);
		quarta[i] = e ? 255 : 64;
		n += e;
	}
	const passo = Math.max(1, w / LADO_DA_IMAGEM | 0);
	const W = w / passo;
	const H = h / passo;
	const menor = { w: W, h: H, rgb: Buffer.alloc(W * H * 3), quarta: Buffer.alloc(W * H) };
	for (let y = 0; y < H; y++)
		for (let x = 0; x < W; x++) {
			const s = [0, 0, 0, 0];
			for (let b = 0; b < passo; b++)
				for (let a = 0; a < passo; a++) {
					const i = (y * passo + b) * w + x * passo + a;
					for (let q = 0; q < 3; q++)
						s[q] += rgb[i * 3 + q];
					s[3] += quarta[i];
				}
			const n = passo * passo;
			for (let q = 0; q < 3; q++)
				menor.rgb[(y * W + x) * 3 + q] = s[q] / n + .5;
			menor.quarta[y * W + x] = s[3] / n;
		}
	return menor;
}

// monta o arquivo: ossos, corpo, cabeça, o cabelo de baixo do chapéu e a imagem
function fazer(nome) {
	const abrir = n => n == padrao.nome ? padrao : abrirModelo(n);
	const linha = ROUPAS[nome];
	const cabelo = CABELOS[nome];
	let M = cabelo ? abrirModelo(cabelo.modelo ?? cabelo.cabeca) : abrir(linha?.corpo ?? nome);
	const A = ajustar(M);
	// o corpo sem roupa pode receber outros pés
	const corpo = (M, A) => NUS[M.nome]?.juntas ? cortarTornozelo(peca(M, A, false), A) : peca(M, A, false);
	const pecas = linha ? {} : cabelo ? { cabelo: cortarCabelo(M, A, cabelo) } : { corpo: M.linha.so_cabeca ? null : corpo(M, A), cabeca: peca(M, A, true) };
	if (!pecas.corpo)
		delete pecas.corpo;
	let cobre = [];
	if (linha) {
		const tipo = M.tipo;
		const r = cortarRoupa(nome, corpo(M, A), A, OSSOS);
		M = r.M;
		M.tipo = tipo;
		pecas[linha.parte] = r.v;
		cobre = r.cobre;
		if (r.corte)
			igualarBorda(M, r.corte);
	}
	if (M.linha.proporcao && pecas.corpo) {
		const leva = mudarProporcao(A.G, M.linha.proporcao);
		pecas.corpo = pecas.corpo.map(q => leva(q, OSSOS));
	}
	// quem tem "mao" em modelos.json recebe a de outro modelo, com os ossos dela
	const troca = M.linha.mao && pecas.corpo ? trocarMaos(M, A.G, OSSOS, pecas.corpo) : null;
	if (troca)
		pecas.corpo = troca.corpo;
	const TODOS = troca ? [...COMUNS, ...Object.keys(DA_MAO), ...(tabela('maos')[M.linha.mao].leque ? Object.keys(SOLTOS) : [])] : COMUNS;
	const pontas = troca ? {} : lugarDasPontas(A.G, pecas.corpo ?? [], OSSOS);
	const G = { ...A.G, ...Object.fromEntries(Object.entries(MEIOS).map(([o, dobra]) => [o, A.G[dobra]])), ...pontas };
	const J = { asset: { version: '2.0', generator: 'fazer_pecas.mjs' }, scene: 0, scenes: [{ nodes: [0] }], nodes: [], meshes: [], skins: [], materials: [{ name: 'pessoa', pbrMetallicRoughness: { baseColorTexture: { index: 0 }, metallicFactor: 0 } }], textures: [{ source: 0 }], images: [], accessors: [], bufferViews: [] };
	const B = [];
	let fim = 0;
	const por = (x, target) => {
		J.bufferViews.push({ buffer: 0, byteOffset: fim, byteLength: x.length, ...(target ? { target } : {}) });
		const c = Buffer.concat([x, Buffer.alloc((4 - x.length % 4) % 4)]);
		B.push(c);
		fim += c.length;
		return J.bufferViews.length - 1;
	};
	const acc = (v, type, ct = 5126, target = 34962, limites, normal) => {
		const n = { SCALAR: 1, VEC2: 2, VEC3: 3, VEC4: 4, MAT4: 16 }[type];
		const f = v.flat();
		const a = { bufferView: por(Buffer.from({ 5126: Float32Array, 5125: Uint32Array, 5121: Uint8Array }[ct].from(f).buffer), target), componentType: ct, count: f.length / n, type, ...(normal ? { normalized: true } : {}) };
		if (limites)
			for (const [q, g] of [['min', Math.min], ['max', Math.max]])
				a[q] = [0, 1, 2].map(c => v.reduce((r, p) => g(r, Math.fround(p[c])), q == 'min' ? 1 / 0 : -1 / 0));
		return J.accessors.push(a) - 1;
	};
	J.nodes.push({ name: 'pessoa', children: [1], extras: { pele: M.pele, tipo: M.linha.corpo, limites: M.tipo.limites, cobre: cobre.reduce((s, f) => s + 2 ** f, 0), ...((cabelo ?? M.linha).facetas ? { facetas: (cabelo ?? M.linha).facetas } : {}), ...(M.linha.cabelos.length ? {} : { careca: true }), ...(M.linha.pescoco && !cabelo && !linha ? { pescoco: M.linha.pescoco } : {}), ...(M.linha.olhos && !linha && !cabelo ? { pisca: true } : {}), afasta_a_carga: Object.fromEntries(Object.entries(MEDIDAS).flatMap(([n, m]) => m.afasta_a_carga ? [[n, m.afasta_a_carga]] : [])), brilhos: M.brilhos, tecidos: M.linha.tecidos.map(t => t.nome).slice(0, 2), ...(M.chapeu ? { chapeu: [...sub(A.cabeca(M.chapeu.assento), A.meio), M.chapeu.tamanho * A.sc] } : {}) } }, { name: 'Rig', children: [...Object.keys(pecas), 'Root'].map((_, i) => i + 2) }, ...Object.keys(pecas).map((name, mesh) => ({ name, mesh, skin: 0 })));
	const id = Object.fromEntries(TODOS.map((o, i) => [o, i + J.nodes.length]));
	for (const o of TODOS) {
		const p = G[pai(o)];
		const f = TODOS.filter(x => pai(x) == o).map(x => id[x]);
		J.nodes.push({ name: o, translation: p ? rot(inv(p.Q), sub(G[o].P, p.P)) : G[o].P, rotation: p ? mul(inv(p.Q), G[o].Q) : G[o].Q, ...(f.length ? { children: f } : {}) });
	}
	for (const [parte, pontos] of Object.entries(pecas)) {
		let { r, I } = indexar(pontos);
		if (parte == 'cabeca' && M.linha.iris)
			marcarIris(r, I, M.img, M.linha);
		if (parte == 'cabeca' && M.linha.palpebra) {
			const dela = palpebra(r, I, M.img, M.pele);
			r.push(...dela.pontos);
			I.push(...dela.I);
		}
		const medir = (medidas = MEDIDAS) => deslocamentos(medidas, { v: r, I, ossos: OSSOS, G, PONTA, origem: A.meio, preso: p => Math.min(1, Math.max(0, 1 - (A.meio[1] - .05 - p[1]) / .06)) });
		if (parte == 'corpo' && M.linha.proporcao) {
			const { medidas = {}, engrossa = {}, alisa } = M.linha.proporcao;
			if (alisa)
				r = alisarRelevo(r, I, OSSOS, alisa);
			r = assumirMedidas(r, { ...medidas, propria: 1 }, () => medir({ ...MEDIDAS, propria: { engrossa } }));
		}
		const D = parte == 'cabeca' || parte == 'cabelo' ? [] : medir();
		// só se guardam os pontos que se mexem
		const alvo = d => {
			const i = d.flatMap((x, k) => Math.hypot(...x) > 1e-4 ? [k] : []);
			const v = i.map(k => d[k]);
			const lim = [0, 1, 2].map(c => [Math.min(0, ...v.map(x => x[c])), Math.max(0, ...v.map(x => x[c]))].map(Math.fround));
			return J.accessors.push({ componentType: 5126, count: d.length, type: 'VEC3', min: lim.map(l => l[0]), max: lim.map(l => l[1]), sparse: { count: i.length, indices: { bufferView: por(Buffer.from(Uint32Array.from(i).buffer)), componentType: 5125 }, values: { bufferView: por(Buffer.from(Float32Array.from(v.flat()).buffer)) } } }) - 1;
		};
		const presos = r.map(q => {
			if (q.mao)
				return { j: [0, 1, 2, 3].map(k => TODOS.indexOf(q.mao[k]?.[0] ?? 'Root')), w: [0, 1, 2, 3].map(k => q.mao[k]?.[1] ?? 0) };
			if (M.linha.coxa_solta && parte == 'corpo')
				q = soltarCoxa(q, G, M.linha.coxa_solta);
			if (M.linha.ombro_ligado && parte == 'corpo')
				q = ligarOmbro(q, G, M.linha.ombro_ligado);
			const comum = repartir(q, TODOS, abaixo, meio => pertoDoOmbro(q.p, G, M.linha.meio_do_ombro, meio));
			return troca ? comum : repartirPontas(comum, q.p, TODOS, pontas);
		});
		const targets = D.map(d => ({ POSITION: alvo(d.p), NORMAL: alvo(d.n) }));
		J.meshes.push({ ...(D.length ? { extras: { targetNames: D.map(d => d.nome) }, weights: D.map(() => 0) } : {}), name: nome + '_' + parte, primitives: [{ attributes: { POSITION: acc(r.map(q => q.p), 'VEC3', 5126, 34962, true), NORMAL: acc(r.map(q => q.n), 'VEC3'), TEXCOORD_0: acc(r.map(q => q.t), 'VEC2'), ...(r[0].tangente ? { TANGENT: acc(r.map(q => q.tangente), 'VEC4') } : {}), ...(r[0].olho ? { TEXCOORD_1: acc(r.map(q => q.olho), 'VEC2') } : {}), ...(r.at(-1).folha ? { TEXCOORD_2: acc(r.map(q => q.folha?.slice(0, 2) ?? [0, 0]), 'VEC2'), TEXCOORD_3: acc(r.map(q => q.folha?.slice(2) ?? [0, 0]), 'VEC2') } : {}), JOINTS_0: acc(presos.map(q => q.j), 'VEC4', 5121), WEIGHTS_0: acc(presos.map(q => q.w), 'VEC4'), COLOR_0: acc(r.map(q => [0, 1, 2].map(k => q.cor === k ? 255 : 0).concat(parte == 'corpo' ? fatia(q, OSSOS, G) + 1 : 0)), 'VEC4', 5121, 34962, false, true) }, indices: acc(I, 'SCALAR', 5125, 34963), material: 0, ...(D.length ? { targets } : {}) }] });
	}
	if (M.chapeu && pecas.cabeca) {
		const { P, N, C } = M.chapeu.cabelo;
		const fio = M.tri.filter(t => t.cor === 0).sort((a, b) => brilho(a.c) - brilho(b.c));
		const luz = C.map(c => c[0]);
		const lo = Math.min(...luz);
		const hi = Math.max(...luz);
		const v = P.map((p, i) => {
			const t = fio[Math.floor((.25 + .5 * (luz[i - i % 3] - lo) / (hi - lo || 1)) * fio.length)];
			return { p: A.cabeca(p), n: N[i], t: [0, 1].map(k => t.v.reduce((s, a) => s + M.T[a][k], 0) / 3) };
		});
		J.nodes.push({ name: 'sem_chapeu', mesh: 2, skin: 0 });
		J.nodes[1].children.push(J.nodes.length - 1);
		J.meshes.push({ name: nome + '_sem_chapeu', primitives: [{ attributes: { POSITION: acc(v.map(q => q.p), 'VEC3', 5126, 34962, true), NORMAL: acc(v.map(q => q.n), 'VEC3'), TEXCOORD_0: acc(v.map(q => q.t), 'VEC2'), JOINTS_0: acc(v.map(() => [OSSOS.indexOf('Head'), 0, 0, 0]), 'VEC4', 5121), WEIGHTS_0: acc(v.map(() => [1, 0, 0, 0]), 'VEC4'), COLOR_0: acc(v.map(() => [255, 0, 0, 255]), 'VEC4', 5121, 34962, false, true) }, material: 0 }] });
	}
	const prender = ossos => J.skins.push({ skeleton: id.Root, joints: ossos.map(o => id[o]), inverseBindMatrices: acc(ossos.map(o => {
			const q = inv(G[o].Q);
			return matriz(q, rot(q, G[o].P).map(v => -v));
		}), 'MAT4', 5126, 0) }) - 1;
	prender(TODOS);
	// a cabeça veste também corpos sem a mão nova, que não têm os ossos dela
	if (troca) {
		const comuns = prender(COMUNS);
		for (const n of J.nodes)
			if (n.mesh !== undefined && !J.meshes[n.mesh].name.endsWith('_corpo'))
				n.skin = comuns;
	}
	if (!linha && !cabelo)
		(M.linha.sombra_do_queixo ? sombrearPescoco : igualarPescoco)(M);
	troca?.pintar();
	J.images.push({ bufferView: por(fechar(imagemComPele(M))), mimeType: 'image/png', name: nome });
	const saida = path.join(RAIZ, 'vila_modelos', linha ? 'roupas/' + linha.parte : cabelo ? 'cabelos' : M.linha.so_cabeca ? 'cabecas' : 'pessoas', nome + '.glb');
	const tam = gravar(saida, J, B);
	console.log(nome.padEnd(22), (tam / 1e6).toFixed(2) + ' MB, pele', M.pele.join(' '));
}

const pedidos = process.argv.slice(2);
for (const n of pedidos.length ? pedidos : [...Object.keys(MODELOS), ...Object.keys(ROUPAS), ...Object.keys(CABELOS)]) {
	fazer(n);
	if (MODELOS[n] && !MODELOS[n].so_cabeca)
		execFileSync(process.execPath, [path.join(RAIZ, 'vila_modelos/ferramentas/animar_pecas.mjs'), n]);
}
