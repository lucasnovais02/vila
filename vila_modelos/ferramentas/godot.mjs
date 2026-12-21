// Pede à Godot o que os scripts daqui não sabem fazer: converter arquivos e diminuir malhas. O resultado fica guardado na pasta temporária.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { RAIZ } from './tabelas.mjs';
const PASTA = path.join(os.tmpdir(), 'vila_convertidos');
const GODOT = process.env.GODOT || 'C:/Godot_v4.8/Godot_v4.8-stable_win64_console.exe';

function rodar(script, entrada, saida, ...mais) {
	fs.mkdirSync(PASTA, { recursive: true });
	fs.writeFileSync(path.join(PASTA, 'project.godot'), 'config_version=5\n');
	fs.copyFileSync(path.join(RAIZ, 'vila_modelos/ferramentas', script), path.join(PASTA, script));
	spawnSync(GODOT, ['--headless', '--path', PASTA, '-s', script, '--', path.resolve(entrada), saida, ...mais.map(String)], { timeout: 60000 });
	if (!fs.existsSync(saida))
		throw Error(script + ' não conseguiu ler ' + entrada);
}

// entrada: o arquivo original. nome: como guardar o convertido, com a extensão nova
export function converter(entrada, nome) {
	const saida = path.join(PASTA, nome);
	if (fs.existsSync(saida) && fs.statSync(saida).mtimeMs >= fs.statSync(entrada).mtimeMs)
		return saida;
	rodar('converter.gd', entrada, saida);
	return saida;
}

// devolve os índices da malha com menos triângulos. Os pontos são os mesmos
export function reduzir(entrada, triangulos) {
	const saida = path.join(PASTA, 'indices.bin');
	fs.rmSync(saida, { force: true });
	rodar('reduzir.gd', entrada, saida, triangulos);
	const b = fs.readFileSync(saida);
	return new Uint32Array(b.buffer.slice(b.byteOffset, b.byteOffset + b.length));
}

