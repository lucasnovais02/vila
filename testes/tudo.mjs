// "node testes/rodar.mjs tudo": todos os testes numerados, vários ao mesmo tempo. Quem termina pega o próximo da fila, e os demorados vão primeiro.
// O projeto é copiado e importado uma vez só. Cada vaga tem a sua cópia, com os seus dados e o seu progresso, e usa emprestado da primeira o que nenhum teste escreve.
// Um teste com "const COPIA_PROPRIA := true" escreve no que é emprestado, e por isso ganha uma cópia inteira.
// Um teste com "const FATIAS := 3" roda em três pedaços ao mesmo tempo: ver da_fatia, em base.gd.
import fs from 'node:fs';
import path from 'node:path';
import { spawn, spawnSync } from 'node:child_process';
import { VAGAS, pegarVaga } from './vagas.mjs';

const EMPRESTADO = ['.godot', 'vila_modelos', 'visitantes'];

export async function rodarTudo({ raiz, base, godot, limite, copiar, importar, julgar }) {
	const inicio = Date.now();
	const vagas = Array.from({ length: VAGAS }, (_, i) => `${base}_tudo_${i + 1}`);
	const proprias = [];
	const limpar = () => [...vagas, ...proprias].forEach(v => fs.rmSync(v, { recursive: true, force: true }));
	limpar();
	copiar(vagas[0], '_tudo_1');
	await importar(vagas[0]);
	vagas.slice(1).forEach((vaga, i) => {
		copiar(vaga, `_tudo_${i + 2}`, EMPRESTADO);
		for (const pasta of EMPRESTADO.filter(p => fs.existsSync(path.join(raiz, p))))
			fs.symlinkSync(path.join(vagas[0], pasta), path.join(vaga, pasta), 'junction');
	});

	// Quanto cada um levou da última vez, neste computador. Só decide a ordem: sem ele, os que têm fatias vão primeiro
	const guardado = base + '_tempos.json';
	const antes = fs.existsSync(guardado) ? JSON.parse(fs.readFileSync(guardado, 'utf8')) : {};
	const fila = fs.readdirSync(path.join(raiz, 'testes')).filter(f => /^\d\d_.*\.gd$/.test(f)).sort().flatMap(arquivo => {
		const codigo = fs.readFileSync(path.join(raiz, 'testes', arquivo), 'utf8');
		const fatias = Number(/^const FATIAS := (\d+)/m.exec(codigo)?.[1] ?? 1);
		const propria = /^const COPIA_PROPRIA := true/m.test(codigo) ? `${base}_tudo_${arquivo.slice(0, 2)}` : '';
		if (propria) {
			proprias.push(propria);
			fs.rmSync(propria, { recursive: true, force: true });
			copiar(propria, '_tudo_' + arquivo.slice(0, 2), EMPRESTADO);
			EMPRESTADO.filter(p => fs.existsSync(path.join(raiz, p))).forEach(pasta => fs.cpSync(path.join(vagas[0], pasta), path.join(propria, pasta), { recursive: true }));
		}
		return Array.from({ length: fatias }, (_, i) => {
			const fatia = fatias > 1 ? `fatia=${i + 1}/${fatias}` : '';
			const nome = `${arquivo} ${fatia}`.trim();
			return { arquivo, fatia, nome, propria, espera: antes[nome] ?? (fatia ? Infinity : 0) };
		});
	});
	const testes = new Set(fila.map(t => t.arquivo)).size;
	fila.sort((a, b) => b.espera - a.espera || 0);

	const tempos = {};
	let conferencias = 0, ruins = 0;
	await Promise.all(vagas.map(async vaga => {
		for (let teste = fila.shift(); teste; teste = fila.shift()) {
			const soltar = await pegarVaga();
			const { saida, estourou, ms } = await jogar(godot, limite, teste.propria || vaga, raiz, teste);
			await soltar();
			const { ok, quantas, detalhes } = julgar(teste.nome, saida, estourou, ms);
			tempos[teste.nome] = ms;
			conferencias += quantas;
			if (!ok) {
				ruins++;
				detalhes();
			}
		}
	}));
	fs.writeFileSync(guardado, JSON.stringify(tempos, null, '\t'));
	limpar();
	console.log(`${ruins ? `\n${ruins} com problema` : 'Tudo certo'}, ${testes} testes, ${conferencias} conferências, ${((Date.now() - inicio) / 1000).toFixed(0)} s`);
	return ruins;
}

function jogar(godot, limite, vaga, raiz, { arquivo, fatia }) {
	// mapa e tabelas próprios, para um teste não sujar o outro
	fs.cpSync(path.join(raiz, 'testes/dados'), path.join(vaga, 'dados'), { recursive: true });
	const t0 = Date.now();
	return new Promise(pronto => {
		const jogo = spawn(godot, ['--path', vaga, '--headless', '--fixed-fps', '60', '-s', 'res://testes/' + arquivo, '--', path.join(raiz, '_Docs/fotos'), ...(fatia ? [fatia] : [])]);
		let saida = '', erros = '', estourou = false; // separados, senão um erro entra no meio de uma linha e não é reconhecido
		jogo.stdout.setEncoding('utf8').on('data', texto => saida += texto);
		jogo.stderr.setEncoding('utf8').on('data', texto => erros += texto);
		const relogio = setTimeout(() => {
			estourou = true;
			fechar(jogo);
		}, limite);
		jogo.on('error', erro => erros += '\nERROR: a Godot não abriu: ' + erro.message);
		jogo.on('close', () => {
			clearTimeout(relogio);
			pronto({ saida: saida + '\n' + erros, estourou, ms: Date.now() - t0 });
		});
	});
}

// O programa de console abre a Godot de verdade: fechar só ele a deixaria rodando
function fechar(jogo) {
	if (process.platform == 'win32')
		spawnSync('taskkill', ['/PID', String(jogo.pid), '/T', '/F']);
	else
		jogo.kill('SIGKILL');
}
