// Transforma a straw_hat_farmer em um homem: muda a forma do corpo, o rosto e as cores. É usado pelo preparar_modelo.mjs.
// O original só é lido. Devolve um arquivo temporário. Medidas na escala do modelo, que tem 1 de altura. +X é a esquerda.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { inv, rot, ler } from './animacoes_prontas.mjs';
import { gravar } from './glb.mjs';
import { abrir, fechar } from './png.mjs';
const entre = (a, b, x) => {
	const t = Math.min(1, Math.max(0, (x - a) / (b - a)));
	return t * t * (3 - 2 * t);
};

const faixa = (a, b, c, d, x) => entre(a, b, x) * (1 - entre(c, d, x));

// ---------- o que cada cor é
const pele = ([r, g, b]) => r > 165 && g > 105 && g < 222 && b > 70 && r - b > 35 && r - b < 130 && g - b > 10;
const fio = ([r, g, b]) => r < 150 && r >= g && g >= b - 4 && r - b > 8 && r - b < 85;
const 

// a mecha solta, só do lado direito do rosto
mechaLaranja = ([r, g, b], x, y) => x < -.042 && y < .848 && r > 110 && r - b > 75 && g < r * .69;
const palha = ([r, g, b]) => r > 150 && g > r * .66 && b < g * .75 && !(b > 90 && g < r * .8);

