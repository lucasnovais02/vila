// Pede à Godot para converter arquivos que os scripts daqui não sabem ler. O resultado fica guardado na pasta temporária.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { RAIZ } from './tabelas.mjs';
const PASTA = path.join(os.tmpdir(), 'vila_convertidos');
const GODOT = process.env.GODOT || 'C:/Godot_v4.8/Godot_v4.8-stable_win64_console.exe';

// entrada: o arquivo original. nome: como guardar o convertido, com a extensão nova
export function converter(entrada, nome) {
	const saida = path.join(PASTA, nome);
	if (fs.existsSync(saida) && fs.statSync(saida).mtimeMs >= fs.statSync(entrada).mtimeMs)
		return saida;
	fs.mkdirSync(PASTA, { recursive: true });
	fs.writeFileSync(path.join(PASTA, 'project.godot'), 'config_version=5\n');
	fs.copyFileSync(path.join(RAIZ, 'vila_modelos/ferramentas/converter.gd'), path.join(PASTA, 'converter.gd'));
	spawnSync(GODOT, ['--headless', '--path', PASTA, '-s', 'converter.gd', '--', entrada, saida], { timeout: 60000 });
	if (!fs.existsSync(saida))
		throw Error('não consegui converter ' + entrada);
	return saida;
}

