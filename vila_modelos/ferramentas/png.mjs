// Abre e fecha imagens .png de 8 bits, sem dependências. A cor fica em rgb, três números por ponto.
// Ao fechar, "quarta" é um número a mais por ponto, guardado onde iria a transparência.
import zlib from 'node:zlib';

export function abrir(b) {
	let p = 8;
	let w;
	let h;
	let ct;
	let D = [];
	while (p < b.length) {
		const n = b.readUInt32BE(p);
		const t = b.toString('latin1', p + 4, p + 8);
		const d = b.subarray(p + 8, p + 8 + n);
		if (t == 'IHDR') {
			w = d.readUInt32BE(0);
			h = d.readUInt32BE(4);
			ct = d[9];
			if (d[8] != 8 || ![2, 6].includes(ct) || d[12])
				throw Error('formato de .png não previsto');
		}
		if (t == 'IDAT')
			D.push(d);
		p += 12 + n;
	}
	const k = ct == 2 ? 3 : 4;
	const L = w * k;
	const r = zlib.inflateSync(Buffer.concat(D));
	const o = Buffer.alloc(L * h);
	const rgb = Buffer.alloc(w * h * 3);
	for (let y = 0; y < h; y++) {
		const f = r[y * (L + 1)];
		for (let x = 0; x < L; x++) {
			const a = x >= k ? o[y * L + x - k] : 0;
			const u = y ? o[(y - 1) * L + x] : 0;
			const c = y && x >= k ? o[(y - 1) * L + x - k] : 0;
			const q = a + u - c;
			const A = Math.abs(q - a);
			const U = Math.abs(q - u);
			const C = Math.abs(q - c);
			o[y * L + x] = r[y * (L + 1) + 1 + x] + [0, a, u, (a + u) >> 1, A <= U && A <= C ? a : U <= C ? u : c][f];
		}
	}
	for (let i = 0; i < w * h; i++)
		for (let j = 0; j < 3; j++)
			rgb[i * 3 + j] = o[i * k + j];
	return { w, h, rgb };
}

export function fechar({ w, h, rgb, quarta }) {
	const k = quarta ? 4 : 3;
	const L = w * k;
	const r = Buffer.alloc((L + 1) * h);
	const c = Buffer.alloc(L);
	for (let y = 0; y < h; y++) {
		for (let x = 0; x < w; x++) {
			for (let q = 0; q < 3; q++)
				c[x * k + q] = rgb[(y * w + x) * 3 + q];
			if (quarta)
				c[x * 4 + 3] = quarta[y * w + x];
		}
		r[y * (L + 1)] = 1;
		for (let x = 0; x < L; x++)
			r[y * (L + 1) + 1 + x] = c[x] - (x >= k ? c[x - k] : 0);
	}
	const parte = (t, d) => {
		const b = Buffer.alloc(12 + d.length);
		b.writeUInt32BE(d.length, 0);
		b.write(t, 4, 'latin1');
		d.copy(b, 8);
		b.writeUInt32BE(zlib.crc32(b.subarray(4, 8 + d.length)), 8 + d.length);
		return b;
	};
	const i = Buffer.alloc(13);
	i.writeUInt32BE(w, 0);
	i.writeUInt32BE(h, 4);
	i[8] = 8;
	i[9] = quarta ? 6 : 2;
	return Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), parte('IHDR', i), parte('IDAT', zlib.deflateSync(r, { level: 9 })), parte('IEND', Buffer.alloc(0))]);
}

