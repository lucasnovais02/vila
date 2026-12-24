// Procura o que envelheceu: arquivo citado nos documentos que não existe mais, função e constante que ninguém usa, tabela que ninguém lê, script grande demais.
// Uso: node testes/conferir_organizacao.mjs. Não abre a Godot, leva um segundo. Rodar ao terminar uma tarefa que cria, apaga ou renomeia arquivo.
// Só aponta: cada linha se confere à mão, porque a Godot também chama função pelo nome, a partir de uma cena.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const RAIZ = path.join(path.dirname(fileURLToPath(import.meta.url)), '..');
const LINHAS_DEMAIS = 500;
// histórico, ideias e código de outros jogos: podem citar o que não existe aqui
const NAO_CONFERIR = ['pesquisa.md', 'pesquisa2.md', 'ideias e sugestoes.md'];
const GODOT_CHAMA = /^_(ready|init|static_init|process|physics_process|input|unhandled_input|unhandled_key_input|enter_tree|exit_tree|notification|draw|initialize|finalize|get|set|process_modification_with_delta|integrate_forces|gui_input|to_string)$/;

const andar = (pasta, aceita) => fs.readdirSync(path.join(RAIZ, pasta), { withFileTypes: true }).flatMap(f => {
	const p = pasta + '/' + f.name;
	return f.isDirectory() ? andar(p, aceita) : aceita.test(f.name) ? [p] : [];
});
const ler = p => fs.readFileSync(path.join(RAIZ, p), 'utf8');
const mostrar = (titulo, lista) => console.log(`\n${titulo}: ${lista.length}${lista.map(l => '\n  ' + l).join('')}`);

// personagens de outros autores: a pasta pode ser apagada
const VISITANTES = fs.existsSync(path.join(RAIZ, 'visitantes')) ? andar('visitantes', /\.(gd|json|tscn)$/) : [];
const scripts = [...andar('scripts', /\.gd$/), ...VISITANTES.filter(p => p.endsWith('.gd')), ...andar('testes', /\.gd$/)];
const tabelas = [...andar('dados', /\.json$/), ...andar('vila_modelos/tabelas', /\.json$/), ...VISITANTES.filter(p => p.endsWith('.json')), ...andar('testes', /\.json$/)];
const ferramentas = [...andar('vila_modelos/ferramentas', /\.(mjs|gd)$/), ...andar('testes', /\.mjs$/)];
const cenas = [...andar('cenas', /\.tscn$/), ...VISITANTES.filter(p => p.endsWith('.tscn'))];
const texto = Object.fromEntries([...scripts, ...ferramentas, ...cenas, ...tabelas, 'project.godot'].map(p => [p, ler(p)]));
const tudo = Object.values(texto).join('\n');
const vezes = (nome, onde = tudo) => onde.match(new RegExp(`(?<![\\w])${nome}(?![\\w])`, 'g'))?.length ?? 0;

const nomes = new Set([...scripts, ...tabelas, ...ferramentas, ...cenas, ...andar('_Docs', /./), ...andar('shaders', /./), ...andar('novo_jogo', /./)].map(p => path.basename(p)));
const sumidos = [];
for (const doc of fs.readdirSync(path.join(RAIZ, '_Docs')).filter(f => f.endsWith('.md') && !NAO_CONFERIR.includes(f)))
	ler('_Docs/' + doc).split('\n').forEach((linha, i) => {
		for (const [, citado] of linha.matchAll(/`([^`\s*]+\.(?:gd|mjs|json|tscn|gdshader))`/g))
			if (!nomes.has(path.basename(citado)) && !/NN|nome|vN|<|^user:/.test(citado))
				sumidos.push(`_Docs/${doc}:${i + 1}  ${citado}`);
	});
mostrar('Citado nos documentos e não existe', sumidos);

const semUso = [];
for (const p of scripts)
	for (const [, tipo, nome] of texto[p].matchAll(/^(?:static )?(func|const|signal) (\w+)/gm))
		if (vezes(nome) < 2 && !GODOT_CHAMA.test(nome) && !(tipo == 'func' && nome == 'testar'))
			semUso.push(`${p}  ${tipo} ${nome}`);
mostrar('Nunca usado', semUso);
mostrar('Só os testes usam', scripts.filter(p => p.startsWith('scripts')).flatMap(p => [...texto[p].matchAll(/^(?:static )?func (\w+)/gm)].map(m => m[1])
	.filter(n => !GODOT_CHAMA.test(n) && vezes(n, Object.entries(texto).filter(([q]) => !q.startsWith('testes')).map(([, t]) => t).join('\n')) < 2 && vezes(n) > 1).map(n => `${p}  ${n}`)));
mostrar('Tabela que ninguém lê', tabelas.filter(t => !t.startsWith('testes/dados') && !tudo.includes(path.basename(t)) && !tudo.includes(`'${path.basename(t, '.json')}'`)));
mostrar(`Com mais de ${LINHAS_DEMAIS} linhas`, [...scripts, ...ferramentas].map(p => [p, texto[p].split('\n').length]).filter(([, n]) => n > LINHAS_DEMAIS).map(([p, n]) => `${p}  ${n}`));
// sem isto, a Godot lê as cópias dos scripts, acha cada classe repetida, e o jogo não inicia
const COM_COPIAS = ['_Arquivo', '_Copias', '_Docs'];
mostrar('Pasta que a Godot não pode ler, e falta o .gdignore', COM_COPIAS.filter(p => fs.existsSync(path.join(RAIZ, p)) && !fs.existsSync(path.join(RAIZ, p, '.gdignore'))));