// ombro: quanto ele sai para o lado. olho: onde fica. cabeca: quanto ela encolhe, e o chapéu separado desconta isto
export function adaptarHomem(arq, { ombro: OMBRO, olho: OLHO, cores: COR, cabeca: CABECA }) {
	const m = ler(arq);
	const J = m.j;
	const pr = J.meshes[0].primitives[0];
	const A = pr.attributes;
	const P0 = m.dados(A.POSITION);
	const T = m.dados(A.TEXCOORD_0);
	const W = m.dados(A.WEIGHTS_0);
	const Jo = m.dados(A.JOINTS_0);
	const I = m.dados(pr.indices);
	const n = P0.length / 3;
	const ossos = J.skins[0].joints.map(i => J.nodes[i].name);
	const bruto = fs.readFileSync(arq);
	const bin = bruto.subarray(28 + bruto.readUInt32LE(12));
	const bi = J.bufferViews[J.images[0].bufferView];
	const img = abrir(bin.subarray(bi.byteOffset ?? 0, (bi.byteOffset ?? 0) + bi.byteLength));
	const { w, h, rgb } = img;
	const em = (u, v) => {
		const i = (Math.min(h - 1, Math.max(0, v * h | 0)) * w + Math.min(w - 1, Math.max(0, u * w | 0))) * 3;
		return [rgb[i], rgb[i + 1], rgb[i + 2]];
	};
	const peso = (i, re) => {
		let s = 0;
		for (let k = 0; k < 4; k++)
			if (re.test(ossos[Jo[i * 4 + k]]))
				s += W[i * 4 + k];
		return s;
	};
	const braco = /Arm|arm|Hand|Finger|Thumb/;
	const cabeca = [...Array(n)].map((_, i) => peso(i, /^Head/));
	// a imagem é feita de recortes. Os do rosto têm mais pele do que cabelo
	const grupo = [...Array(n).keys()];
	const dono = x => {
		while (grupo[x] != x)
			x = grupo[x] = grupo[grupo[x]];
		return x;
	};
	for (let i = 0; i < I.length; i += 3) {
		grupo[dono(I[i])] = dono(I[i + 1]);
		grupo[dono(I[i])] = dono(I[i + 2]);
	}
	const conta = {};
	for (let i = 0; i < n; i++)
		if (cabeca[i] > .5) {
			const q = conta[dono(i)] ??= [0, 0];
			q[0]++;
			if (pele(em(T[i * 2], T[i * 2 + 1])))
				q[1]++;
		}
	const rosto = new Set(Object.keys(conta).filter(k => conta[k][1] / conta[k][0] > .4).map(Number));
	// ---------- corpo
	const P = [...P0];
	const O = o => m.no[o].P;
	for (let i = 0; i < n; i++) {
		let [x, y, z] = P0.slice(i * 3, i * 3 + 3);
		const b = peso(i, braco);
		const c = cabeca[i];
		const t = Math.max(0, 1 - b - c);
		const s = Math.sign(x);
		const cor = em(T[i * 2], T[i * 2 + 1]);
		// tronco: ombros largos, cintura reta, quadril estreito e peito sem volume
		if (t > 0) {
			const larg = 1 + .3 * faixa(.6, .69, .74, .8, y) + .22 * faixa(.5, .56, .6, .68, y) - .09 * faixa(.38, .46, .5, .54, y);
			x *= 1 + (larg - 1) * t;
			const f = faixa(.55, .585, .67, .71, y) * t;
			if (z > .058)
				z += (.058 + (z - .058) * .28 - z) * f;
			if (z < -.035 && y < .53 && y > .38)
				z = -.035 + (z + .035) * (1 - .25 * t * faixa(.38, .43, .5, .53, y));
			z *= 1 + .16 * t * faixa(.56, .66, .73, .76, y);
			// pernas retas e mais grossas
			if (y < .45 && y > .09) {
				const cx = s * (.058 + (.109 - .058) * (1 - entre(.083, .48, y)));
				const k = 1 + .1 * faixa(.1, .16, .32, .45, y);
				x = cx + (x - cx) * k;
				z = -.01 + (z + .01) * k;
			}
		}
		// braços e mãos: mais grossos em volta do próprio osso
		if (b > 0) {
			const l = s > 0 ? 'L' : 'R';
			const seg = [['UpperArm', 'Forearm', 1.3], ['Forearm', 'Hand', 1.38], ['Hand', 'Fingers', 1.28]].map(([a, e, k]) => {
				const p = O(a + '.' + l);
				const q = O(e + '.' + l);
				const d = q.map((v, j) => v - p[j]);
				const u = Math.max(0, Math.min(a == 'Hand' ? 9 : 1, [x - p[0], y - p[1], z - p[2]].reduce((r, v, j) => r + v * d[j], 0) / d.reduce((r, v) => r + v * v, 0)));
				const e0 = p.map((v, j) => v + d[j] * u);
				return { e0, k, dist: Math.hypot(x - e0[0], y - e0[1], z - e0[2]) };
			}).sort((a, e) => a.dist - e.dist)[0];
			const k = 1 + (seg.k - 1) * b;
			[x, y, z] = [x, y, z].map((v, j) => seg.e0[j] + (v - seg.e0[j]) * k);
			x += s * OMBRO * b;
		}
		// pescoço
		const g = faixa(.725, .745, .775, .792, y);
		if (g && Math.hypot(x, z + .015) < .05 && pele(cor)) {
			x *= 1 + .34 * g;
			z = -.015 + (z + .015) * (1 + .3 * g);
		}
		// cabeça: sem coque, cabelo curto, queixo largo, e um pouco menor em relação ao corpo
		if (c > .3) {
			const olho = rosto.has(dono(i)) || z > .02 && Math.abs(Math.abs(x) - OLHO[0]) < .0135 && Math.abs(y - .843) < .016;
			const franja = !olho && fio(cor) && z > .02 && Math.abs(x) < .05;
			const coque = x > .05 && z < .005 && y < .868 && y > .765 && !palha(cor) && !pele(cor);
			const mecha = !olho && !palha(cor) && (mechaLaranja(cor, x, y) || !pele(cor) && x < -.045 && y < .832);
			if (coque || mecha) {
				x = x > 0 ? .03 : -.03;
				y = .86;
				z = coque ? -.04 : .01;
			}
			else if (franja && y < .885)
				y = .885 - (.885 - y) * .42;
			else if (!olho && fio(cor) && y < .835)
				y = .835 - (.835 - y) * (.35 + .45 * (1 - entre(-.04, .01, z)));
			else if (pele(cor) && y < .83 && z > -.01) {
				const q = 1 - entre(.8, .834, y);
				x *= 1 + .26 * q;
				y -= .006 * q;
				if (z > .02)
					z += .006 * q;
			}
			if (olho && Math.hypot(x, y - .823) < .006 && z > .04)
				z += .006; // nariz
			// aba curta: com a câmera de cima, a original escondia o rosto
			const aba = Math.hypot(x, z);
			if (aba > .105 && y > .835) {
				const k = (.105 + (aba - .105) * .3) / aba;
				x *= k;
				z *= k;
				y += (aba - .105) * .12;
			}
			const e = CABECA;
			const c0 = O('Head');
			x = c0[0] + (x - c0[0]) * e;
			y = c0[1] + (y - c0[1]) * e;
			z = c0[2] + (z - c0[2]) * e;
		}
		P[i * 3] = x;
		P[i * 3 + 1] = y;
		P[i * 3 + 2] = z;
	}
	// os braços saem do lugar, e os ossos vão junto
	const pos = J.skins[0].inverseBindMatrices;
	const ib = m.dados(pos);
	for (const [l, s] of [['L', 1], ['R', -1]]) {
		const a = m.no['UpperArm.' + l];
		const d = rot(inv(m.no['Clavicle.' + l].Q), [s * OMBRO, 0, 0]);
		a.n.translation = a.n.translation.map((v, j) => v + d[j]);
		ossos.forEach((o, i) => {
			if (braco.test(o) && o.endsWith('.' + l))
				for (let r = 0; r < 3; r++)
					ib[i * 16 + 12 + r] -= ib[i * 16 + r] * s * OMBRO;
		});
	}
	// ---------- pintura: cada ponto da imagem sabe onde fica no corpo original
	const novo = Buffer.from(rgb);
	const visto = new Uint8Array(w * h);
	const triang = f => {
		for (let i = 0; i < I.length; i += 3) {
			const v = [I[i], I[i + 1], I[i + 2]];
			const U = v.map(a => [T[a * 2] * w, T[a * 2 + 1] * h]);
			const D = (U[1][0] - U[0][0]) * (U[2][1] - U[0][1]) - (U[2][0] - U[0][0]) * (U[1][1] - U[0][1]);
			if (Math.abs(D) < 1e-6)
				continue;
			const X = U.map(a => a[0]);
			const Y = U.map(a => a[1]);
			const folga = 2 / Math.sqrt(Math.abs(D));
			for (let y = Math.max(0, Math.floor(Math.min(...Y)) - 2); y <= Math.min(h - 1, Math.max(...Y) + 2); y++)
				for (let x = Math.max(0, Math.floor(Math.min(...X)) - 2); x <= Math.min(w - 1, Math.max(...X) + 2); x++) {
					const b = ((x + .5 - X[0]) * (Y[2] - Y[0]) - (X[2] - X[0]) * (y + .5 - Y[0])) / D;
					const c = ((X[1] - X[0]) * (y + .5 - Y[0]) - (x + .5 - X[0]) * (Y[1] - Y[0])) / D;
					const a = 1 - b - c;
					if (a < -folga || b < -folga || c < -folga)
						continue;
					const k = [a, b, c];
					const p = [0, 1, 2].map(j => k.reduce((r, q, e) => r + q * P0[v[e] * 3 + j], 0));
					f((y * w + x) * 3, p, k.reduce((r, q, e) => r + q * cabeca[v[e]], 0), v[0]);
				}
		}
	};
	// o rosto visto de frente, para diminuir os olhos
	const N = 320;
	const LX = .07;
	const Y0 = .775;
	const Y1 = .9;
	const tela = new Uint8Array(N * N * 4);
	const cel = (x, y) => (Math.round((Y1 - y) / (Y1 - Y0) * (N - 1)) * N + Math.round((x + LX) / (2 * LX) * (N - 1))) * 4;
	triang((i, p, c, v) => {
		if (!rosto.has(dono(v)) || p[2] < .02 || Math.abs(p[0]) >= LX || p[1] <= Y0 || p[1] >= Y1)
			return;
		const q = cel(p[0], p[1]);
		tela[q] = 1;
		for (let j = 0; j < 3; j++)
			tela[q + 1 + j] = rgb[i + j];
	});
	// tapa os furos entre um ponto e outro
	for (let k = 0; k < 4; k++) {
		const antes = tela.slice();
		for (let q = 4; q < tela.length - 4; q += 4)
			if (!antes[q])
				for (const d of [-4, 4, -N * 4, N * 4])
					if (antes[q + d]) {
						for (let j = 0; j < 4; j++)
							tela[q + j] = antes[q + d + j];
						break;
					}
	}
	triang((i, p, c, v) => {
		const o = [rgb[i], rgb[i + 1], rgb[i + 2]];
		const [x, y, z] = p;
		const ax = Math.abs(x);
		const lum = (o[0] + o[1] + o[2]) / 3;
		let cor = o;
		if (rosto.has(dono(v)) || c > .5 && pele(o)) {
			const dy = y - OLHO[1];
			const dx = ax - OLHO[0];
			if (z > .02 && Math.abs(dx) < .0165 && Math.abs(dy) < .02) {
				const q = cel(Math.sign(x) * (OLHO[0] + dx * (1 + .16 * (1 - entre(.008, .016, Math.abs(dx))))), OLHO[1] + dy * (1 + .75 * (1 - entre(.007, .0195, Math.abs(dy)))));
				if (tela[q])
					cor = [tela[q + 1], tela[q + 2], tela[q + 3]];
			}
			if (z > .02 && ax > .0145 && ax < .041 && Math.abs(y - (.8592 + .07 * (ax - .0125) - 2.6 * Math.max(0, ax - .031) ** 1.5)) < .0028 * (1 - .5 * entre(.026, .041, ax)))
				cor = COR.cabelo;
			else if (z > .02 && y > .8515 && ax < .05 && (cor[0] + cor[1] + cor[2]) / 3 < 150)
				cor = [240, 174, 128]; // a sobrancelha fina de antes
			else if (Math.hypot((ax - .031) / .012, (y - .821) / .0065) < 1 && o[0] > 225 && o[1] > 130)
				cor = [253, 190, 143]; // sem blush
			if (pele(cor) && z > .012) {
				const topo = ax < .03 ? .8 + ax * .12 : .8036 + (ax - .03) * 1.9;
				const bigode = ax < .018 && y > .8092 - ax * .12 && y < .8142 - ax * .2;
				if ((y < topo && y > .779 && c > .7 && !(ax < .01 && y > .7985)) || bigode)
					cor = COR.cabelo.map(a => a * (1.02 + .09 * Math.sin(x * 900 + y * 400)));
			}
		}
		else if (c > .5) {
			if (mechaLaranja(o, x, y) || !palha(o) && !pele(o) && (fio(o) || (o[0] > 110 && o[1] < o[0] * .45)))
				cor = COR.cabelo.map(a => Math.min(255, a * Math.max(.7, Math.min(1.5, lum / 72))));
		}
		else if (y > .55 && y < .78 && o[2] > o[0] && lum > 125)
			cor = COR.camisa.map(a => Math.min(255, a * lum / 190)); // a camisa era azul-clara
		else if (y > .66 && y < .742 && ax < .075 && (pele(o) || lum < 60 && y > .69 && z > 0))
			cor = COR.camisa.map(a => a * (pele(o) ? lum / 195 : .8)); // gola fechada, sem decote
		else if (y > .1 && y < .79 && o[2] > o[0] * 1.12 && (lum < 125 || y < .2))
			cor = COR.calca.map(a => Math.min(255, a * Math.min(lum, 125) / 78)); // o jeans
		visto[i / 3] = 1;
		if (cor != o)
			for (let j = 0; j < 3; j++)
				novo[i + j] = Math.min(255, Math.max(0, cor[j]));
	});
	// a cor de cada recorte continua um pouco além da borda, senão a antiga aparece de longe como um risco claro
	let beira = [];
	for (let i = 0; i < w * h; i++)
		if (visto[i])
			beira.push(i);
	for (let k = 0; k < 12; k++) {
		const prox = [];
		for (const i of beira)
			for (const j of [i - 1, i + 1, i - w, i + w])
				if (j >= 0 && j < w * h && !visto[j]) {
					visto[j] = 1;
					novo.copy(novo, j * 3, i * 3, i * 3 + 3);
					prox.push(j);
				}
		beira = prox;
	}
	img.rgb = novo;
	// ---------- escrita: troca só o que mudou. As normais são refeitas, juntando os vértices que estavam no mesmo lugar
	const chave = i => P0.slice(i * 3, i * 3 + 3).map(v => v.toFixed(5)).join();
	const soma = new Map();
	for (let i = 0; i < I.length; i += 3) {
		const [a, b, c] = [I[i], I[i + 1], I[i + 2]].map(v => P.slice(v * 3, v * 3 + 3));
		const e = b.map((v, j) => v - a[j]);
		const f = c.map((v, j) => v - a[j]);
		const q = [e[1] * f[2] - e[2] * f[1], e[2] * f[0] - e[0] * f[2], e[0] * f[1] - e[1] * f[0]];
		for (let k = 0; k < 3; k++) {
			const g = chave(I[i + k]);
			const r = soma.get(g) ?? soma.set(g, [0, 0, 0]).get(g);
			for (let j = 0; j < 3; j++)
				r[j] += q[j];
		}
	}
	const Nn = [];
	for (let i = 0; i < n; i++) {
		const r = soma.get(chave(i)) ?? [0, 1, 0];
		const t = Math.hypot(...r) || 1;
		Nn.push(...r.map(v => v / t));
	}
	const f32 = v => Buffer.from(new Float32Array(v).buffer);
	const troca = new Map([[J.accessors[A.POSITION].bufferView, f32(P)], [J.accessors[A.NORMAL].bufferView, f32(Nn)], [J.accessors[pos].bufferView, f32(ib)], [J.images[0].bufferView, fechar(img)]]);
	const B = [];
	let fim = 0;
	J.bufferViews.forEach((bv, i) => {
		const d = troca.get(i) ?? Buffer.from(bin.subarray(bv.byteOffset ?? 0, (bv.byteOffset ?? 0) + bv.byteLength));
		bv.byteOffset = fim;
		bv.byteLength = d.length;
		if (troca.has(i))
			delete bv.byteStride;
		const c = Buffer.concat([d, Buffer.alloc((4 - d.length % 4) % 4)]);
		B.push(c);
		fim += c.length;
	});
	const ac = J.accessors[A.POSITION];
	ac.min = [0, 1, 2].map(k => {
		let v = 1 / 0;
		for (let i = k; i < P.length; i += 3)
			v = Math.min(v, Math.fround(P[i]));
		return v;
	});
	ac.max = [0, 1, 2].map(k => {
		let v = -1 / 0;
		for (let i = k; i < P.length; i += 3)
			v = Math.max(v, Math.fround(P[i]));
		return v;
	});
	J.images[0].name = 'fazendeiro';
	const saida = path.join(os.tmpdir(), 'vila_fazendeiro.glb');
	gravar(saida, J, B);
	return saida;
}

