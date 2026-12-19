// Grava um .glb a partir da descrição (J) e dos pedaços de dados (B).
import fs from 'node:fs';
import path from 'node:path';

export function gravar(arq, J, B) {
	const b = Buffer.concat(B);
	J.buffers = [{ byteLength: b.length }];
	let j = Buffer.from(JSON.stringify(J));
	j = Buffer.concat([j, Buffer.alloc((4 - j.length % 4) % 4, 32)]);
	const h = Buffer.alloc(20);
	const c = Buffer.alloc(8);
	h.write('glTF', 0);
	h.writeUInt32LE(2, 4);
	h.writeUInt32LE(28 + j.length + b.length, 8);
	h.writeUInt32LE(j.length, 12);
	h.writeUInt32LE(0x4E4F534A, 16);
	c.writeUInt32LE(b.length, 0);
	c.writeUInt32LE(0x004E4942, 4);
	fs.mkdirSync(path.dirname(arq), { recursive: true });
	fs.writeFileSync(arq, Buffer.concat([h, j, c, b]));
	return 28 + j.length + b.length;
}

