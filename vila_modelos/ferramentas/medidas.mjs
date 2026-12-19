// Calcula como cada medida do corpo, como peso ou barriga, desloca os pontos de uma malha. O que cada medida faz está em tabelas/medidas.json.
// Serve para o corpo e, no futuro, para a roupa. Dois pontos no mesmo lugar se deslocam igual, seja pele, camisa ou casaco:
// assim as camadas crescem juntas, sem uma atravessar a outra.
import { sub } from './animacoes_prontas.mjs';
const unir = v => {
	const n = Math.hypot(...v) || 1;
	return v.map(x => x / n);
};

const lugar = p => p.map(v => v.toFixed(4)).join();

// v: pontos com p, n, j (índices de osso) e w. I: triângulos. ossos: nomes, na ordem de j. G: onde cada osso está. PONTA: para onde cada um aponta.
// preso(p): de 0 a 1, quanto o ponto não pode se mexer, como no encaixe do pescoço. origem: de onde os volumes são medidos
export function deslocamentos(medidas, { v, I, ossos, G, PONTA, origem, preso }) {
	// o tronco engrossa em volta do seu próprio meio, que muda com a altura, e não em volta da coluna
	const faixa = y => Math.round(y / .03);
	const meio = new Map();
	for (const q of v) {
		const tronco = q.j.reduce((s, o, k) => s + (/^(Hips|Spine|Chest)/.test(ossos[o]) ? q.w[k] : 0), 0);
		if (tronco < .7)
			continue;
		const m = meio.get(faixa(q.p[1])) ?? meio.set(faixa(q.p[1]), [9, -9]).get(faixa(q.p[1]));
		m[0] = Math.min(m[0], q.p[2]);
		m[1] = Math.max(m[1], q.p[2]);
	}
	const faixas = [...meio.keys()];
	const fundo = y => {
		const f = faixas.reduce((a, b) => Math.abs(b - faixa(y)) < Math.abs(a - faixa(y)) ? b : a);
		const vs = [f - 1, f, f + 1].filter(k => meio.has(k)).map(k => (meio.get(k)[0] + meio.get(k)[1]) / 2);
		return vs.reduce((a, b) => a + b, 0) / vs.length;
	};
	const eixo = (osso, p) => {
		const [n, l] = osso.split('.');
		const t = PONTA[n];
		if (!t)
			return [l ? G[osso].P[0] : 0, p[1], l ? G[osso].P[2] : fundo(p[1])];
		const a = G[osso].P;
		const d = sub(G[t + '.' + l].P, a);
		const s = Math.min(1, Math.max(0, sub(p, a).reduce((r, x, i) => r + x * d[i], 0) / d.reduce((r, x) => r + x * x, 0)));
		return a.map((x, i) => x + d[i] * s);
	};
	const normais = ps => {
		const m = new Map();
		for (let i = 0; i < I.length; i += 3) {
			const [a, b, c] = [I[i], I[i + 1], I[i + 2]];
			const e = sub(ps[b], ps[a]);
			const f = sub(ps[c], ps[a]);
			const n = [e[1] * f[2] - e[2] * f[1], e[2] * f[0] - e[0] * f[2], e[0] * f[1] - e[1] * f[0]];
			for (const q of [a, b, c]) {
				const k = lugar(v[q].p);
				const s = m.get(k) ?? m.set(k, [0, 0, 0]).get(k);
				n.forEach((x, j) => s[j] += x);
			}
		}
		return v.map(q => unir(m.get(lugar(q.p)) ?? [0, 1, 0]));
	};
	const antes = normais(v.map(q => q.p));
	return Object.entries(medidas).map(([nome, m]) => {
		const d = v.map((q, i) => {
			const livre = 1 - preso(q.p);
			const s = [0, 0, 0];
			if (livre <= 0)
				return s;
			q.j.forEach((o, k) => {
				const cresce = m.engrossa?.[ossos[o].split('.')[0]];
				if (!cresce || !q.w[k])
					return;
				const e = eixo(ossos[o], q.p);
				s[0] += (q.p[0] - e[0]) * cresce[0] * q.w[k];
				if (ossos[o].includes('.'))
					s[1] += (q.p[1] - e[1]) * cresce[1] * q.w[k];
				s[2] += (q.p[2] - e[2]) * cresce[1] * q.w[k];
			});
			// braço e mão não crescem com a barriga que está ao lado
			const corpo = q.j.reduce((r, o, k) => r + (/Arm|arm|Hand|Finger|Thumb/.test(ossos[o]) ? 0 : q.w[k]), 0);
			for (const z of m.volumes ?? []) {
				const r = Math.hypot(...z.lugar.map((x, k) => (q.p[k] - origem[k] - x) / z.raio[k]));
				if (r >= 1)
					continue;
				// para fora de um ponto lá dentro do corpo. A direção depende só do lugar: se dependesse da malha, a camisa atravessaria o casaco
				const fora = unir(z.lugar.map((x, k) => q.p[k] - origem[k] - x + (k == 2 ? z.raio[2] : 0)));
				const f = (1 - r * r) ** 2 * z.cresce * corpo;
				fora.forEach((x, k) => s[k] += x * f);
			}
			return s.map(x => x * livre);
		});
		const depois = normais(v.map((q, i) => q.p.map((x, k) => x + d[i][k])));
		return { nome, p: d, n: depois.map((n, i) => sub(n, antes[i])) };
	});
}

