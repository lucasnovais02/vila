// A cópia do projeto em que um ajudante trabalha, e a junção dela com o projeto, sem usar o Git.
// Uso, a partir da raiz do projeto:
//   node testes/ajudante.mjs criar NOME     copia o projeto de agora para _Copias/ajudantes/ajudante_NOME, e guarda ao lado o ponto de partida
//   node testes/ajudante.mjs ver NOME       o que ele mudou, e o que daria conflito. Não muda nada
//   node testes/ajudante.mjs juntar NOME    traz para o projeto. Se um só arquivo der conflito, não traz nenhum
// Arquivo que os dois mudaram é misturado por linhas. O que ele apagou só é avisado: quem apaga é a principal.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const RAIZ = path.join(path.dirname(fileURLToPath(import.meta.url)), '..');
const PASTA = path.join(RAIZ, '_Copias/ajudantes');
const FICAM = ['.git', '_Arquivo', '_Copias', '_Docs/fotos'];
const SO_NA_COPIA = ['.godot', '_rascunho'];
// Só a principal, ou só o dono, muda estes
const RESERVADOS = ['_Docs/CLAUDE.md', '_Docs/pendencias.md', '_Docs/regras_do_jogo.md', '_Docs/relatorio.md', 'dados/mundo.json'];

const [acao, nome] = process.argv.slice(2);
if (!['criar', 'ver', 'juntar'].includes(acao) || !/^\w+$/.test(nome ?? ''))
	sair('Uso: node testes/ajudante.mjs criar|ver|juntar NOME');
const DELE = path.join(PASTA, 'ajudante_' + nome);
const ANTES = path.join(PASTA, 'antes_' + nome);

function sair(aviso) {
	console.log(aviso);
	process.exit(1);
}

function copiar(para, fora) {
	for (const item of fs.readdirSync(RAIZ).filter(i => !fora.includes(i))) // um por um: a Node não copia uma pasta para dentro dela mesma
		fs.cpSync(path.join(RAIZ, item), path.join(para, item), { recursive: true, filter: de => !fora.includes(relativo(RAIZ, de)) });
}

function relativo(raiz, arquivo) {
	return path.relative(raiz, arquivo).replaceAll('\\', '/');
}

function arquivos(raiz, pasta = raiz) {
	return fs.readdirSync(pasta, { withFileTypes: true }).flatMap(e => {
		const inteiro = path.join(pasta, e.name);
		if ([...FICAM, ...SO_NA_COPIA].includes(relativo(raiz, inteiro)))
			return [];
		return e.isDirectory() ? arquivos(raiz, inteiro) : [relativo(raiz, inteiro)];
	});
}

const ler = (raiz, arquivo) => fs.existsSync(path.join(raiz, arquivo)) ? fs.readFileSync(path.join(raiz, arquivo)) : null;
const iguais = (a, b) => a === b || (a !== null && b !== null && a.equals(b));

// O conteúdo que o projeto deve ter, ou null se os dois mudaram a mesma coisa
function misturar(arquivo, dele, antes, aqui) {
	if (iguais(aqui, antes) || iguais(aqui, dele))
		return dele;
	if (!antes || !aqui || [dele, antes, aqui].some(c => c.includes(0)))
		return null;
	const lugar = fs.mkdtempSync(path.join(os.tmpdir(), 'vila_mistura_'));
	const partes = [aqui, antes, dele].map((c, i) => {
		const parte = path.join(lugar, String(i));
		fs.writeFileSync(parte, c.toString('utf8').replaceAll('\r\n', '\n'));
		return parte;
	});
	const r = spawnSync('git', ['merge-file', '-p', ...partes], { maxBuffer: 1 << 28 });
	fs.rmSync(lugar, { recursive: true });
	if (r.status !== 0)
		return null;
	return aqui.includes('\r\n') ? Buffer.from(r.stdout.toString('utf8').replaceAll('\n', '\r\n')) : r.stdout;
}

if (acao == 'criar') {
	if (fs.existsSync(DELE))
		sair('Já existe: ' + DELE);
	copiar(DELE, FICAM);
	copiar(ANTES, [...FICAM, ...SO_NA_COPIA]);
	console.log('Pronta: ' + DELE);
	process.exit(0);
}

if (!fs.existsSync(DELE))
	sair('Não existe: ' + DELE);
const novos = [];
let impedem = 0;
for (const arquivo of arquivos(DELE)) {
	const [dele, antes, aqui] = [DELE, ANTES, RAIZ].map(raiz => ler(raiz, arquivo));
	if (iguais(dele, antes))
		continue;
	const fica = RESERVADOS.includes(arquivo) ? null : misturar(arquivo, dele, antes, aqui);
	const situacao = RESERVADOS.includes(arquivo) ? 'RESERVADO' : fica === null ? 'CONFLITO' : antes === null ? 'novo' : iguais(aqui, antes) ? 'mudou' : 'misturado';
	console.log(situacao.padEnd(10) + arquivo);
	if (fica === null)
		impedem++;
	else
		novos.push([arquivo, fica]);
}
for (const arquivo of arquivos(ANTES))
	if (!fs.existsSync(path.join(DELE, arquivo)))
		console.log('apagou    ' + arquivo);
if (acao == 'juntar') {
	if (impedem)
		sair(`\nNada foi trazido: ${impedem} arquivo(s) impedem`);
	for (const [arquivo, conteudo] of novos) {
		fs.mkdirSync(path.dirname(path.join(RAIZ, arquivo)), { recursive: true });
		fs.writeFileSync(path.join(RAIZ, arquivo), conteudo);
	}
	console.log(`\n${novos.length} arquivo(s) trazidos`);
}
